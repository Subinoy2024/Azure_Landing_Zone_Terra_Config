# Personal Azure Landing Zone Demo 

This repo provisions a **portfolio-friendly** Azure "Landing Zone style" setup inside :

- Dual-region Hub–Spoke networking (Region A + Region B)
- Optional Azure Firewall in each hub (costly – can be disabled)
- App Service origins in both regions (container-based demo app)
- Azure Front Door Standard/Premium Active-Active routing
- WAF enabled (OWASP managed rules)
- Central Log Analytics workspace + diagnostics + basic alerts

> This project intentionally does **not** implement enterprise governance items such as
> Entra ID groups, management groups, subscription vending, or Azure Policy.

## Quick start

1. Set variables in `environments/dev/terraform.tfvars` (or create `prod`).
2. Run:
   ```bash
   terraform init
   terraform plan -var-file=environments/dev/terraform.tfvars
   terraform apply -var-file=environments/dev/terraform.tfvars
   ```

## Validate Active-Active

- Use the output `frontdoor_endpoint_url`.
- Stop one regional web app (Region A) and verify Front Door routes traffic to Region B (health probes).

## Cost warning

Azure Firewall Premium and Front Door Premium are **not free**.
For low-cost demos, set:
- `enable_firewall = false`
- `enable_frontdoor_premium = false`


## Option A: Add AKS for Microservices (/api/*)

This project can deploy an AKS cluster in **Region A** and route **/api/** traffic from Azure Front Door to the AKS ingress endpoint.

### What Terraform creates for AKS
- AKS cluster (Region A)
- Static Public IP with DNS label (in the AKS node resource group) for `ingress-nginx`
- Front Door API route (default: `/api/*`) pointing to the ingress **FQDN**

### IMPORTANT (first run)
After `terraform apply`, the AKS ingress public IP exists, but **ingress-nginx is not installed yet**.
Install ingress and a demo API workload using the commands below, then Front Door health checks will go green.

### 1) Connect to AKS
```bash
az aks get-credentials -g rg-<prefix>-<region-a-short> -n <prefix>-<region-a-short>-aks --admin --overwrite-existing
kubectl get nodes
```

### 2) Install ingress-nginx (uses the reserved static Public IP)
Replace:
- `<INGRESS_PIP>` with the Terraform output `aks_ingress_public_ip`
- `<NODE_RG>` with the AKS node resource group name output in the portal (or the value you set in Terraform)

```bash
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo update

helm upgrade --install ingress-nginx ingress-nginx/ingress-nginx   --namespace ingress-nginx --create-namespace   --set controller.service.loadBalancerIP=<INGRESS_PIP>   --set controller.service.annotations."service\.beta\.kubernetes\.io/azure-load-balancer-resource-group"="<NODE_RG>"
```

Wait for the external IP:
```bash
kubectl -n ingress-nginx get svc ingress-nginx-controller -w
```

### 3) Deploy a simple demo API (responds on /healthz and /api)
```bash
kubectl create ns demo || true

cat <<'YAML' | kubectl apply -n demo -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api-echo
spec:
  replicas: 1
  selector:
    matchLabels:
      app: api-echo
  template:
    metadata:
      labels:
        app: api-echo
    spec:
      containers:
      - name: api-echo
        image: hashicorp/http-echo:0.2.3
        args:
        - "-text=hello-from-aks"
        - "-listen=:5678"
        ports:
        - containerPort: 5678
---
apiVersion: v1
kind: Service
metadata:
  name: api-echo
spec:
  selector:
    app: api-echo
  ports:
  - port: 80
    targetPort: 5678
YAML
```

### 4) Create ingress rules for /api and /healthz
```bash
cat <<'YAML' | kubectl apply -n demo -f -
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: api-ingress
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /$2
spec:
  ingressClassName: nginx
  rules:
  - http:
      paths:
      - path: /api(/|$)(.*)
        pathType: ImplementationSpecific
        backend:
          service:
            name: api-echo
            port:
              number: 80
      - path: /healthz
        pathType: Prefix
        backend:
          service:
            name: api-echo
            port:
              number: 80
YAML
```

### 5) Validate directly
Use the Terraform output `aks_ingress_fqdn`:
```bash
curl -k https://<aks_ingress_fqdn>/healthz
curl -k https://<aks_ingress_fqdn>/api/test
```

### 6) Validate via Front Door
Front Door endpoint:
```bash
curl -k https://<frontdoor_endpoint_host_name>/
curl -k https://<frontdoor_endpoint_host_name>/api/test
```

If `/api/*` is still unhealthy, wait 2–5 minutes for Front Door health probes to update.


## DR (Disaster Recovery)

See `docs/DR_RUNBOOK.md` for the DR design (Web Active-Active + API DR options) and step-by-step failover/failback tests.
