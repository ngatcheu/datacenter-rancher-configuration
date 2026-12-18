output "vault_secret_operator_policy_name" {
  description = "The name of the Vault policy for the Vault Secrets Operator client cache."
  value       = vault_policy.vso_client_cache.name
}