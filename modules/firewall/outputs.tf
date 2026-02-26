output "firewall_id" { value = azurerm_firewall.this.id }
output "firewall_public_ip" { value = azurerm_public_ip.this.ip_address }
output "firewall_policy_id" { value = azurerm_firewall_policy.this.id }
