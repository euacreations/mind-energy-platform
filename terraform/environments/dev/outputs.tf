output "resource_group_name" {
  value = azurerm_resource_group.this.name
}

output "virtual_network_id" {
  value = module.networking.vnet_id
}

output "management_subnet_id" {
  value = module.networking.management_subnet_id
}

output "workload_subnet_id" {
  value = module.networking.workload_subnet_id
}

output "linux_vm_id" {
  value = module.linux_vm.id
}

output "linux_vm_public_ip" {
  value = module.linux_vm.public_ip_address
}

output "linux_vm_principal_id" {
  value     = module.linux_vm.principal_id
  sensitive = true
}

output "storage_account_name" {
  value = azurerm_storage_account.this.name
}

output "key_vault_uri" {
  value = azurerm_key_vault.this.vault_uri
}

output "aks_subnet_id" {
  value = module.networking.aks_subnet_id
}

output "container_registry_login_server" {
  value = module.container_registry.login_server
}

output "aks_cluster_name" {
  value = module.aks.name
}

output "aks_kube_config" {
  value     = module.aks.kube_config
  sensitive = true
}

output "log_analytics_workspace_id" {
  value = module.observability.workspace_id
}

output "log_analytics_workspace_name" {
  value = module.observability.workspace_name
}

output "monitor_action_group_id" {
  value = module.observability.action_group_id
}