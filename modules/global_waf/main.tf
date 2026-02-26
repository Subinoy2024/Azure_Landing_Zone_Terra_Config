###############################################################################
# Azure Front Door WAF Policy
###############################################################################

resource "azurerm_cdn_frontdoor_firewall_policy" "this" {
  name                = replace("${var.name_prefix}-waf", "-", "")
  resource_group_name = var.resource_group_name
  sku_name            = var.sku_name
  mode                = var.waf_mode
  enabled             = true

  tags = var.tags

  #############################################################################
  # Managed Rule Sets
  #############################################################################

  # Microsoft Default Rule Set (DRS) - OWASP-based protections
  managed_rule {
    type    = "Microsoft_DefaultRuleSet"
    version = "2.1"
    action  = "Block"
  }

  # Microsoft Bot Manager Rule Set
  managed_rule {
    type    = "Microsoft_BotManagerRuleSet"
    version = "1.0"
    action  = "Block"
  }

  #############################################################################
  # Custom Rule: IP Allow List
  # When configured, only traffic from specified CIDRs is allowed.
  #############################################################################

  dynamic "custom_rule" {
    for_each = length(var.allowed_ip_ranges) > 0 ? [1] : []
    content {
      name     = "AllowedIPRanges"
      type     = "MatchRule"
      action   = "Block"
      priority = 100
      enabled  = true

      # Block anything NOT in the allowed ranges
      match_condition {
        match_variable     = "RemoteAddr"
        operator           = "IPMatch"
        negation_condition = true
        match_values       = var.allowed_ip_ranges
      }
    }
  }

  #############################################################################
  # Custom Rule: Geo-Blocking
  #############################################################################

  dynamic "custom_rule" {
    for_each = length(var.geo_block_countries) > 0 ? [1] : []
    content {
      name     = "GeoBlock"
      type     = "MatchRule"
      action   = "Block"
      priority = 200
      enabled  = true

      match_condition {
        match_variable     = "RemoteAddr"
        operator           = "GeoMatch"
        negation_condition = false
        match_values       = var.geo_block_countries
      }
    }
  }

  #############################################################################
  # Custom Rule: Rate Limiting
  #############################################################################

  dynamic "custom_rule" {
    for_each = var.rate_limit_threshold > 0 ? [1] : []
    content {
      name                           = "RateLimitPerIP"
      type                           = "RateLimitRule"
      action                         = "Block"
      priority                       = 300
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = var.rate_limit_threshold

      match_condition {
        match_variable     = "RemoteAddr"
        operator           = "IPMatch"
        negation_condition = true
        match_values       = ["0.0.0.0/32"] # Match all IPs (negate impossible match)
      }
    }
  }
}
