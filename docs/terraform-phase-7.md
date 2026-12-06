# Terraform and Kubernetes Phase 7: Production Readiness

Phase 7 adds observability, reliability, cost controls, security hardening, and operational troubleshooting for DEV and the platform lab.

## Azure Monitoring

DEV creates a Log Analytics workspace and sends AKS and ACR logs and metrics to it.

Resources include:

- Log Analytics workspace
- AKS diagnostic settings
- ACR diagnostic settings
- Optional email Action Group
- AKS node CPU metric alert

Set the retention period with `log_retention_days` and optional notification addresses with `alert_emails`:

```hcl
log_retention_days = 30
alert_emails       = ["platform-team@example.com"]
```

Use an internal team address rather than a personal address for a real deployment.

## Diagnostic Queries

Use Log Analytics queries for basic triage:

```kusto
AzureDiagnostics
| where ResourceType == "MANAGEDCLUSTERS"
| order by TimeGenerated desc
| take 100
```

ACR:

```kusto
AzureDiagnostics
| where ResourceType == "REGISTRIES"
| order by TimeGenerated desc
| take 100
```

The exact category names and result schemas can differ by Azure resource. Confirm available tables in the workspace before building dashboards.

## Kubernetes Reliability

The sample deployment defines:

- Two replicas
- CPU and memory requests and limits
- Readiness and liveness probes
- A Horizontal Pod Autoscaler
- A Pod Disruption Budget

DEV is Flux-managed. Commit desired manifest changes and let Flux reconcile them. For an immediate sync:

```sh
flux reconcile kustomization mind-energy-api --with-source
kubectl get pods,svc,hpa,pdb
```

The HPA requires Kubernetes metrics server support. `kubectl top pods` returns CPU data, but the HPA currently reports CPU utilization as unknown. Validate the metrics path and exercise scale-out under load before claiming autoscaling is verified.

## Cost Management

Review the Azure Cost Management area for:

- DEV and TEST resource-group costs
- AKS node-pool spend
- Log Analytics ingestion and retention
- Public IP and LoadBalancer charges
- Key Vault and storage account usage

Recommended Azure cost controls:

- Set a subscription or resource-group budget
- Add forecast and actual cost alerts
- Use DEV-only automatic shutdown for virtual machines where possible
- Keep the AKS node count low outside testing
- Review Log Analytics retention regularly
- Delete test resources and plans when they are no longer needed

Do not add real notification addresses or budget thresholds without confirming the responsible team and lab spending limit.

## Security Hardening

Before production use:

- Restrict Key Vault public network access or use private endpoints
- Restrict AKS API-server access using authorized IP ranges
- Replace public SSH access with private connectivity or Azure Bastion
- Enable Microsoft Defender for Cloud plans appropriate to the environment
- Use workload identity for application access to Azure resources
- Enable Azure Policy and deny public storage or registry settings where required
- Rotate secrets and SSH keys regularly
- Use separate identities and least-privilege assignments for CI/CD

No password authentication is enabled on the Linux VM, and the storage account and container registry reject public-container settings where supported.

## Troubleshooting Runbook

### Pod is pending

```sh
kubectl describe pod <pod-name>
kubectl get events --sort-by=.metadata.creationTimestamp
kubectl top pods
```

Common causes are insufficient cluster capacity, image pull failures, and scheduling restrictions.

### Container cannot be pulled

```sh
kubectl describe pod <pod-name>
az acr repository list --name <acr-name> --output table
az aks check-acr --resource-group <resource-group> --name <aks-name> --acr <acr-name>
```

Confirm the AKS kubelet identity has `AcrPull`.

### Service has no external IP

```sh
kubectl get service mind-energy-api -w
kubectl describe service mind-energy-api
kubectl get events --sort-by=.metadata.creationTimestamp
```

Common causes include Azure LoadBalancer provisioning delays, subscription quota, and subnet capacity limits.

### Terraform plan is unexpected

```sh
terraform plan -detailed-exitcode
terraform state list
terraform output
```

Review state drift, provider upgrades, renamed resources, and backend/variable mismatches before applying.

### Monitoring has no data

Confirm:

- The diagnostic setting targets the AKS or ACR resource
- The resource is generating events or metrics
- The Log Analytics workspace is in the same or a reachable subscription
- Diagnostic category names are available for the installed AzureRM/provider version
- Workspace retention and ingestion permissions are configured

### Alerts do not arrive

Confirm:

- `alert_emails` contains valid addresses
- The Action Group was created
- The metric threshold and window are satisfied
- Azure has resolved the alert's resource scope
- Email filters or organization policies are not suppressing the notification
