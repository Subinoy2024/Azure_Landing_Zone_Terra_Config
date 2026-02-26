###############################################################################
# AKS (Single Region) for API / Microservices (Portfolio Demo)
# - Azure CNI (vnet_subnet_id required)
# - Optional ingress-nginx via Helm
# - Creates a static Public IP with DNS label for ingress
###############################################################################

resource "azurerm_kubernetes_cluster" "this" {
  name                = "${var.name_prefix}-aks"
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix          = var.dns_prefix
  node_resource_group = var.node_resource_group_name

  kubernetes_version = var.kubernetes_version != "" ? var.kubernetes_version : null

  identity {
    type = "SystemAssigned"
  }

  default_node_pool {
    name                = "system"
    node_count          = var.node_count
    vm_size             = var.node_vm_size
    type                = "VirtualMachineScaleSets"
    vnet_subnet_id      = var.vnet_subnet_id
    orchestrator_version = var.kubernetes_version != "" ? var.kubernetes_version : null
  }

  network_profile {
    network_plugin = "azure"
    network_policy = "azure"
    outbound_type  = "loadBalancer"
  }

  role_based_access_control_enabled = true

  tags = var.tags
}

###############################################################################
# Static Public IP for ingress (gives us a stable FQDN for Front Door origin)
###############################################################################

resource "azurerm_public_ip" "ingress" {
  name                = "${var.name_prefix}-ingress-pip"
  location            = var.location
  resource_group_name = var.node_resource_group_name

  allocation_method = "Static"
  sku               = "Standard"
  domain_name_label = var.ingress_public_ip_dns_label

  tags = var.tags
}
