data "azurerm_client_config" "current" {}

data "cloudflare_zone" "main" {
  filter = {
    name = "grabreu.dev"
  }
}

data "azurerm_key_vault_secret" "alert_email" {
  name         = "alert-email"
  key_vault_id = azurerm_key_vault.cloud.id
}
