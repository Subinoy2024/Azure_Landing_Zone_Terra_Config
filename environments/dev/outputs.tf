###############################################################################
# Root Module Outputs
###############################################################################

# Front Door
output "frontdoor_endpoint_url" {
  description = "HTTPS URL of the Azure Front Door endpoint."
  value       = module.frontdoor.endpoint_url
}

output "frontdoor_endpoint_host_name" {
  description = "Default hostname of the Front Door endpoint."
  value       = module.frontdoor.endpoint_host_name
}

output "frontdoor_profile_id" {
  description = "Resource ID of the Front Door profile."
  value       = module.frontdoor.profile_id
}

# Custom Domain Validation (if custom_domain_name is set)
output "custom_domain_validation_token" {
  description = "DNS TXT record value for custom domain validation."
  value       = module.frontdoor.custom_domain_validation_token
}

output "custom_domain_cname_target" {
  description = "CNAME target for custom domain DNS record."
  value       = module.frontdoor.custom_domain_dns_cname_target
}

# App Service origins
output "origin_region_a_default_hostname" {
  description = "Default hostname of Region A App Service origin."
  value       = module.app_region_a.default_hostname
}

output "origin_region_b_default_hostname" {
  description = "Default hostname of Region B App Service origin."
  value       = module.app_region_b.default_hostname
}

# Optional firewall public IPs
output "firewall_region_a_public_ip" {
  description = "Firewall public IP in Region A (empty if enable_firewall=false)."
  value       = var.enable_firewall ? module.firewall_region_a[0].firewall_public_ip : ""
}

output "firewall_region_b_public_ip" {
  description = "Firewall public IP in Region B (empty if enable_firewall=false)."
  value       = var.enable_firewall ? module.firewall_region_b[0].firewall_public_ip : ""
}

# WAF
output "waf_policy_id" {
  description = "Resource ID of the WAF policy (if enabled)."
  value       = var.enable_waf ? module.waf[0].waf_policy_id : ""
}

# Monitoring
output "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics workspace used for monitoring."
  value       = local.law_id
}

# Networking
output "network_region_a_hub_vnet_id" {
  description = "Hub VNet ID in Region A."
  value       = module.network_region_a.hub_vnet_id
}

output "network_region_b_hub_vnet_id" {
  description = "Hub VNet ID in Region B."
  value       = module.network_region_b.hub_vnet_id
}

output "network_region_a_spoke_vnet_id" {
  description = "Spoke VNet ID in Region A."
  value       = module.network_region_a.spoke_vnet_id
}

output "network_region_b_spoke_vnet_id" {
  description = "Spoke VNet ID in Region B."
  value       = module.network_region_b.spoke_vnet_id
}


# AKS (optional)
output "aks_cluster_id" {
  description = "AKS cluster resource ID (empty if enable_aks=false)."
  value       = var.enable_aks ? module.aks_region_a[0].id : ""
}

output "aks_ingress_public_ip" {
  description = "Static Public IP reserved for ingress (you will attach it when installing ingress-nginx)."
  value       = var.enable_aks ? module.aks_region_a[0].ingress_public_ip : ""
}

output "aks_ingress_fqdn" {
  description = "Ingress FQDN (Front Door API origin). Will become live after you install ingress-nginx."
  value       = var.enable_aks ? module.aks_region_a[0].ingress_fqdn : ""
}


output "aks_region_b_cluster_id" {
  description = "AKS cluster resource ID in Region B (only when enable_aks_dr=true)."
  value       = try(module.aks_region_b[0].cluster_id, null)
}

output "aks_region_b_ingress_fqdn" {
  description = "Ingress FQDN in Region B (only when enable_aks_dr=true and enable_ingress_nginx=true)."
  value       = try(module.aks_region_b[0].ingress_fqdn, null)
}
