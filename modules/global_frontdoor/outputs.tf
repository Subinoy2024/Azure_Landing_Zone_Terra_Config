output "profile_id" {
  description = "Resource ID of the Front Door profile."
  value       = azurerm_cdn_frontdoor_profile.this.id
}

output "profile_name" {
  description = "Name of the Front Door profile."
  value       = azurerm_cdn_frontdoor_profile.this.name
}

output "endpoint_id" {
  description = "Resource ID of the Front Door endpoint."
  value       = azurerm_cdn_frontdoor_endpoint.this.id
}

output "endpoint_host_name" {
  description = "Default hostname of the Front Door endpoint."
  value       = azurerm_cdn_frontdoor_endpoint.this.host_name
}

output "endpoint_url" {
  description = "Full HTTPS URL of the Front Door endpoint."
  value       = "https://${azurerm_cdn_frontdoor_endpoint.this.host_name}"
}

output "origin_group_id" {
  description = "Resource ID of the origin group."
  value       = azurerm_cdn_frontdoor_origin_group.this.id
}

output "origin_a_id" {
  description = "Resource ID of the Region A origin."
  value       = azurerm_cdn_frontdoor_origin.region_a.id
}

output "origin_b_id" {
  description = "Resource ID of the Region B origin."
  value       = azurerm_cdn_frontdoor_origin.region_b.id
}

output "custom_domain_validation_token" {
  description = "DNS TXT validation token for the custom domain (if configured)."
value = var.custom_domain_name != "" ? azurerm_cdn_frontdoor_custom_domain.this.validation_token : ""
}

output "custom_domain_dns_cname_target" {
  description = "CNAME target for custom domain DNS record."
  value       = var.custom_domain_name != "" ? azurerm_cdn_frontdoor_endpoint.this.host_name : ""
}
