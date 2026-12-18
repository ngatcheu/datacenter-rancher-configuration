output "homelab_issuer_url" {
  description = "Émetteur OIDC du realm homelab, à donner aux applis (Grafana, Rancher, Vault…)."
  value       = "${var.keycloak_url}/realms/${keycloak_realm.homelab.realm}"
}

output "terraform_client_secret" {
  description = "Secret du client de service terraform, à mettre dans .env (keycloak_terraform_client_secret)."
  value       = keycloak_openid_client.terraform.client_secret
  sensitive   = true
}
