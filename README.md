# Mind Energy Platform Lab

A practical Azure platform engineering lab covering Terraform, Azure networking, Linux compute, containers, Kubernetes, Azure DevOps, monitoring, cost awareness, and troubleshooting.

## Lab Overview

The repository progresses through seven phases:

1. Terraform foundations
2. Azure networking and network security
3. DEV/TEST environment state management
4. Linux infrastructure
5. Containers and AKS
6. Azure DevOps CI/CD
7. Production readiness

Phase documentation:

- [Phase 1: Terraform Foundation](docs/terraform-phase-1.md)
- [Phase 2: Networking and Security](docs/terraform-phase-2.md)
- [Phase 3: Environment State](docs/terraform-phase-3.md)
- [Phase 4: Linux Infrastructure](docs/terraform-phase-4.md)
- [Phase 5: Containers and AKS](docs/terraform-phase-5.md)
- [Phase 6: Azure DevOps CI/CD](docs/terraform-phase-6.md)
- [Phase 7: Production Readiness](docs/terraform-phase-7.md)

## Architecture

The lab manages separate DEV and TEST Terraform roots that reuse shared modules:

```text
terraform/
├── bootstrap/state/         Shared Terraform state storage
├── environments/dev/        DEV resource root
├── environments/test/       TEST resource root
└── modules/
    ├── networking/
    ├── network-security-rule/
    ├── linux-vm/
    ├── container-registry/
    ├── aks/
    └── observability/

apps/mind-energy-api/        Minimal containerized health API
kubernetes/dev/              DEV Kubernetes manifests
clusters/dev/                Flux bootstrap and DEV reconciliation config
pipelines/                   Azure DevOps YAML pipelines
```

DEV includes an AKS cluster, ACR, Linux VM, storage account, Key Vault, Log Analytics, and alert resources. TEST provides the separate environment foundation and state key.

## Prerequisites

Install and authenticate:

- Terraform 1.10 or later
- Azure CLI
- Docker, for building the sample container
- kubectl, for Kubernetes deployment
- Flux CLI, for inspecting and reconciling GitOps resources
- An Azure subscription with permission to create resources

```sh
terraform -version
az version
az login
az account set --subscription "<subscription-id>"
az account show
```

## Configuration

Real values must remain outside Git. Copy and edit the environment example files:

```sh
cp terraform/environments/dev/terraform.tfvars.example \
  terraform/environments/dev/terraform.tfvars
```

At minimum, DEV requires:

- `admin_source_cidr`: your public IPv4 address with `/32`
- `vm_ssh_public_key`: an Ed25519 or RSA public key
- `storage_account_name`: globally unique Azure Storage name
- `acr_name`: globally unique Azure Container Registry name

State backend configuration is described in [Phase 3](docs/terraform-phase-3.md). Files named `terraform.tfvars`, `backend.hcl`, `terraform.tfstate`, and plan files are ignored.

Never commit:

- SSH private keys
- Azure service principal secrets
- Storage account keys or SAS tokens
- Terraform state or plan files
- Real administrator CIDRs or passwords

## Test Terraform

Always run format and validation from each environment root:

```sh
cd terraform/environments/dev
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
terraform plan
```

Repeat for TEST:

```sh
cd terraform/environments/test
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
terraform plan
```

For an Azure-managed backend, initialize with a backend config instead of `-backend=false`:

```sh
terraform init -backend-config=backend.hcl
```

Review the plan carefully before applying:

```sh
terraform plan -out=tfplan
terraform apply tfplan
```

The lab does not require or recommend blind auto-apply from local state.

## Run the Sample Application

Build and run it locally:

```sh
cd apps/mind-energy-api
docker build -t mind-energy-api:1.0.0 .
docker run --rm -p 8080:8080 mind-energy-api:1.0.0
```

Test the API:

```sh
curl http://localhost:8080/
curl http://localhost:8080/health
```

Deploying the container to ACR and AKS is documented in [Phase 5](docs/terraform-phase-5.md).

## Azure DevOps

The pipeline definitions are in [pipelines](pipelines). They validate both environments, create plan artifacts, and apply infrastructure through Azure DevOps approvals. Flux CD reconciles DEV Kubernetes manifests from `main`; the TEST cluster is not bootstrapped.

Before using the pipeline:

1. Create the `Mind-Energy-Azure` service connection
2. Create the `Mind-Energy-DEV` and `Mind-Energy-TEST` environments
3. Configure protected pipeline variables
4. Grant the pipeline identity Azure resource and state-storage permissions
5. Assign approval checks to both environments

Details are in [Phase 6](docs/terraform-phase-6.md).

## Production Readiness

The Phase 7 baseline includes:

- Log Analytics diagnostics
- AKS and ACR monitoring
- Optional alert Action Group
- AKS CPU metric alert
- Kubernetes probes, HPA, and Pod Disruption Budget (HPA CPU scaling still needs validation)
- Cost, security, and troubleshooting guidance

See [Phase 7](docs/terraform-phase-7.md).

## What I'd Do Next

- **Promotion:** Extend Flux reconciliation to TEST and add controlled image promotion between environments.
- **Autoscaling:** Load-test the DEV API and resolve the HPA's currently unknown CPU utilization before claiming autoscaling is verified.
- **Backup and disaster recovery:** Evaluate Azure Backup for AKS or Velero, define retention and recovery objectives, and document a tested restore procedure.
- **Cluster lifecycle:** Add an AKS and node-image upgrade runbook covering maintenance windows, surge capacity, quota checks, rollback, and post-upgrade validation.

## Git Workflow

Use feature branches and pull requests for infrastructure changes:

```sh
git switch -c feature/my-infrastructure-change
git add <files>
git diff --cached
git commit -m "Describe the infrastructure change"
git push -u origin feature/my-infrastructure-change
```

Before a public push, scan staged files:

```sh
git diff --cached --name-only
git diff --cached | grep -Ei 'PRIVATE KEY|client_secret|password|account_key|sas_token'
```

## Troubleshooting

- Start with `terraform validate` before `terraform plan`
- Use `terraform state list` to inspect resources known by the active state
- Run DEV and TEST plans independently
- Never edit Terraform state manually
- Reconcile state drift before applying
- Review Azure quotas and VM availability in `westus3`
- Keep backend and environment state keys separate

## Scope

This lab demonstrates platform infrastructure rather than a full business application. The sample API is a minimal Kubernetes workload used to validate container and AKS workflows.
