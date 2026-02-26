###############################################################################
# Personal Portfolio Azure Landing Zone (Single Subscription)
#
# Focus:
#  - Dual-region Hub-Spoke network (Region A + Region B)
#  - Azure Firewall in each Hub (optional)
#  - App Service origins in both regions (container-based demo app)
#  - Azure Front Door (Standard/Premium) Active-Active routing + WAF
#  - Central Log Analytics + Diagnostics + Basic Alerts
#
# Notes:
#  - No Entra ID groups, no Azure Policy, no Management Groups
###############################################################################

###############################################################################
# Resource Groups
###############################################################################

resource "azurerm_resource_group" "global" {
  name     = "rg-${local.name_prefix}-global"
  location = var.primary_region
  tags     = local.common_tags
}

resource "azurerm_resource_group" "region_a" {
  name     = "rg-${local.name_prefix}-${local.region_a_short}"
  location = var.primary_region
  tags     = local.common_tags
}

resource "azurerm_resource_group" "region_b" {
  name     = "rg-${local.name_prefix}-${local.region_b_short}"
  location = var.secondary_region
  tags     = local.common_tags
}

###############################################################################
# Log Analytics Workspace (Central Monitoring)
###############################################################################

resource "azurerm_log_analytics_workspace" "central" {
  count = var.log_analytics_workspace_id == "" ? 1 : 0

  name                = "${local.name_prefix}-law"
  resource_group_name = azurerm_resource_group.global.name
  location            = var.primary_region
  sku                 = "PerGB2018"
  retention_in_days   = var.log_retention_days
  tags                = local.common_tags
}

locals {
  law_id = var.log_analytics_workspace_id != "" ? var.log_analytics_workspace_id : azurerm_log_analytics_workspace.central[0].id
}

###############################################################################
# Action Group (Alert Notifications)
###############################################################################

resource "azurerm_monitor_action_group" "alerts" {
  name                = "${local.name_prefix}-ag"
  resource_group_name = azurerm_resource_group.global.name
  short_name          = substr(var.project_name, 0, 12)
  tags                = local.common_tags

  dynamic "email_receiver" {
    for_each = var.alert_action_group_email != "" ? [1] : []
    content {
      name          = "primary-email"
      email_address = var.alert_action_group_email
    }
  }
}

###############################################################################
# Networking - Region A (Hub + Spoke + Peering)
###############################################################################

module "network_region_a" {
  source = "../../modules/landing_zone_network"

  name_prefix                    = local.name_prefix
  resource_group_name            = azurerm_resource_group.region_a.name
  location                       = var.primary_region
  region_suffix                  = local.region_a_short
  hub_vnet_address_space         = var.hub_vnet_address_space_region_a
  spoke_vnet_address_space       = var.spoke_vnet_address_space_region_a
  spoke_app_subnet_prefix        = var.spoke_app_subnet_prefix_region_a
  spoke_private_endpoints_prefix = var.spoke_private_endpoints_subnet_prefix_region_a
  spoke_aks_subnet_prefix        = var.spoke_aks_subnet_prefix_region_a
  tags                           = local.common_tags
}

###############################################################################
# Networking - Region B (Hub + Spoke + Peering)
###############################################################################

module "network_region_b" {
  source = "../../modules/landing_zone_network"

  name_prefix                    = local.name_prefix
  resource_group_name            = azurerm_resource_group.region_b.name
  location                       = var.secondary_region
  region_suffix                  = local.region_b_short
  hub_vnet_address_space         = var.hub_vnet_address_space_region_b
  spoke_vnet_address_space       = var.spoke_vnet_address_space_region_b
  spoke_app_subnet_prefix        = var.spoke_app_subnet_prefix_region_b
  spoke_private_endpoints_prefix = var.spoke_private_endpoints_subnet_prefix_region_b
  spoke_aks_subnet_prefix        = var.spoke_aks_subnet_prefix_region_b
  tags                           = local.common_tags
}

###############################################################################
# Azure Firewall (optional) - Region A + Region B
###############################################################################

module "firewall_region_a" {
  source = "../../modules/firewall"
  count  = var.enable_firewall ? 1 : 0

  name_prefix         = "${local.name_prefix}-${local.region_a_short}"
  resource_group_name = azurerm_resource_group.region_a.name
  location            = var.primary_region
  sku_tier            = var.firewall_sku_tier
  hub_vnet_id         = module.network_region_a.hub_vnet_id
  firewall_subnet_id  = module.network_region_a.hub_firewall_subnet_id
  tags                = local.common_tags
}

module "firewall_region_b" {
  source = "../../modules/firewall"
  count  = var.enable_firewall ? 1 : 0

  name_prefix         = "${local.name_prefix}-${local.region_b_short}"
  resource_group_name = azurerm_resource_group.region_b.name
  location            = var.secondary_region
  sku_tier            = var.firewall_sku_tier
  hub_vnet_id         = module.network_region_b.hub_vnet_id
  firewall_subnet_id  = module.network_region_b.hub_firewall_subnet_id
  tags                = local.common_tags
}

###############################################################################
# App Service Origins - Region A + Region B
###############################################################################

module "app_region_a" {
  source = "../../modules/app_service_region"

  name_prefix         = "${local.name_prefix}-${local.region_a_short}"
  resource_group_name = azurerm_resource_group.region_a.name
  location            = var.primary_region
  sku_name            = var.app_service_sku_name
  container_image     = var.app_container_image
  tags                = local.common_tags
}

module "app_region_b" {
  source = "../../modules/app_service_region"

