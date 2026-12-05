resource "azurerm_log_analytics_workspace" "this" {
  name                = var.workspace_name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = var.retention_days
  tags                = var.tags
}

resource "azurerm_monitor_diagnostic_setting" "aks" {
  count                      = var.aks_id == null ? 0 : 1
  name                       = "send-aks-to-log-analytics"
  target_resource_id         = var.aks_id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  enabled_log {
    category = "kube-apiserver"
  }

  enabled_log {
    category = "kube-controller-manager"
  }

  enabled_log {
    category = "kube-scheduler"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "acr" {
  count                      = var.acr_id == null ? 0 : 1
  name                       = "send-acr-to-log-analytics"
  target_resource_id         = var.acr_id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  enabled_log {
    category = "ContainerRegistryRepositoryEvents"
  }

  enabled_log {
    category = "ContainerRegistryLoginEvents"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_action_group" "this" {
  count               = length(var.alert_emails) > 0 ? 1 : 0
  name                = "ag-${var.environment}-platform"
  resource_group_name = var.resource_group_name
  short_name          = substr("${var.environment}-platform", 0, 12)

  dynamic "email_receiver" {
    for_each = var.alert_emails
    content {
      name          = replace(email_receiver.value, "@", "-")
      email_address = email_receiver.value
    }
  }
}

resource "azurerm_monitor_metric_alert" "aks_node_cpu" {
  count               = var.aks_id == null ? 0 : 1
  name                = "aks-node-cpu-high"
  resource_group_name = var.resource_group_name
  scopes              = [var.aks_id]
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT15M"
  description         = "Alerts when AKS node CPU exceeds 80 percent for 15 minutes."

  criteria {
    metric_namespace = "Microsoft.ContainerService/managedClusters"
    metric_name      = "node_cpu_usage_percentage"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  dynamic "action" {
    for_each = length(var.alert_emails) > 0 ? azurerm_monitor_action_group.this : []
    content {
      action_group_id = action.value.id
    }
  }

  tags = var.tags
}
