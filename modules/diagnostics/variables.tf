variable "name_prefix" {
  description = "Naming prefix for diagnostic resources."
  type        = string
}

variable "frontdoor_profile_id" {
  description = "Resource ID of the Front Door profile."
  type        = string
}

variable "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics workspace."
  type        = string
}

variable "log_retention_days" {
  description = "Number of days to retain logs (0 = workspace default)."
  type        = number
  default     = 0
}
