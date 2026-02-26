output "hub_vnet_id" {
  value = azurerm_virtual_network.hub.id
}

output "hub_firewall_subnet_id" {
  value = azurerm_subnet.hub_firewall.id
}

output "spoke_vnet_id" {
  value = azurerm_virtual_network.spoke.id
}

output "spoke_app_subnet_id" {
  value = azurerm_subnet.spoke_app.id
}

output "spoke_private_endpoints_subnet_id" {
  value = azurerm_subnet.spoke_private_endpoints.id
}

output "spoke_aks_subnet_id" {
  value       = try(azurerm_subnet.spoke_aks[0].id, null)
  description = "Optional AKS subnet id (null if not created)."
}
