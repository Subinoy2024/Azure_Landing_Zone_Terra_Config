output "diagnostic_setting_id" {
  description = "Resource ID of the Front Door diagnostic setting."
  value       = azurerm_monitor_diagnostic_setting.frontdoor.id
}
