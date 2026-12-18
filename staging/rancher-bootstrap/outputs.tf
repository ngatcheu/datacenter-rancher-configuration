output "rancher_token_id" {
  description = "Rancher API token ID (access_key)"
  value       = rancher2_bootstrap.admin.token_id
  sensitive   = true
}

output "rancher_token" {
  description = "Rancher API token full (token_id:secret)"
  value       = rancher2_bootstrap.admin.token
  sensitive   = true
}

output "rancher_token_secret" {
  description = "Rancher API token secret key only"
  value       = split(":", rancher2_bootstrap.admin.token)[1]
  sensitive   = true
}

output "rancher_url" {
  description = "Rancher URL"
  value       = rancher2_bootstrap.admin.url
}
