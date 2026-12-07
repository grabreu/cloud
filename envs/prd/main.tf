resource "azurerm_resource_group" "cloud" {
  name     = "rg-${var.workload}-${local.suffix}"
  location = var.location

  tags = local.tags
}

resource "azurerm_log_analytics_workspace" "cloud" {
  name                = "log-${var.workload}-${local.suffix}"
  location            = azurerm_resource_group.cloud.location
  resource_group_name = azurerm_resource_group.cloud.name

  sku               = "PerGB2018"
  retention_in_days = var.log_retention_days
  daily_quota_gb    = var.log_daily_quota_gb

  tags = local.tags
}

resource "azurerm_container_app_environment" "cloud" {
  name                = "cae-${var.workload}-${local.suffix}"
  location            = azurerm_resource_group.cloud.location
  resource_group_name = azurerm_resource_group.cloud.name

  logs_destination           = "log-analytics"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.cloud.id

  workload_profile {
    name                  = "Consumption"
    workload_profile_type = "Consumption"
  }

  tags = local.tags
}

resource "azurerm_key_vault" "cloud" {
  name                = "kv-${var.workload}-${local.suffix}"
  location            = azurerm_resource_group.cloud.location
  resource_group_name = azurerm_resource_group.cloud.name
  tenant_id           = data.azurerm_client_config.current.tenant_id

  sku_name                   = "standard"
  rbac_authorization_enabled = true
  soft_delete_retention_days = 7

  tags = local.tags
}

resource "azurerm_role_assignment" "secrets_officer" {
  scope                = azurerm_key_vault.cloud.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}
