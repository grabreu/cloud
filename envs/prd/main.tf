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

resource "azurerm_monitor_action_group" "cloud" {
  name                = "ag-${var.workload}-${local.suffix}"
  resource_group_name = azurerm_resource_group.cloud.name
  short_name          = var.workload

  email_receiver {
    name          = "owner"
    email_address = data.azurerm_key_vault_secret.alert_email.value
  }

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

resource "azurerm_cosmosdb_account" "cloud" {
  name                = "cosmos-${var.workload}-${local.suffix}"
  location            = azurerm_resource_group.cloud.location
  resource_group_name = azurerm_resource_group.cloud.name

  offer_type                   = "Standard"
  free_tier_enabled            = true
  local_authentication_enabled = false

  capabilities {
    name = "EnableNoSQLVectorSearch"
  }

  capacity {
    total_throughput_limit = 1000
  }

  consistency_policy {
    consistency_level = "Session"
  }

  geo_location {
    location          = azurerm_resource_group.cloud.location
    failover_priority = 0
  }

  tags = local.tags
}

resource "azurerm_cognitive_account" "cloud" {
  name                = "oai-${var.workload}-${local.suffix}"
  location            = azurerm_resource_group.cloud.location
  resource_group_name = azurerm_resource_group.cloud.name

  kind                  = "OpenAI"
  sku_name              = "S0"
  custom_subdomain_name = "oai-${var.workload}-${local.suffix}"
  local_auth_enabled    = false

  tags = local.tags
}

resource "azurerm_cognitive_deployment" "embedding" {
  name                 = "text-embedding-3-small"
  cognitive_account_id = azurerm_cognitive_account.cloud.id

  version_upgrade_option = "NoAutoUpgrade"

  model {
    format  = "OpenAI"
    name    = "text-embedding-3-small"
    version = "1"
  }

  sku {
    name     = "GlobalStandard"
    capacity = 10
  }
}

resource "azurerm_role_assignment" "openai_user" {
  scope                = azurerm_cognitive_account.cloud.id
  role_definition_name = "Cognitive Services OpenAI User"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_mssql_server" "cloud" {
  name                = "sql-${var.workload}-${local.suffix}"
  location            = azurerm_resource_group.cloud.location
  resource_group_name = azurerm_resource_group.cloud.name

  version             = "12.0"
  minimum_tls_version = "1.2"

  azuread_administrator {
    login_username              = "owner"
    object_id                   = data.azurerm_client_config.current.object_id
    azuread_authentication_only = true
  }

  tags = local.tags
}

resource "azurerm_mssql_firewall_rule" "azure_services" {
  name             = "AllowAllWindowsAzureIps"
  server_id        = azurerm_mssql_server.cloud.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}

resource "cloudflare_dns_record" "resend_send" {
  zone_id = data.cloudflare_zone.main.zone_id
  name    = "send.notify.grabreu.dev"
  type    = "CNAME"
  content = "send.forge.rmta.net"
  ttl     = 1
  proxied = false
}

resource "cloudflare_dns_record" "resend_return" {
  zone_id = data.cloudflare_zone.main.zone_id
  name    = "rsend.notify.grabreu.dev"
  type    = "CNAME"
  content = "rsend-sae1.forge.rmta.net"
  ttl     = 1
  proxied = false
}

resource "cloudflare_dns_record" "resend_dkim" {
  zone_id = data.cloudflare_zone.main.zone_id
  name    = "resend._domainkey.notify.grabreu.dev"
  type    = "TXT"
  content = "\"p=MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQDgz6u8jlTfWRcGWSfPg2WpYgvnfzhhp+eElk54qxRi7G4Yf/pbgy477c9p/6CYlV/482VjgjAcYhelUktJaT9r2PtPpbxxZmAEALaV9WIDcvkI8JIUvL59f5x9/hcegowzLE0UFnFXU7kUXgCmwkVsoH44667l+Zc+aVtKHYsL6wIDAQAB\""
  ttl     = 1
  proxied = false
}

resource "cloudflare_dns_record" "dmarc" {
  zone_id = data.cloudflare_zone.main.zone_id
  name    = "_dmarc.grabreu.dev"
  type    = "TXT"
  content = "\"v=DMARC1; p=none;\""
  ttl     = 1
  proxied = false
}
