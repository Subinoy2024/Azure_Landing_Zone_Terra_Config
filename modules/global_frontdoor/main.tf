###############################################################################
# Azure Front Door Profile (Standard or Premium)
###############################################################################

resource "azurerm_cdn_frontdoor_profile" "this" {
  name                = "${var.name_prefix}-afd"
  resource_group_name = var.resource_group_name
  sku_name            = var.sku_name
  tags                = var.tags
}

###############################################################################
# Front Door Endpoint
###############################################################################

resource "azurerm_cdn_frontdoor_endpoint" "this" {
  name                     = "${var.name_prefix}-ep"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id
  tags                     = var.tags
}

###############################################################################
# Origin Group (Active-Active with configurable load balancing)
###############################################################################

resource "azurerm_cdn_frontdoor_origin_group" "this" {
  name                     = "${var.name_prefix}-og"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id

  # Session affinity disabled for active-active distribution
  session_affinity_enabled = false

  load_balancing {
    # For latency routing: sample_size and successful_samples_required control
    # how Front Door evaluates origin latency.
    # For weighted routing: the weight on each origin controls distribution.
    # For priority routing: priority on each origin controls failover order.
    sample_size                        = 4
    successful_samples_required        = 2
    additional_latency_in_milliseconds = var.routing_mode == "latency" ? 0 : 50
  }

  health_probe {
    path                = var.health_probe_path
    protocol            = "Https"
    interval_in_seconds = var.health_probe_interval_seconds
    request_type        = "GET"
  }
}

###############################################################################
# Origin A (Region A)
###############################################################################

resource "azurerm_cdn_frontdoor_origin" "region_a" {
  name                          = "${var.name_prefix}-origin-a"
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.this.id

  enabled                        = true
  host_name                      = var.origin_a_host_name
  origin_host_header             = var.origin_a_host_name
  http_port                      = 80
  https_port                     = 443
  certificate_name_check_enabled = true

  # Weight: used for weighted routing. For latency/priority routing, weight
  # is still present but routing decision is driven by latency or priority.
  weight   = var.routing_mode == "weighted" ? var.origin_a_weight : 50
  priority = var.routing_mode == "priority" ? var.origin_a_priority : 1

  # Private Link (Premium SKU only)
  dynamic "private_link" {
    for_each = var.enable_private_link_origin_a && var.sku_name == "Premium_AzureFrontDoor" ? [1] : []
    content {
      location               = "global"
      private_link_target_id = var.private_link_target_id_a
      request_message        = "Front Door Private Link request for Region A origin"
    }
  }
}

###############################################################################
# Origin B (Region B)
###############################################################################

resource "azurerm_cdn_frontdoor_origin" "region_b" {
  name                          = "${var.name_prefix}-origin-b"
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.this.id

  enabled                        = true
  host_name                      = var.origin_b_host_name
  origin_host_header             = var.origin_b_host_name
  http_port                      = 80
  https_port                     = 443
  certificate_name_check_enabled = true

  weight   = var.routing_mode == "weighted" ? var.origin_b_weight : 50
  priority = var.routing_mode == "priority" ? var.origin_b_priority : 1

  dynamic "private_link" {
    for_each = var.enable_private_link_origin_b && var.sku_name == "Premium_AzureFrontDoor" ? [1] : []
    content {
      location               = "global"
      private_link_target_id = var.private_link_target_id_b
      request_message        = "Front Door Private Link request for Region B origin"
    }
  }
}

###############################################################################
# Route (Routing Rule)
###############################################################################

###############################################################################
# Optional API Origin Group (single origin, e.g., AKS ingress)
###############################################################################

resource "azurerm_cdn_frontdoor_origin_group" "api" {
  count                    = var.enable_api_origin ? 1 : 0
  name                     = "${var.name_prefix}-og-api"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id

  session_affinity_enabled = false

  load_balancing {
    sample_size                        = 4
    successful_samples_required        = 2
    additional_latency_in_milliseconds = 0
  }

  health_probe {
    path                = var.api_health_probe_path
    protocol            = "Https"
    interval_in_seconds = var.health_probe_interval_seconds
    request_type        = "GET"
  }
}


