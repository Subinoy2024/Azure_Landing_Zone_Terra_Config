###############################################################################
# Diagnostic Settings for Azure Front Door + WAF
#
# Sends all Front Door and WAF logs/metrics to a central Log Analytics
# workspace. This covers:
#   - FrontDoorAccessLog        (all requests through Front Door)
#   - FrontDoorHealthProbeLog   (origin health probe results)
#   - FrontDoorWebApplicationFirewallLog (WAF decisions)
#   - AllMetrics                (performance and health metrics)
###############################################################################

resource "azurerm_monitor_diagnostic_setting" "frontdoor" {
  name                       = "${var.name_prefix}-diag-afd"
  target_resource_id         = var.frontdoor_profile_id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  # Front Door Access Log
  enabled_log {
    category = "FrontDoorAccessLog"
  }

  # Front Door Health Probe Log
  enabled_log {
    category = "FrontDoorHealthProbeLog"
  }

  # WAF Log
  enabled_log {
    category = "FrontDoorWebApplicationFirewallLog"
  }

  # All Metrics
  enabled_metric {
  category = "AllMetrics"
}
}
