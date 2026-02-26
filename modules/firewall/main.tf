###############################################################################
# Azure Firewall Module (Per Region)
# Creates:
#  - Public IP (Standard, Static)
#  - Firewall Policy (Standard/Premium)
#  - Azure Firewall with IP configuration
###############################################################################

resource "azurerm_public_ip" "this" {
  name                = "${var.name_prefix}-pip-fw"
  resource_group_name = var.resource_group_name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_firewall_policy" "this" {
  name                = "${var.name_prefix}-fwpol"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = var.sku_tier
  tags                = var.tags
}

resource "azurerm_firewall" "this" {
  name                = "${var.name_prefix}-azfw"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku_name            = "AZFW_VNet"
  sku_tier            = var.sku_tier
  firewall_policy_id  = azurerm_firewall_policy.this.id
  tags                = var.tags

  ip_configuration {
    name                 = "configuration"
    subnet_id            = var.firewall_subnet_id
    public_ip_address_id = azurerm_public_ip.this.id
  }
}

# Note: No explicit rule collections are created by default (keep it safe).
# Add application/network rules later based on your needs.
