output "workspace_id" {
  value = azurerm_log_analytics_workspace.this.id
}

output "workspace_name" {
  value = azurerm_log_analytics_workspace.this.name
}

output "action_group_id" {
  value = length(azurerm_monitor_action_group.this) > 0 ? azurerm_monitor_action_group.this[0].id : null
}
