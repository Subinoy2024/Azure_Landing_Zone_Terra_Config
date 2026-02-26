variable "name_prefix" {
  description = "Naming prefix for monitoring resources."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for monitoring resources."
  type        = string
}

variable "frontdoor_profile_id" {
  description = "Resource ID of the Front Door profile."
  type        = string
}

variable "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics workspace for alert queries."
  type        = string
}

variable "action_group_id" {
  description = "Resource ID of the action group for alert notifications."
  type        = string
}

variable "tags" {
  description = "Tags to apply to all resources."
  type        = map(string)
  default     = {}
}
