variable "name_prefix" {
  description = "Naming prefix for all Front Door resources."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for Front Door (global resource)."
  type        = string
}

variable "sku_name" {
  description = "Front Door SKU: Standard_AzureFrontDoor or Premium_AzureFrontDoor."
  type        = string
  default     = "Premium_AzureFrontDoor"
  validation {
    condition     = contains(["Standard_AzureFrontDoor", "Premium_AzureFrontDoor"], var.sku_name)
    error_message = "sku_name must be Standard_AzureFrontDoor or Premium_AzureFrontDoor."
  }
}

variable "routing_mode" {
  description = "Traffic routing mode: latency, weighted, or priority."
  type        = string
  default     = "latency"
  validation {
    condition     = contains(["latency", "weighted", "priority"], var.routing_mode)
    error_message = "routing_mode must be one of: latency, weighted, priority."
  }
}

variable "origin_a_host_name" {
  description = "FQDN or IP of Region A origin (e.g., Application Gateway public IP FQDN)."
  type        = string
}

variable "origin_b_host_name" {
  description = "FQDN or IP of Region B origin."
  type        = string
}

variable "origin_a_weight" {
  description = "Weight for Region A origin (1-1000). Used in weighted routing."
  type        = number
  default     = 50
}

variable "origin_b_weight" {
  description = "Weight for Region B origin (1-1000). Used in weighted routing."
  type        = number
  default     = 50
}

variable "origin_a_priority" {
  description = "Priority for Region A origin (1-5, lower = higher priority). Used in priority routing."
  type        = number
  default     = 1
}

variable "origin_b_priority" {
  description = "Priority for Region B origin (1-5). Used in priority routing."
  type        = number
  default     = 1
}

variable "health_probe_path" {
  description = "URL path for health probes."
  type        = string
  default     = "/healthz"
}

variable "health_probe_interval_seconds" {
  description = "Interval in seconds between health probes."
  type        = number
  default     = 30
}

variable "custom_domain_name" {
  description = "Custom domain name (e.g., app.example.com). Leave empty to skip."
  type        = string
  default     = ""
}

variable "enable_waf" {
  description = "Whether to create the WAF security policy association."
  type        = bool
  default     = false
}

variable "waf_policy_id" {
  description = "Resource ID of the WAF policy to associate. Required when enable_waf is true."
  type        = string
  default     = ""
}

variable "enable_private_link_origin_a" {
  description = "Enable Private Link to Region A origin (Premium SKU only)."
  type        = bool
  default     = false
}

variable "private_link_target_id_a" {
  description = "Resource ID of the Private Link target for Region A."
  type        = string
  default     = ""
}

variable "enable_private_link_origin_b" {
  description = "Enable Private Link to Region B origin (Premium SKU only)."
  type        = bool
  default     = false
}

variable "private_link_target_id_b" {
  description = "Resource ID of the Private Link target for Region B."
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to all resources."
  type        = map(string)
  default     = {}
}
###############################################################################
# Optional API backend (e.g., AKS ingress) routed via /api/*
###############################################################################

variable "enable_api_origin" {
  description = "Enable a separate API origin group and route (e.g., AKS ingress)."
  type        = bool
  default     = false
}

variable "api_origin_host_name" {
  description = "FQDN of API origin (AKS ingress public FQDN)."
  type        = string
  default     = ""
}


variable "api_origin_b_host_name" {
  description = "FQDN of API origin in secondary region for DR (optional). Leave empty to keep single-region API."
  type        = string
  default     = ""
}

variable "api_failover_mode" {
  description = "API routing mode when api_origin_b_host_name is set: priority (active-passive) or weighted (active-active)."
  type        = string
  default     = "priority"
  validation {
    condition     = contains(["priority", "weighted"], var.api_failover_mode)
    error_message = "api_failover_mode must be one of: priority, weighted."
  }
}

variable "api_route_patterns" {
  description = "Path patterns to route to API origin group."
  type        = list(string)
  default     = ["/api/*"]
}

variable "api_health_probe_path" {
  description = "Health probe path for API backend."
  type        = string
  default     = "/healthz"
}