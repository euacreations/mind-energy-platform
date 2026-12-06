# Terraform Phase 5: Containers and AKS

DEV now includes an Azure Container Registry and AKS cluster in an isolated `snet-aks` subnet. The AKS kubelet identity receives `AcrPull` access to the registry.

The current DEV example uses `Standard_D2_v4` for its AKS node. Verify the selected VM family is allowed and has enough regional vCPU quota in your subscription before applying.

## Infrastructure

Add the Phase 5 values from `terraform/environments/dev/terraform.tfvars.example` to your ignored DEV tfvars file. ACR names must be globally unique.

Review and apply DEV separately:

```sh
cd terraform/environments/dev
terraform init -backend-config=backend.hcl
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

## Build and push the sample

Build in Azure Container Registry (no local Docker daemon required):

```sh
az acr build --registry <acr-name> --image mind-energy-api:1.0.0 apps/mind-energy-api
```

Alternatively, build and push with Docker:

```sh
cd apps/mind-energy-api
az acr login --name <acr-name>
docker build -t <acr-login-server>/mind-energy-api:1.0.0 .
docker push <acr-login-server>/mind-energy-api:1.0.0
```

Docker runs locally or on the Linux VM. Keep registry credentials out of Terraform variables and Kubernetes manifests.

## Flux GitOps Deployment

DEV is bootstrapped with Flux. The Flux source watches `main`, and `clusters/dev` reconciles the manifests under `kubernetes/dev`.

Terraform provisions the Azure infrastructure and is applied through the approval-gated Azure DevOps pipeline. Flux owns the DEV Kubernetes workload manifests after bootstrap; make workload changes in Git rather than editing live objects with `kubectl`.

Get cluster credentials and verify the source:

```sh
az aks get-credentials --resource-group <dev-resource-group> --name <aks-cluster-name>
kubectl get nodes
flux get sources git -A
flux get kustomizations -A
```

Commit and push manifest changes to `main`; Flux applies them. To request an immediate reconciliation:

```sh
flux reconcile kustomization flux-system --with-source
flux reconcile kustomization mind-energy-api --with-source
kubectl rollout status deployment/mind-energy-api
kubectl get service mind-energy-api
```

Use `kubectl` for inspection and troubleshooting, not routine changes to Flux-managed resources. TEST remains unchanged and is not yet Flux-managed. The DEV HPA is installed, but CPU utilization currently reports as unknown; verify metrics and scaling under load before treating autoscaling as operational.
