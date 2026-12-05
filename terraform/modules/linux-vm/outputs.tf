output "id" {
  value = azurerm_linux_virtual_machine.this.id
}

output "name" {
  value = azurerm_linux_virtual_machine.this.name
}

output "principal_id" {
  value = azurerm_linux_virtual_machine.this.identity[0].principal_id
}

output "public_ip_address" {
  value = azurerm_public_ip.this.ip_address
}

output "network_interface_id" {
  value = azurerm_network_interface.this.id
}
