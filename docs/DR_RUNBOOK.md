# DR Runbook — Personal Landing Zone Demo (Option A)

This project demonstrates **Disaster Recovery (DR)** using:

- **Active-Active** for the **Web** path (`/*`) using **Azure Front Door** and two **Azure Web Apps** (Region A + Region B).
- **Active-Passive (recommended)** for the **API** path (`/api/*`) using **AKS in Region A** by default, with an **optional AKS DR cluster in Region B** when `enable_aks_dr = true`.

> This is a **single subscription / single account** portfolio demo (no policies, no IAM groups).

---

## 1) DR Goals

### Web (Front-end)
- **RTO**: seconds (Front Door health probe based)
- **RPO**: n/a (stateless demo)

### API (Microservices)
Two supported modes:

1. **Default (Cost-Friendly): Active-Passive DR Ready**
   - AKS exists only in **Region A**
   - DR is executed by **deploying AKS in Region B on demand**
2. **Optional (More Advanced): Active-Passive or Active-Active**
   - Set `enable_aks_dr = true`
   - Create a second AKS cluster in **Region B**
   - Front Door can fail over `/api/*` to Region B automatically

---

## 2) Key Paths and Health Probes

- Web route: `/*`
  - Health path: `/healthz`
  - Origins: Web App A + Web App B
- API route: `/api/*`
  - Health path: `/healthz`
  - Origins: AKS A (and optionally AKS B)

---

## 3) DR Test — Web Active-Active (Always Available)

### Step A — Validate baseline
1. Open the Front Door endpoint output:
   - `frontdoor_endpoint_url`
2. Confirm you get a successful response.

### Step B — Simulate Region A web failure
1. Go to **App Service (Region A)** and **Stop** the web app
2. Wait ~1–2 probe intervals (default ~30s)
3. Refresh Front Door URL — traffic should route to **Region B**
4. Start Region A app again and confirm traffic returns (based on routing mode: latency/weighted/priority)

---

## 4) DR Test — API Failover

### Option 1 (Default): DR Runbook (On-Demand AKS in Region B)
This option is for lowest cost and still demonstrates DR planning.

1. Keep `enable_aks_dr = false`
2. Deploy API to AKS Region A (Ingress + demo service)
3. Simulate Region A API outage (stop ingress controller or block service)
4. DR action: enable AKS Region B and apply:
   - Set `enable_aks_dr = true` in `environments/dev/terraform.tfvars`
   - `terraform apply`
5. Deploy the same API manifests to AKS Region B (scripts below)
6. Front Door will start routing `/api/*` to Region B once health checks pass.

### Option 2 (Optional): Automatic Failover (AKS Region B Pre-Provisioned)
1. Set `enable_aks_dr = true`
2. Apply Terraform and deploy the same API to both clusters
3. Simulate Region A API outage
4. Validate Front Door routes `/api/*` to Region B automatically

---

## 5) Failback (Return to Region A)
1. Restore Region A service/ingress
2. Validate health probes are green
3. If API mode is **priority**, traffic returns to Region A automatically.
4. If API mode is **weighted**, keep both regions serving or adjust weights.

---

## 6) Recommended DR Talking Points (Interview)
- Web is **Active-Active** with global routing and WAF at the edge.
- API is **DR-ready**:
  - default: **pilot-light** / **warm-standby** (deploy-on-demand)
  - optional: second AKS for automated failover
- DR testing uses health-probes and controlled component shutdown.

