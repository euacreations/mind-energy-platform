# Terraform Phase 4: DEV Linux Infrastructure

The DEV root now provisions:

- One Ubuntu 22.04 Linux VM in the management subnet
- A Standard public IP and network interface
- SSH access restricted by the management NSG to `admin_source_cidr`
- A system-assigned managed identity
- A Linux Storage V2 account
- An Azure Key Vault using Azure AD RBAC
- A `Key Vault Secrets User` role assignment for the VM identity

## Configure DEV

Copy the example input file and replace every lab placeholder:

```sh
cp terraform/environments/dev/terraform.tfvars.example terraform/environments/dev/terraform.tfvars
```

Use an Ed25519 or RSA public key in `vm_ssh_public_key`. The private key must remain on the local workstation.

Set `storage_account_name` to a globally unique name containing only lowercase letters and numbers. It must not exceed 24 characters.

The current DEV example uses `Standard_D2_v4` for the VM. Azure SKU availability and vCPU quota vary by subscription and region; verify both before applying. This lab subscription has no Bsv2-family quota in West US 3.

## Initialize and review

After migrating or initializing the DEV remote backend:

```sh
cd terraform/environments/dev
terraform init -backend-config=backend.hcl
terraform validate
terraform plan -out=tfplan
```

Review the public IP, VM size, NSG source CIDR, storage account name, and Key Vault name before applying.

## Apply and connect

```sh
terraform apply tfplan
terraform output linux_vm_public_ip
ssh -i <private-key> azureadmin@<linux_vm_public_ip>
```

The VM uses password authentication disabled and expects the public key supplied in `terraform.tfvars`. TEST remains unchanged until DEV is verified.
