#!/usr/bin/env bash
set -euo pipefail

# Deploy a simple demo API and ingress-nginx to an AKS cluster.
# Usage:
#   ./scripts/deploy_api_to_aks.sh <AKS_RG> <AKS_NAME> <DNS_LABEL>
#
# Notes:
# - Requires kubectl + helm installed
# - This script is intentionally simple for portfolio use.

AKS_RG="${1:-}"
AKS_NAME="${2:-}"
DNS_LABEL="${3:-}"

if [[ -z "$AKS_RG" || -z "$AKS_NAME" ]]; then
  echo "Usage: $0 <AKS_RG> <AKS_NAME> <DNS_LABEL>"
  exit 1
fi

echo ">>> Fetching AKS credentials..."
az aks get-credentials -g "$AKS_RG" -n "$AKS_NAME" --overwrite-existing

echo ">>> Installing ingress-nginx..."
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo update

# Use a static Public IP if you created one via Terraform; otherwise omit it.
helm upgrade --install ingress-nginx ingress-nginx/ingress-nginx \
  --namespace ingress-nginx --create-namespace \
  --set controller.service.annotations."service\.beta\.kubernetes\.io/azure-dns-label-name"="$DNS_LABEL"

echo ">>> Deploying demo API (whoami) ..."
kubectl create ns demo --dry-run=client -o yaml | kubectl apply -f -

kubectl -n demo apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: whoami
spec:
  replicas: 2
  selector:
    matchLabels:
      app: whoami
  template:
    metadata:
      labels:
        app: whoami
    spec:
      containers:
      - name: whoami
        image: traefik/whoami:v1.10.1
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: whoami
spec:
  selector:
    app: whoami
  ports:
  - port: 80
    targetPort: 80
YAML

echo ">>> Creating Ingress for /api/ ..."
kubectl -n demo apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: whoami
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
spec:
  ingressClassName: nginx
  rules:
  - http:
      paths:
      - path: /api
        pathType: Prefix
        backend:
          service:
            name: whoami
            port:
              number: 80
YAML

echo ">>> Done. Test with Front Door URL using /api"
