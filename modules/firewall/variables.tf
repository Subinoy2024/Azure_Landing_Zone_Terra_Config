variable "name_prefix" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "sku_tier" {
  type        = string
  description = "Standard or Premium."
}
variable "hub_vnet_id" {
  type        = string
  description = "Hub VNet ID (used for reference only)."
}
variable "firewall_subnet_id" {
  type        = string
  description = "AzureFirewallSubnet subnet ID."
}
variable "tags" {
  type    = map(string)
  default = {}
}
