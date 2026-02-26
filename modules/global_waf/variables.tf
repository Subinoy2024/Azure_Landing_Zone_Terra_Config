variable "name_prefix" {
  description = "Naming prefix for WAF resources."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for the WAF policy."
  type        = string
}

variable "sku_name" {
  description = "Front Door SKU the WAF is associated with."
  type        = string
  default     = "Premium_AzureFrontDoor"
  validation {
    condition     = contains(["Standard_AzureFrontDoor", "Premium_AzureFrontDoor"], var.sku_name)
    error_message = "sku_name must be Standard_AzureFrontDoor or Premium_AzureFrontDoor."
  }
}

variable "waf_mode" {
  description = "WAF mode: Detection or Prevention."
  type        = string
  default     = "Prevention"
  validation {
    condition     = contains(["Detection", "Prevention"], var.waf_mode)
    error_message = "waf_mode must be Detection or Prevention."
  }
}

variable "allowed_ip_ranges" {
  description = "List of CIDR ranges to allow. Empty = no IP restriction rule."
  type        = list(string)
  default     = []
}

variable "geo_block_countries" {
  description = "List of ISO 3166-1 alpha-2 country codes to block."
  type        = list(string)
  default     = []
}

variable "rate_limit_threshold" {
  description = "Rate limit threshold (requests per minute per IP). 0 = disabled."
  type        = number
  default     = 0
}

variable "tags" {
  description = "Tags to apply to all resources."
  type        = map(string)
  default     = {}
}
