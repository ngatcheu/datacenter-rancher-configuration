output "cluster_public_keys" {
  description = "Clés publiques SA des clusters pour authentification Vault JWT"
  value       = module.clusters_public_keys.cluster_public_keys
}

# output "vault_kubernetes_app_access" {
#   description = "Outputs from the vault_kubernetes_app_access module, containing Vault integration details for Kubernetes applications."
#   value       = module.vault_kubernetes_app_access
# }
