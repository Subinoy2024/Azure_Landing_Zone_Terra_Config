output "id" { value = azurerm_kubernetes_cluster.this.id }

output "kube_host" {
  value       = azurerm_kubernetes_cluster.this.kube_admin_config[0].host
  sensitive   = true
}

output "kube_client_certificate" {
  value     = base64decode(azurerm_kubernetes_cluster.this.kube_admin_config[0].client_certificate)
  sensitive = true
}

output "kube_client_key" {
  value     = base64decode(azurerm_kubernetes_cluster.this.kube_admin_config[0].client_key)
  sensitive = true
}

output "kube_cluster_ca_certificate" {
  value     = base64decode(azurerm_kubernetes_cluster.this.kube_admin_config[0].cluster_ca_certificate)
  sensitive = true
}

output "ingress_public_ip" {
  value = azurerm_public_ip.ingress.ip_address
}

output "ingress_fqdn" {
  value       = azurerm_public_ip.ingress.fqdn
  description = "Ingress public FQDN (used as Front Door API origin host name)."
}
