variable "name_prefix" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "region_suffix" { type = string }
variable "hub_vnet_address_space" { type = list(string) }
variable "spoke_vnet_address_space" { type = list(string) }

variable "spoke_app_subnet_prefix" {
  description = "CIDR for spoke app subnet."
  type        = string
}

variable "spoke_private_endpoints_prefix" {
  description = "CIDR for spoke private endpoints subnet."
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "spoke_aks_subnet_prefix" {
  description = "CIDR for AKS subnet (optional). If empty, AKS module should use a different networking mode."
  type        = string
  default     = ""
}
