###############################################################################
# Networking Module (Single Subscription Demo)
# - Creates Hub VNet + GatewaySubnet + AzureFirewallSubnet
# - Creates Spoke VNet + app subnet + private-endpoints subnet
# - Creates Hub <-> Spoke peering (same region)
###############################################################################

resource "azurerm_virtual_network" "hub" {
  name                = "${var.name_prefix}-hub-vnet-${var.region_suffix}"
  resource_group_name = var.resource_group_name
  location            = var.location
  address_space       = var.hub_vnet_address_space
  tags                = var.tags
}

resource "azurerm_subnet" "hub_gateway" {
  name                 = "GatewaySubnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [cidrsubnet(var.hub_vnet_address_space[0], 8, 0)]
}

resource "azurerm_subnet" "hub_firewall" {
  name                 = "AzureFirewallSubnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [cidrsubnet(var.hub_vnet_address_space[0], 8, 1)]
}

resource "azurerm_virtual_network" "spoke" {
  name                = "${var.name_prefix}-spoke-vnet-${var.region_suffix}"
  resource_group_name = var.resource_group_name
  location            = var.location
  address_space       = var.spoke_vnet_address_space
  tags                = var.tags
}

resource "azurerm_subnet" "spoke_app" {
  name                 = "${var.name_prefix}-app-snet-${var.region_suffix}"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke.name
  address_prefixes     = [var.spoke_app_subnet_prefix]
}

resource "azurerm_subnet" "spoke_aks" {
  count                = var.spoke_aks_subnet_prefix != "" ? 1 : 0
  name                 = "${var.name_prefix}-aks-snet-${var.region_suffix}"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke.name
  address_prefixes     = [var.spoke_aks_subnet_prefix]
}

resource "azurerm_subnet" "spoke_private_endpoints" {
  name                 = "${var.name_prefix}-pep-snet-${var.region_suffix}"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke.name
  address_prefixes     = [var.spoke_private_endpoints_prefix]
}

# Hub -> Spoke peering
resource "azurerm_virtual_network_peering" "hub_to_spoke" {
  name                      = "${var.name_prefix}-peer-hub2spoke-${var.region_suffix}"
  resource_group_name       = var.resource_group_name
  virtual_network_name      = azurerm_virtual_network.hub.name
  remote_virtual_network_id = azurerm_virtual_network.spoke.id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}

# Spoke -> Hub peering
resource "azurerm_virtual_network_peering" "spoke_to_hub" {
  name                      = "${var.name_prefix}-peer-spoke2hub-${var.region_suffix}"
  resource_group_name       = var.resource_group_name
  virtual_network_name      = azurerm_virtual_network.spoke.name
  remote_virtual_network_id = azurerm_virtual_network.hub.id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}
