resource "azurerm_resource_group" "this" {
  name     = var.resource_group_name
  location = var.location

  tags = local.common_tags
}

locals {
  common_tags = {
    project     = "mind-energy-platform"
    environment = "dev"
    managed_by  = "terraform"
    owner       = "platform-engineering"
  }
}

moved {
  from = azurerm_network_security_rule.management_ssh
  to   = module.management_ssh_rule.azurerm_network_security_rule.management_ssh
}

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

module "management_ssh_rule" {
  source = "../../modules/network-security-rule"

  admin_source_cidr           = var.admin_source_cidr
  resource_group_name         = azurerm_resource_group.this.name
  network_security_group_name = azurerm_network_security_group.management.name
}

module "linux_vm" {
  source = "../../modules/linux-vm"

  name                = "mind-platform-dev"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  subnet_id           = module.networking.management_subnet_id
  admin_username      = var.vm_admin_username
  ssh_public_key      = var.vm_ssh_public_key
  size                = var.vm_size
  cloud_init          = <<-EOT
    #cloud-config
    package_update: true
    packages:
      - curl
      - git
      - ca-certificates
    runcmd:
      - systemctl enable --now ssh
  EOT
  tags                = local.common_tags
}

resource "azurerm_storage_account" "this" {
  name                            = var.storage_account_name
  resource_group_name             = azurerm_resource_group.this.name
  location                        = azurerm_resource_group.this.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  account_kind                    = "StorageV2"
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false

  tags = local.common_tags
}

data "azurerm_client_config" "this" {}

resource "azurerm_key_vault" "this" {
  name                          = "kv-mind-platform-dev"
  location                      = azurerm_resource_group.this.location
  resource_group_name           = azurerm_resource_group.this.name
  tenant_id                     = data.azurerm_client_config.this.tenant_id
  sku_name                      = "standard"
  rbac_authorization_enabled    = true
  purge_protection_enabled      = false
  soft_delete_retention_days    = 7
  public_network_access_enabled = true

  tags = local.common_tags
}

resource "azurerm_role_assignment" "vm_key_vault_secrets_user" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = module.linux_vm.principal_id
}

module "container_registry" {
  source = "../../modules/container-registry"

  name                = var.acr_name
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  tags                = local.common_tags
}

module "aks" {
  source = "../../modules/aks"

  name                = var.aks_cluster_name
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  dns_prefix          = var.aks_dns_prefix
  subnet_id           = module.networking.aks_subnet_id
  node_count          = var.aks_node_count
  vm_size             = var.aks_vm_size
  tags                = local.common_tags
}

resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                = module.container_registry.id
  role_definition_name = "AcrPull"
  principal_id         = module.aks.kubelet_principal_id
}

module "observability" {
  source = "../../modules/observability"

  workspace_name      = "law-mind-platform-dev"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  environment         = "dev"
  retention_days      = var.log_retention_days
  aks_id              = module.aks.id
  acr_id              = module.container_registry.id
  alert_emails        = var.alert_emails
  tags                = local.common_tags
}