output "cluster_admin_token" {
  description = "cluster admin token"
  value       = hcp_vault_cluster_admin_token.admin_token.token
  sensitive   = true
}

