# Management Network Security Group
resource "azurerm_network_security_group" "management" {
  name                = "nsg-management"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name

  tags = local.common_tags
}

# Workload Network Security Group
resource "azurerm_network_security_group" "workload" {
  name                = "nsg-workload"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name

  tags = local.common_tags
}

# Associate management NSG with management subnet
resource "azurerm_subnet_network_security_group_association" "management" {
  subnet_id                 = module.networking.management_subnet_id
  network_security_group_id = azurerm_network_security_group.management.id
}

# Associate workload NSG with workload subnet
resource "azurerm_subnet_network_security_group_association" "workload" {
  subnet_id                 = module.networking.workload_subnet_id
  network_security_group_id = azurerm_network_security_group.workload.id
}
