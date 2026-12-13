data "azurerm_client_config" "current" {}

data "cloudflare_zone" "main" {
  filter = {
    name = "grabreu.dev"
  }
}
