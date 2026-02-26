variable "name_prefix" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }

variable "dns_prefix" {
  type        = string
  description = "AKS DNS prefix."
}

variable "kubernetes_version" {
  type        = string
  description = "AKS version. Leave empty to use default."
  default     = ""
}

variable "node_vm_size" {
  type        = string
  default     = "Standard_DS2_v2"
}

variable "node_count" {
  type        = number
  default     = 1
}

variable "vnet_subnet_id" {
  type        = string
  description = "Subnet id for AKS nodes (Azure CNI)."
}

variable "enable_ingress_nginx" {
  type        = bool
  default     = true
}

variable "ingress_public_ip_dns_label" {
  type        = string
  description = "DNS label for the ingress public IP (must be globally unique within Azure region)."
}

variable "tags" {
  type    = map(string)
  default = {}
}


variable "node_resource_group_name" {
  type        = string
  description = "Name for AKS node resource group (so we can place the ingress public IP there)."
}
