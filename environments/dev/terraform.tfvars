###############################################################################
# Personal Azure Landing Zone Demo - Example tfvars
###############################################################################

# Project
project_name = "myapp"
environment  = "dev"

# Regions (edit)
primary_region   = "centralindia"
secondary_region = "southindia"

# Networking (edit if you already use these ranges)
hub_vnet_address_space_region_a   = ["10.0.0.0/16"]
hub_vnet_address_space_region_b   = ["10.1.0.0/16"]
spoke_vnet_address_space_region_a = ["10.10.0.0/16"]
spoke_vnet_address_space_region_b = ["10.11.0.0/16"]

spoke_app_subnet_prefix_region_a               = "10.10.1.0/24"
spoke_app_subnet_prefix_region_b               = "10.11.1.0/24"
spoke_private_endpoints_subnet_prefix_region_a = "10.10.2.0/24"
spoke_private_endpoints_subnet_prefix_region_b = "10.11.2.0/24"

# Azure Firewall (costly; set false for low-cost demo)
enable_firewall   = false
firewall_sku_tier = "Premium"

# App Service origins (container-based demo app; responds on /healthz)
app_service_sku_name = "P1v3"
app_container_image  = "traefik/whoami"

# Front Door
enable_frontdoor_premium = false
routing_mode             = "latency" # latency | weighted | priority

# Weighted routing (only used when routing_mode = "weighted")
weighted_region_a_weight = 50
weighted_region_b_weight = 50

# Custom domain (leave empty to skip)
custom_domain_name = ""

# Health probes
health_probe_path             = "/healthz"
health_probe_interval_seconds = 30

# WAF
enable_waf           = false
waf_mode             = "Prevention"
allowed_ip_ranges    = []
geo_block_countries  = []
rate_limit_threshold = 0

# Monitoring
log_analytics_workspace_id = "" # leave empty to create new
log_retention_days         = 365
alert_action_group_email   = "" # optional

# Tags
tags = {
  owner       = "subinoy-demo"
  cost_center = "personal"
}


# AKS (optional microservices backend behind /api/*)
# NOTE: AKS is not free. Use small node size and 1 node for demo.
enable_aks = true

# Must be UNIQUE in your region (e.g., myapp-api-12345)
aks_ingress_public_ip_dns_label = "bharat-dccloud-in-net"

aks_node_vm_size = "Standard_DS2_v2"
aks_node_count   = 1

# Route patterns that should go to AKS (API)
api_route_patterns = ["/api/*"]


# DR (optional): create AKS in secondary region for /api/* failover (costly)
enable_aks_dr = false
# When enable_aks_dr=true: priority (active-passive) or weighted (active-active)
api_failover_mode = "priority"
