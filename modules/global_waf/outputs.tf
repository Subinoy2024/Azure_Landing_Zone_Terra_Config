output "waf_policy_id" {
  description = "Resource ID of the WAF policy."
  value       = azurerm_cdn_frontdoor_firewall_policy.this.id
}

output "waf_policy_name" {
  description = "Name of the WAF policy."
  value       = azurerm_cdn_frontdoor_firewall_policy.this.name
}
