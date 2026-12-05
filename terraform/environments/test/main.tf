resource "azurerm_resource_group" "this" {
  name     = var.resource_group_name
  location = var.location

  tags = local.common_tags
}

locals {
  common_tags = {
    project     = "mind-energy-platform"
    environment = "test"
    managed_by  = "terraform"
    owner       = "platform-engineering"
  }
}

module "networking" {
  source = "../../modules/networking"

  vnet_name                = var.vnet_name
  location                 = azurerm_resource_group.this.location
  resource_group_name      = azurerm_resource_group.this.name
  address_space            = var.address_space
  management_subnet_prefix = var.management_subnet_prefix
  workload_subnet_prefix   = var.workload_subnet_prefix

  tags = local.common_tags
}

module "management_ssh_rule" {
  source = "../../modules/network-security-rule"

  admin_source_cidr           = var.admin_source_cidr
  resource_group_name         = azurerm_resource_group.this.name
  network_security_group_name = azurerm_network_security_group.management.name
}
