###############################################################################
# Personal Portfolio Azure Landing Zone (Single Subscription) - Variables
# - No Entra groups / no Azure Policy / no Management Groups
# - Focus: Dual-region Hub-Spoke + Azure Firewall + App Service origins
#          + Azure Front Door Active-Active + WAF + Central Logging
###############################################################################

variable "project_name" {
  description = "Short project name used in resource naming (lowercase alphanumeric, max 12)."
  type        = string
  validation {
    condition     = length(var.project_name) <= 12 && can(regex("^[a-z0-9]+$", var.project_name))
    error_message = "project_name must be lowercase alphanumeric and <= 12 characters."
  }
}

variable "environment" {
  description = "Deployment environment label (dev, prod)."
  type        = string
  default     = "prod"
  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be one of: dev, prod."
  }
}

variable "primary_region" {
  description = "Primary Azure region (Region A)."
  type        = string
}

variable "secondary_region" {
  description = "Secondary Azure region (Region B)."
  type        = string
}

variable "tags" {
  description = "Additional tags to apply to all resources."
  type        = map(string)
  default     = {}
}

###############################################################################
# Monitoring (Log Analytics)
###############################################################################

variable "log_analytics_workspace_id" {
  description = "Existing Log Analytics Workspace ID. If empty, one will be created."
  type        = string
  default     = ""
}

variable "log_retention_days" {
  description = "Log Analytics retention in days."
  type        = number
  default     = 365
}

variable "alert_action_group_email" {
  description = "Optional email address for alert notifications. Leave empty to skip email receiver."
  type        = string
  default     = ""
}

###############################################################################
# Networking (Hub-Spoke per Region)
###############################################################################

