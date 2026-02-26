###############################################################################
# Alert Rule: Origin Health Probe Failures
# Fires when the average origin health percentage drops below 90%.
###############################################################################

resource "azurerm_monitor_metric_alert" "origin_health" {
  name                = "${var.name_prefix}-alert-origin-health"
  resource_group_name = var.resource_group_name
  scopes              = [var.frontdoor_profile_id]
  description         = "Alert when Front Door origin health drops below 90%."
  severity            = 1
  frequency           = "PT1M"
  window_size         = "PT5M"
  enabled             = true
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.Cdn/profiles"
    metric_name      = "OriginHealthPercentage"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 90
  }

  action {
    action_group_id = var.action_group_id
  }
}

###############################################################################
# Alert Rule: WAF Blocked Requests Spike
# Fires when blocked request count exceeds threshold in 5 minutes.
###############################################################################

resource "azurerm_monitor_metric_alert" "waf_blocked" {
  name                = "${var.name_prefix}-alert-waf-blocked"
  resource_group_name = var.resource_group_name
  scopes              = [var.frontdoor_profile_id]
  description         = "Alert when WAF blocked requests exceed threshold."
  severity            = 2
  frequency           = "PT1M"
  window_size         = "PT5M"
  enabled             = true
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.Cdn/profiles"
    metric_name      = "WebApplicationFirewallRequestCount"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = 1000

    dimension {
      name     = "PolicyName"
      operator = "Include"
      values   = ["*"]
    }

    dimension {
      name     = "Action"
      operator = "Include"
      values   = ["Block"]
    }
  }

  action {
    action_group_id = var.action_group_id
  }
}

###############################################################################
# Alert Rule: 5xx Error Rate Increase
# Fires when percentage of 5xx responses exceeds threshold.
###############################################################################

resource "azurerm_monitor_metric_alert" "error_rate_5xx" {
  name                = "${var.name_prefix}-alert-5xx-rate"
  resource_group_name = var.resource_group_name
  scopes              = [var.frontdoor_profile_id]
  description         = "Alert when 5xx error percentage exceeds 5%."
  severity            = 1
  frequency           = "PT1M"
  window_size         = "PT5M"
  enabled             = true
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.Cdn/profiles"
    metric_name      = "Percentage5XX"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 5
  }

  action {
    action_group_id = var.action_group_id
  }
}

###############################################################################
# Alert Rule: Region Down Detection
# Uses Log Analytics query to detect when a specific origin is unhealthy.
###############################################################################

resource "azurerm_monitor_scheduled_query_rules_alert_v2" "region_down" {
  name                = "${var.name_prefix}-alert-region-down"
  resource_group_name = var.resource_group_name
  location            = "global"
  description         = "Alert when an origin region is detected as unhealthy for 5+ minutes."
  severity            = 0
  enabled             = true
  tags                = var.tags

  scopes                = [var.log_analytics_workspace_id]
  evaluation_frequency  = "PT5M"
  window_duration       = "PT10M"
  target_resource_types = ["Microsoft.OperationalInsights/workspaces"]
  skip_query_validation = false

  criteria {
    query = <<-QUERY
      AzureDiagnostics
      | where ResourceProvider == "MICROSOFT.CDN"
      | where Category == "FrontDoorHealthProbeLog"
      | where healthProbeResult_s == "Unhealthy"
      | summarize UnhealthyCount = count() by originName_s, bin(TimeGenerated, 5m)
      | where UnhealthyCount > 5
    QUERY

    time_aggregation_method = "Count"
    operator                = "GreaterThan"
    threshold               = 0

    failing_periods {
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }

  action {
    action_groups = [var.action_group_id]
  }
}