  name_prefix         = "${local.name_prefix}-${local.region_b_short}"
  resource_group_name = azurerm_resource_group.region_b.name
  location            = var.secondary_region
  sku_name            = var.app_service_sku_name
  container_image     = var.app_container_image
  tags                = local.common_tags
}

###############################################################################
# AKS (optional) - Region A Microservices Backend (/api/*)
###############################################################################

module "aks_region_a" {
  source = "../../modules/aks_region"
  count  = var.enable_aks ? 1 : 0

  name_prefix              = "${local.name_prefix}-${local.region_a_short}"
  resource_group_name      = azurerm_resource_group.region_a.name
  location                 = var.primary_region
  dns_prefix               = "${local.name_prefix}-${local.region_a_short}"
  kubernetes_version       = var.aks_kubernetes_version
  node_vm_size             = var.aks_node_vm_size
  node_count               = var.aks_node_count
  vnet_subnet_id           = module.network_region_a.spoke_aks_subnet_id != null ? module.network_region_a.spoke_aks_subnet_id : module.network_region_a.spoke_app_subnet_id
  node_resource_group_name = "rg-${local.name_prefix}-${local.region_a_short}-aks-nodes"

  enable_ingress_nginx        = var.enable_ingress_nginx
  ingress_public_ip_dns_label = var.aks_ingress_public_ip_dns_label

  tags = local.common_tags
}


###############################################################################
# AKS (optional DR) - Region B Microservices Backend (/api/* failover)
###############################################################################

module "aks_region_b" {
  source = "../../modules/aks_region"
  count  = (var.enable_aks && var.enable_aks_dr) ? 1 : 0

  name_prefix              = "${local.name_prefix}-${local.region_b_short}"
  resource_group_name      = azurerm_resource_group.region_b.name
  location                 = var.secondary_region
  dns_prefix               = "${local.name_prefix}-${local.region_b_short}"
  kubernetes_version       = var.aks_kubernetes_version
  node_vm_size             = var.aks_node_vm_size
  node_count               = var.aks_node_count
  vnet_subnet_id           = module.network_region_b.spoke_aks_subnet_id != null ? module.network_region_b.spoke_aks_subnet_id : module.network_region_b.spoke_app_subnet_id
  node_resource_group_name = "rg-${local.name_prefix}-${local.region_b_short}-aks-nodes"

  enable_ingress_nginx        = var.enable_ingress_nginx
  ingress_public_ip_dns_label = var.aks_ingress_public_ip_dns_label != "" ? "${var.aks_ingress_public_ip_dns_label}-b" : ""

  tags = local.common_tags
}



###############################################################################
# WAF Policy (Front Door)
###############################################################################

module "waf" {
  source = "../../modules/global_waf"
  count  = var.enable_waf ? 1 : 0

  name_prefix          = local.name_prefix
  resource_group_name  = azurerm_resource_group.global.name
  sku_name             = local.frontdoor_sku
  waf_mode             = var.waf_mode
  allowed_ip_ranges    = var.allowed_ip_ranges
  geo_block_countries  = var.geo_block_countries
  rate_limit_threshold = var.rate_limit_threshold
  tags                 = local.common_tags
}

###############################################################################
# Azure Front Door (Global Load Balancer) - Active-Active
###############################################################################

module "frontdoor" {
  source = "../../modules/global_frontdoor"

  name_prefix         = local.name_prefix
  resource_group_name = azurerm_resource_group.global.name
  sku_name            = local.frontdoor_sku
  routing_mode        = var.routing_mode

  # Origins (App Service default hostnames)
  origin_a_host_name = module.app_region_a.default_hostname
  origin_b_host_name = module.app_region_b.default_hostname

  # Weighted routing settings
  origin_a_weight = var.weighted_region_a_weight
  origin_b_weight = var.weighted_region_b_weight

  # Priority routing settings (Region A preferred by default)
  origin_a_priority = var.routing_mode == "priority" ? 1 : 1
  origin_b_priority = var.routing_mode == "priority" ? 2 : 1

  # Health probes
  health_probe_path             = var.health_probe_path
  health_probe_interval_seconds = var.health_probe_interval_seconds

  # Custom domain
  custom_domain_name = var.custom_domain_name

  # Optional API backend (AKS ingress)
  enable_api_origin      = var.enable_aks
  api_origin_host_name   = var.enable_aks ? module.aks_region_a[0].ingress_fqdn : ""
  api_origin_b_host_name = (var.enable_aks && var.enable_aks_dr) ? module.aks_region_b[0].ingress_fqdn : ""
  api_failover_mode      = var.api_failover_mode
  api_route_patterns     = var.api_route_patterns

  # WAF
  enable_waf    = var.enable_waf
  waf_policy_id = var.enable_waf ? module.waf[0].waf_policy_id : ""

  tags = local.common_tags
}

###############################################################################
# Diagnostics (Front Door + WAF -> Log Analytics)
###############################################################################

module "diagnostics" {
  source = "../../modules/diagnostics"

  name_prefix                = local.name_prefix
  frontdoor_profile_id       = module.frontdoor.profile_id
  log_analytics_workspace_id = local.law_id
}

###############################################################################
# Monitoring Alerts (Front Door basic health + WAF)
###############################################################################

module "monitoring" {
  source = "../../modules/monitoring_alerts"

  name_prefix                = local.name_prefix
  resource_group_name        = azurerm_resource_group.global.name
  frontdoor_profile_id       = module.frontdoor.profile_id
  log_analytics_workspace_id = local.law_id
  action_group_id            = azurerm_monitor_action_group.alerts.id
  tags                       = local.common_tags
}
