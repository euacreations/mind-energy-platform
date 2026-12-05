output "vnet_id" {
  value = azurerm_virtual_network.this.id
}

output "management_subnet_id" {
  value = azurerm_subnet.management.id
}

output "workload_subnet_id" {
  value = azurerm_subnet.workload.id
}

output "aks_subnet_id" {
  value = length(azurerm_subnet.aks) > 0 ? azurerm_subnet.aks[0].id : null
}
