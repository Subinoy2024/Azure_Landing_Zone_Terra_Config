variable "name_prefix" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "sku_name" { type = string }
variable "container_image" {
  type        = string
  description = "Container image to run in App Service (must respond on /healthz)."
}
variable "tags" {
  type    = map(string)
  default = {}
}
