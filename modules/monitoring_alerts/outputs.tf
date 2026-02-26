output "origin_health_alert_id" {
  description = "Resource ID of the origin health alert."
  value       = azurerm_monitor_metric_alert.origin_health.id
}

output "waf_blocked_alert_id" {
  description = "Resource ID of the WAF blocked requests alert."
  value       = azurerm_monitor_metric_alert.waf_blocked.id
}

output "error_rate_5xx_alert_id" {
  description = "Resource ID of the 5xx error rate alert."
  value       = azurerm_monitor_metric_alert.error_rate_5xx.id
}

output "region_down_alert_id" {
  description = "Resource ID of the region-down detection alert."
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.region_down.id
}
