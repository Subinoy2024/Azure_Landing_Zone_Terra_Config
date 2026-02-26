locals {
  # Naming convention: {project}-{environment}-{component}-{region_suffix}
  name_prefix = "${var.project_name}-${var.environment}"

  common_tags = merge(var.tags, {
    project     = var.project_name
    environment = var.environment
    managed_by  = "terraform"
    pattern     = "active-active-global-routing"
  })

  # Determine Front Door SKU
  frontdoor_sku = var.enable_frontdoor_premium ? "Premium_AzureFrontDoor" : "Standard_AzureFrontDoor"

  # Region short names for resource naming
  region_short = {
    eastus        = "eus"
    eastus2       = "eus2"
    westus        = "wus"
    westus2       = "wus2"
    centralus     = "cus"
    northeurope   = "neu"
    westeurope    = "weu"
    uksouth       = "uks"
    ukwest        = "ukw"
    southeastasia = "sea"
    eastasia      = "eas"
    australiaeast = "aue"
    japaneast     = "jpe"
    canadacentral = "cac"
  }

  region_a_short = lookup(local.region_short, var.primary_region, substr(var.primary_region, 0, 4))
  region_b_short = lookup(local.region_short, var.secondary_region, substr(var.secondary_region, 0, 4))
}