resource "azurerm_cdn_frontdoor_origin" "api_a" {
  count                         = var.enable_api_origin ? 1 : 0
  name                          = "${var.name_prefix}-origin-api-a"
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.api[0].id

  enabled                        = true
  host_name                      = var.api_origin_host_name
  origin_host_header             = var.api_origin_host_name
  http_port                      = 80
  https_port                     = 443
  certificate_name_check_enabled = true

  weight   = var.api_failover_mode == "weighted" ? 50 : 50
  priority = var.api_failover_mode == "priority" ? 1 : 1
}

resource "azurerm_cdn_frontdoor_origin" "api_b" {
  count                         = (var.enable_api_origin && var.api_origin_b_host_name != "") ? 1 : 0
  name                          = "${var.name_prefix}-origin-api-b"
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.api[0].id

  enabled                        = true
  host_name                      = var.api_origin_b_host_name
  origin_host_header             = var.api_origin_b_host_name
  http_port                      = 80
  https_port                     = 443
  certificate_name_check_enabled = true

  weight   = var.api_failover_mode == "weighted" ? 50 : 50
  priority = var.api_failover_mode == "priority" ? 2 : 1
}

resource "azurerm_cdn_frontdoor_route" "api" {
  count = var.enable_api_origin ? 1 : 0

  name                          = "${var.name_prefix}-route-api"
  cdn_frontdoor_endpoint_id     = azurerm_cdn_frontdoor_endpoint.this.id
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.api[0].id

  supported_protocols    = ["Http", "Https"]
  patterns_to_match      = var.api_route_patterns
  forwarding_protocol    = "HttpsOnly"
  https_redirect_enabled = true
  link_to_default_domain = true

  cdn_frontdoor_origin_ids = compact([
    try(azurerm_cdn_frontdoor_origin.api_a[0].id, null),
    try(azurerm_cdn_frontdoor_origin.api_b[0].id, null)
  ])
}
  
resource "azurerm_cdn_frontdoor_route" "default" {
  name                          = "${var.name_prefix}-route"
  cdn_frontdoor_endpoint_id     = azurerm_cdn_frontdoor_endpoint.this.id
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.this.id

  supported_protocols    = ["Http", "Https"]
  patterns_to_match      = ["/*"]
  forwarding_protocol    = "HttpsOnly"
  https_redirect_enabled = true
  link_to_default_domain = true

  cdn_frontdoor_origin_ids = [
    azurerm_cdn_frontdoor_origin.region_a.id,
    azurerm_cdn_frontdoor_origin.region_b.id
  ]
}

###############################################################################
# Custom Domain (optional)
###############################################################################

resource "azurerm_cdn_frontdoor_custom_domain" "this" {
  name                     = "${var.name_prefix}-custom-domain"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id
  host_name                = var.custom_domain_name

  tls {
    certificate_type = "ManagedCertificate"
  }
}

# Associate custom domain with the route
resource "azurerm_cdn_frontdoor_custom_domain_association" "this" {
  count = var.custom_domain_name != "" ? 1 : 0

 cdn_frontdoor_custom_domain_id = azurerm_cdn_frontdoor_custom_domain.this.id
  cdn_frontdoor_route_ids = compact([
    azurerm_cdn_frontdoor_route.default.id,
    var.enable_api_origin ? azurerm_cdn_frontdoor_route.api[0].id : null
  ])
}

###############################################################################
# WAF Security Policy Association
###############################################################################

resource "azurerm_cdn_frontdoor_security_policy" "this" {
  count = var.enable_waf ? 1 : 0

  name                     = "${var.name_prefix}-secpol"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id

  security_policies {
    firewall {
      cdn_frontdoor_firewall_policy_id = var.waf_policy_id

      association {
        patterns_to_match = ["/*"]

        domain {
          cdn_frontdoor_domain_id = azurerm_cdn_frontdoor_endpoint.this.id
        }

        dynamic "domain" {
          for_each = var.custom_domain_name != "" ? [1] : []
          content {
            cdn_frontdoor_domain_id = azurerm_cdn_frontdoor_custom_domain.this[0].id
          }
        }
      }
    }
  }
}
