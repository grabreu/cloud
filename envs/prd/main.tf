resource "azurerm_resource_group" "cloud" {
  name     = "rg-${var.workload}-${local.suffix}"
  location = var.location

  tags = local.tags
}
