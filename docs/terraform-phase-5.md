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

```sh
cd apps/mind-energy-api
az acr login --name <acr-name>
docker build -t <acr-login-server>/mind-energy-api:1.0.0 .
docker push <acr-login-server>/mind-energy-api:1.0.0
```

Docker runs locally or on the Linux VM. Keep registry credentials out of Terraform variables and Kubernetes manifests.

## Deploy to AKS

Get cluster credentials:

```sh
az aks get-credentials --resource-group <dev-resource-group> --name <aks-cluster-name>
kubectl get nodes
```

Replace `REPLACE_ACR_LOGIN_SERVER` in `kubernetes/dev/deployment.yaml`, then deploy:

```sh
kubectl apply -f kubernetes/dev/deployment.yaml
kubectl apply -f kubernetes/dev/service.yaml
kubectl rollout status deployment/mind-energy-api
kubectl get service mind-energy-api
```

TEST remains unchanged.
