# Terraform Phase 6: Azure DevOps CI/CD

This phase adds a pull-request validation pipeline and separate DEV/TEST Terraform plan/apply stages.

## Pipeline Files

```text
pipelines/
├── azure-pipelines.yml
└── terraform-plan-apply.yml
```

The top-level pipeline:

1. Installs Terraform
2. Checks recursive formatting
3. Validates DEV and TEST with local backend initialization disabled
4. Plans DEV
5. Deploys DEV through the `Mind-Energy-DEV` Azure DevOps environment
6. Plans TEST
7. Deploys TEST through the `Mind-Energy-TEST` Azure DevOps environment

Azure DevOps manages Terraform infrastructure plans and approval-gated applies. Flux separately reconciles the DEV Kubernetes manifests from GitHub `main`; the pipeline does not deploy the application manifests, and TEST is not yet Flux-managed.

Pull requests run validation and plans. Apply stages run only for successful builds of `main` and never run for pull requests.

## Azure DevOps Setup

### 1. Create an Azure service connection

Create an Azure Resource Manager service connection named:

```text
Mind-Energy-Azure
```

Prefer workload identity federation with an Azure AD application that has the permissions required for both Terraform resources and remote state storage.

The pipeline also uses Azure CLI login inside the `AzureCLI@2` task, so the service connection must be available to the pipeline and permitted to run the script.

### 2. Create approval environments

In Azure DevOps Pipelines, create:

```text
Mind-Energy-DEV
Mind-Energy-TEST
```

Add the approver list and checks required by the lab. Configure TEST approval separately so DEV cannot automatically release TEST unless the pipeline policy permits it.

A simple promotion policy is:

- DEV plan may complete without approval
- DEV apply requires one platform engineer approval
- TEST plan completes after DEV apply
- TEST apply requires separate approval

### 3. Create a variable group

Create a variable group containing non-secret lab values and mark secrets as secret variables:

| Variable | Example | Secret |
|---|---|---|
| `TF_STATE_RESOURCE_GROUP` | `rg-mind-platform-tfstate` | No |
| `TF_STATE_STORAGE_ACCOUNT` | `stmindplatformstate123` | No |
| `TF_VAR_ADMIN_SOURCE_CIDR` | `203.0.113.10/32` | No |
| `TF_VAR_VM_SSH_PUBLIC_KEY` | `ssh-ed25519 AAAA...` | No |
| `TF_VAR_STORAGE_ACCOUNT_NAME` | `stmindplatformdev123` | No |
| `TF_VAR_ACR_NAME` | `acrmindplatformdev123` | No |

Link the variable group to the pipeline or add variables directly to the pipeline UI. Do not store private SSH keys in pipeline variables or repository files.

The Azure service principal or workload identity must have:

- Resource creation permissions in the subscription
- `Storage Blob Data Contributor` on the Terraform state storage account
- Contributor or a suitable custom role for DEV and TEST resources

## Remote State

The pipeline initializes every environment with separate state keys:

```text
mind-energy-dev.tfstate
mind-energy-test.tfstate
```

Backend values are supplied as AzureRM init arguments. No storage key or SAS token is stored in the repository.

## Plan Artifacts

The plan job publishes the generated Terraform plan as `tfplan-dev` or `tfplan-test`. The apply stage downloads the artifact and applies that exact plan.

Plan files can contain variable values and resource identifiers. Restrict pipeline artifact permissions and do not commit plans.

## Pull Request Behavior

Pull requests trigger formatting and Terraform validation. The plan stages should run, but the apply stages are disabled by the pipeline condition for pull requests.

Main-branch builds plan first and only apply after the required Azure DevOps environment approvals are satisfied.

## Adding the Pipeline

In Azure DevOps:

1. Open Pipelines and select `New pipeline`
2. Choose Azure Repos Git or GitHub
3. Select this repository
4. Choose `Existing Azure Pipelines YAML file`
5. Select `pipelines/azure-pipelines.yml`
6. Configure the variables and service connection
7. Create approvals on `Mind-Energy-DEV` and `Mind-Energy-TEST`
8. Save and run

## Security Requirements

- Never use Azure account keys for Terraform state
- Restrict the service connection to required subscriptions or resource groups
- Use federated credentials instead of client-secret credentials where possible
- Keep real CIDRs, public keys, and unique resource names in protected pipeline variables
- Scan pull requests for secrets and state files
- Require approval for every apply

## Troubleshooting

### Service connection name not found

Create `Mind-Energy-Azure` or change the pipeline input and template task from the single Azure DevOps service-connection name.

### Backend authentication failure

Confirm that the pipeline identity has `Storage Blob Data Contributor` on the state storage account and can read the resource group containing it.

### Missing Terraform variables

Add the required pipeline variables and link the variable group. Required values include the admin CIDR, VM public key, storage account name, and DEV ACR name.

### Plan artifact missing at apply

Apply stages download plans from the plan stage. Inspect the plan publish and download artifact names, and confirm that the plan stage succeeded.

### Apply runs before approval

Azure DevOps environment approvals are configured on the environment, not inside Terraform. Verify that approval checks are enabled on `Mind-Energy-DEV` and `Mind-Energy-TEST`.
