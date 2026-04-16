output "resource_group_name" {
  value = azurerm_resource_group.aks.name
}

output "cluster_name" {
  value = azurerm_kubernetes_cluster.aks.name
}

output "cluster_private_fqdn" {
  value       = azurerm_kubernetes_cluster.aks.private_fqdn
  description = "Private FQDN of the AKS API server (resolves only within VNet via Private DNS Zone)"
}

output "kube_config_raw" {
  value     = azurerm_kubernetes_cluster.aks.kube_config_raw
  sensitive = true
}

output "host" {
  value     = azurerm_kubernetes_cluster.aks.kube_config[0].host
  sensitive = true
}

output "client_certificate" {
  value     = azurerm_kubernetes_cluster.aks.kube_config[0].client_certificate
  sensitive = true
}

# Network outputs
output "vnet_id" {
  value = azurerm_virtual_network.aks.id
}

output "aks_subnet_id" {
  value = azurerm_subnet.aks.id
}

output "firewall_private_ip" {
  value       = azurerm_firewall.aks.ip_configuration[0].private_ip_address
  description = "Private IP of the Azure Firewall — all AKS egress routes through this"
}

output "firewall_public_ip" {
  value       = azurerm_public_ip.firewall.ip_address
  description = "Public IP of the Azure Firewall — the outbound IP seen by external services"
}
