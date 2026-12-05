# Terraform Phase 2: Azure Networking and Security

This phase creates the network and security foundation for DEV and TEST.

## Objectives

- Create Azure Virtual Networks
- Create management and workload subnets
- Create Network Security Groups
- Add an inbound SSH rule
- Associate NSGs with subnets
- Reuse networking and security modules

## Address Plan

The environments use separate address spaces:

| Environment | VNet CIDR | Management subnet | Workload subnet | Optional AKS subnet |
|---|---:|---:|---:|---:|
| DEV | `10.20.0.0/16` | `10.20.1.0/24` | `10.20.2.0/24` | `10.20.3.0/24` |
| TEST | `10.30.0.0/16` | `10.30.1.0/24` | `10.30.2.0/24` | Not assigned |

These ranges must remain non-overlapping if environments or VNets are peered in a later phase.

## Networking Module

The shared module creates:

- An Azure Virtual Network
- A management subnet
- A workload subnet
- An optional AKS subnet

For DEV:

```hcl
module "networking" {
  source = "../../modules/networking"

  vnet_name                = var.vnet_name
  location                 = azurerm_resource_group.this.location
  resource_group_name      = azurerm_resource_group.this.name
  address_space            = var.address_space
  management_subnet_prefix = var.management_subnet_prefix
  workload_subnet_prefix   = var.workload_subnet_prefix
  aks_subnet_prefix        = var.aks_subnet_prefix

  tags = local.common_tags
}
```

TEST passes only the DEV-compatible management and workload settings, so no AKS subnet is created unless `aks_subnet_prefix` is supplied.

Validate CIDR overlap with Azure network planning tools before adding peering or additional subnets.

## Network Security Groups

Each environment creates separate management and workload NSGs:

- `nsg-management` protects the management subnet
- `nsg-workload` protects the workload subnet

The NSGs are associated at subnet scope:

```hcl
resource "azurerm_subnet_network_security_group_association" "management" {
  subnet_id                 = module.networking.management_subnet_id
  network_security_group_id = azurerm_network_security_group.management.id
}
```

Subnet associations ensure traffic policy is inherited by interfaces placed in that subnet.

## Management SSH Access

The reusable security-rule module opens TCP port 22 only to the configured administrator CIDR:

```hcl
module "management_ssh_rule" {
  source = "../../modules/network-security-rule"

  admin_source_cidr           = var.admin_source_cidr
  resource_group_name         = azurerm_resource_group.this.name
  network_security_group_name = azurerm_network_security_group.management.name
}
```

Set the source to a specific public IPv4 address with `/32` when possible:

```hcl
admin_source_cidr = "203.0.113.10/32"
```

The example address uses TEST-NET range and is not a real source. The module rejects `0.0.0.0/0` to prevent unrestricted internet SSH.

Do not commit a real CIDR if that information should remain private.

## Module Reuse

```text
terraform/modules/networking/
terraform/modules/network-security-rule/
terraform/environments/dev/
terraform/environments/test/
```

Environment roots call shared modules and supply their own names and CIDRs. This separates infrastructure while keeping network behavior consistent.

## Deployment Workflow

Initialize and validate from each environment root:

```sh
cd terraform/environments/dev
terraform fmt
terraform init -backend=false
terraform validate
terraform plan
```

For TEST:

```sh
cd terraform/environments/test
terraform fmt
terraform init -backend=false
terraform validate
terraform plan
```

Run plans separately because their state and CIDRs differ.

## Verify Azure Resources

After a reviewed apply:

```sh
az network vnet list --resource-group <resource-group> --output table
az network vnet subnet list \
  --resource-group <resource-group> \
  --vnet-name <vnet-name> \
  --output table
az network nsg list --resource-group <resource-group> --output table
az network nsg rule list \
  --resource-group <resource-group> \
  --nsg-name nsg-management \
  --output table
```

Confirm the NSG is associated with the management subnet through Terraform outputs or Azure Portal diagnostics.

## Troubleshooting

### CIDR overlap

Azure rejects overlapping subnet prefixes inside a VNet. Inspect both the VNet address space and every subnet prefix before changing variables.

### SSH rule not effective

Check:

- The source IP is the public IP visible to Azure
- The CIDR includes the correct `/32` suffix
- The management NSG is associated with the management subnet
- The Linux VM NIC is in the management subnet
- Azure Firewall or routing rules are not also blocking access

### NSG association conflict

Terraform may show replacement or dependency errors if the subnet and association are being created in the wrong order. The association should depend on both the subnet ID and NSG ID, which the module and environment references provide.

### Test and DEV share resources

If DEV and TEST appear to manage the same resource, verify their separate resource-group names, backend keys, state locations, and VNet names. Never run a DEV plan while using TEST state.
