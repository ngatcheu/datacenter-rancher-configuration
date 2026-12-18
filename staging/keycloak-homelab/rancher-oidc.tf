# Client OIDC de Rancher. Le secret est lu par le workspace rancher-configuration
# via terraform_remote_state (output rancher_client_secret).

resource "random_password" "rancher_client_secret" {
  length  = 40
  special = false
}

resource "keycloak_openid_client" "rancher" {
  realm_id              = keycloak_realm.homelab.id
  client_id             = "rancher"
  name                  = "Rancher"
  enabled               = true
  access_type           = "CONFIDENTIAL"
  client_secret         = random_password.rancher_client_secret.result
  standard_flow_enabled = true
  root_url              = "https://rancher.homelab.local"
  valid_redirect_uris   = ["https://rancher.homelab.local/verify-auth"]
  web_origins           = ["https://rancher.homelab.local"]
}

resource "keycloak_openid_group_membership_protocol_mapper" "rancher_groups" {
  realm_id            = keycloak_realm.homelab.id
  client_id           = keycloak_openid_client.rancher.id
  name                = "groups"
  claim_name          = "groups"
  full_path           = false
  add_to_id_token     = true
  add_to_access_token = true
  add_to_userinfo     = true
}

output "rancher_client_secret" {
  description = "Secret du client OIDC rancher (lu par staging/rancher-configuration)."
  value       = keycloak_openid_client.rancher.client_secret
  sensitive   = true
}
