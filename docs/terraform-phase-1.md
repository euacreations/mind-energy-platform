# Terraform Phase 1: Foundation

This phase establishes the Terraform and Azure foundation used by the Mind Energy platform lab.

## Objectives

- Install Terraform and Azure CLI
- Authenticate the local workstation to Azure
- Configure the AzureRM provider
- Define Terraform variables and outputs
- Create a resource group
- Understand local and remote state

## Prerequisites

Install the required tools:

```sh
terraform -version
az version
az login
```

Select the subscription that will receive the lab resources:

```sh
az account list --output table
az account set --subscription "<subscription-id>"
az account show --output table
```

Confirm that the identity used for Terraform can create resource groups and networking resources in the subscription.

## Repository Layout

Terraform roots are kept separately for each environment:

```text
terraform/
├── environments/
│   ├── dev/
│   └── test/
├── modules/
│   └── networking/
└── bootstrap/
    └── state/
```

The environment directories are Terraform roots. Run Terraform from inside the environment rather than from the repository root.

## Provider Configuration

Both environment roots require Terraform 1.10 or later and AzureRM provider 5.x:

```hcl
terraform {
  required_version = ">= 1.10.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.0"
    }
  }
}

provider "azurerm" {
  features {}
  use_cli = true
}
```

The Azure CLI supplies authentication locally. Production CI/CD systems should use an Azure workload identity or service principal instead of a personal CLI login.

## Variables and Outputs

Use a default for safe lab values and a required variable for environment-specific secrets or unique names.

```hcl
variable "location" {
  type    = string
  default = "westus3"
}

variable "resource_group_name" {
  type    = string
  default = "rg-mind-platform-lab"
}
```

Keep real values in an ignored `terraform.tfvars` file:

```sh
cp terraform/environments/dev/terraform.tfvars.example \
  terraform/environments/dev/terraform.tfvars
```

Use example files as templates only. `terraform.tfvars`, `backend.hcl`, state files, and plans must not be committed.

## Resource Group

Each environment creates a resource group owned by that root:

```hcl
resource "azurerm_resource_group" "this" {
  name     = var.resource_group_name
  location = var.location

  tags = local.common_tags
}
```

The DEV resource group is environment-specific and should not be shared with TEST. The resource group's name may be changed through variables, but an existing Terraform state must be reconciled before applying.

## State Basics

Terraform state maps configuration addresses to Azure resource IDs. Do not edit state manually.

Useful state checks:

```sh
cd terraform/environments/dev
terraform init -backend=false
terraform validate
terraform state list
terraform output
```

A local state file is useful for an individual lab. The lab also includes an Azure Blob backend for Phase 3 so state can be shared safely and locked during operations.

## Initial Workflow

The normal workflow for DEV is:

```sh
cd terraform/environments/dev
terraform fmt
terraform init
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
terraform output
```

Always review the plan before applying. A plan may show resource recreation or deletion because of state drift or changed immutable values.

## Troubleshooting

### No subscription or authentication

```sh
az login
az account show
az account set --subscription "<subscription-id>"
```

### Provider initialization failures

Run `terraform init -upgrade` only after reviewing provider constraint changes.

### State mismatch

Check which resources Terraform knows with:

```sh
terraform state list
```

If Azure resources exist but are absent from state, do not apply blindly. Import or reconcile them using a documented migration procedure.

### Sensitive files detected

Check for accidentally staged files:

```sh
git diff --cached --name-only
git check-ignore -v terraform/environments/dev/terraform.tfstate
```