variable "hub_vnet_address_space_region_a" {
  description = "Hub VNet address space for Region A."
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "hub_vnet_address_space_region_b" {
  description = "Hub VNet address space for Region B."
  type        = list(string)
  default     = ["10.1.0.0/16"]
}

variable "spoke_vnet_address_space_region_a" {
  description = "Spoke VNet address space for Region A."
  type        = list(string)
  default     = ["10.10.0.0/16"]
}

variable "spoke_vnet_address_space_region_b" {
  description = "Spoke VNet address space for Region B."
  type        = list(string)
  default     = ["10.11.0.0/16"]
}

variable "spoke_app_subnet_prefix_region_a" {
  description = "Spoke app subnet prefix (Region A)."
  type        = string
  default     = "10.10.1.0/24"
}

variable "spoke_app_subnet_prefix_region_b" {
  description = "Spoke app subnet prefix (Region B)."
  type        = string
  default     = "10.11.1.0/24"
}

variable "spoke_private_endpoints_subnet_prefix_region_a" {
  description = "Spoke private endpoints subnet prefix (Region A)."
  type        = string
  default     = "10.10.2.0/24"
}

variable "spoke_private_endpoints_subnet_prefix_region_b" {
  description = "Spoke private endpoints subnet prefix (Region B)."
  type        = string
  default     = "10.11.2.0/24"
}

variable "spoke_aks_subnet_prefix_region_a" {
  description = "Spoke AKS subnet prefix (Region A). Used when enable_aks is true."
  type        = string
  default     = "10.10.3.0/24"
}

variable "spoke_aks_subnet_prefix_region_b" {
  description = "Spoke AKS subnet prefix (Region B). Reserved for future dual-region AKS (optional)."
  type        = string
  default     = ""
}

###############################################################################
# AKS (optional) - Microservices Backend (Portfolio Demo)
###############################################################################

variable "enable_aks" {
  description = "Enable AKS in Region A for /api/* traffic behind Front Door."
  type        = bool
  default     = false
}

variable "aks_kubernetes_version" {
  description = "AKS version. Leave empty to use Azure default."
  type        = string
  default     = ""
}

variable "aks_node_vm_size" {
  description = "AKS node VM size."
  type        = string
  default     = "Standard_DS2_v2"
}

variable "aks_node_count" {
  description = "AKS system node count."
  type        = number
  default     = 1
}

variable "aks_ingress_public_ip_dns_label" {
  description = "DNS label for AKS ingress Public IP (must be unique in the region). Required when enable_aks is true."
  type        = string
  default     = ""
}

variable "enable_ingress_nginx" {
  description = "Install ingress-nginx on AKS via Helm."
  type        = bool
  default     = true
}

variable "api_route_patterns" {
  description = "Front Door path patterns to route to AKS (API backend)."
  type        = list(string)
  default     = ["/api/*"]
}


###############################################################################
# Azure Firewall (optional, enabled by default to match the demo architecture)
# Note: Azure Firewall is not free. Disable if you want a low-cost demo.
###############################################################################

variable "enable_firewall" {
  description = "Whether to deploy Azure Firewall in each regional hub."
  type        = bool
  default     = true
}

variable "firewall_sku_tier" {
  description = "Firewall SKU tier (Standard or Premium)."
  type        = string
  default     = "Premium"
  validation {
    condition     = contains(["Standard", "Premium"], var.firewall_sku_tier)
    error_message = "firewall_sku_tier must be Standard or Premium."
  }
}

###############################################################################
# App Service Origins (Region A and Region B)
###############################################################################

variable "app_service_sku_name" {
  description = "App Service plan SKU (e.g., P1v3)."
  type        = string
  default     = "P1v3"
}

variable "app_container_image" {
  description = "Docker image for the demo origin app. Must respond 200 on /healthz."
  type        = string
  default     = "traefik/whoami"
}

variable "health_probe_path" {
  description = "Health probe path used by Azure Front Door."
  type        = string
  default     = "/healthz"
}

###############################################################################
# Azure Front Door + WAF
###############################################################################

variable "enable_frontdoor_premium" {
  description = "Use Front Door Premium (needed for Private Link to origins)."
  type        = bool
  default     = false
}

variable "routing_mode" {
  description = "Front Door routing mode: latency | weighted | priority."
  type        = string
  default     = "latency"
  validation {
    condition     = contains(["latency", "weighted", "priority"], var.routing_mode)
    error_message = "routing_mode must be one of: latency, weighted, priority."
  }
}

variable "weighted_region_a_weight" {
  description = "Weight for Region A origin (used only if routing_mode=weighted)."
  type        = number
  default     = 50
}

variable "weighted_region_b_weight" {
  description = "Weight for Region B origin (used only if routing_mode=weighted)."
  type        = number
  default     = 50
}

variable "health_probe_interval_seconds" {
  description = "Front Door health probe interval in seconds."
  type        = number
  default     = 30
}

variable "custom_domain_name" {
  description = "Optional custom domain for Front Door (e.g., app.example.com). Leave empty to skip."
  type        = string
  default     = ""
}

variable "enable_waf" {
  description = "Enable WAF policy and associate with Front Door."
  type        = bool
  default     = true
}

variable "waf_mode" {
  description = "WAF mode: Prevention or Detection."
  type        = string
  default     = "Prevention"
  validation {
    condition     = contains(["Prevention", "Detection"], var.waf_mode)
    error_message = "waf_mode must be Prevention or Detection."
  }
}

variable "allowed_ip_ranges" {
  description = "Optional list of allowed source IP ranges for WAF allowlist (empty = no allowlist rule)."
  type        = list(string)
  default     = []
}

variable "geo_block_countries" {
  description = "Optional list of ISO country codes to block in WAF (e.g., ['RU', 'KP'])."
  type        = list(string)
  default     = []
}

variable "rate_limit_threshold" {
  description = "Optional simple rate limit threshold (requests per minute). 0 disables custom rate limit rule."
  type        = number
  default     = 0
}


###############################################################################
# DR Options (Personal Demo)
###############################################################################

variable "enable_aks_dr" {
  description = "Create a secondary AKS cluster in the secondary region for API DR (costly). If false, API DR is runbook-based (deploy on-demand)."
  type        = bool
  default     = false
}

variable "api_failover_mode" {
  description = "API failover mode when enable_aks_dr is true. priority = active-passive (Region A preferred), weighted = active-active split."
  type        = string
  default     = "priority"
  validation {
    condition     = contains(["priority", "weighted"], var.api_failover_mode)
    error_message = "api_failover_mode must be one of: priority, weighted."
  }
}
