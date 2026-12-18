# Client OIDC de Grafana (kube-prometheus-stack, cluster payload). Le secret est généré
# ici et rangé dans Vault ; Grafana le lit via VSO (payload-gitops-fluxcd,
# cluster-payload/infra/grafana-oidc).
resource "random_password" "grafana_client_secret" {
  length  = 40
  special = false
}

resource "keycloak_openid_client" "grafana" {
  realm_id  = keycloak_realm.homelab.id
  client_id = "grafana"
  name      = "Grafana"
  enabled   = true

  access_type                  = "CONFIDENTIAL"
  client_secret                = random_password.grafana_client_secret.result
  standard_flow_enabled        = true
  direct_access_grants_enabled = false
  service_accounts_enabled     = false
  pkce_code_challenge_method   = "S256"

  root_url                        = "https://grafana.homelab.local"
  valid_redirect_uris             = ["https://grafana.homelab.local/login/generic_oauth"]
  valid_post_logout_redirect_uris = ["https://grafana.homelab.local/login"]
  web_origins                     = ["https://grafana.homelab.local"]
}

# Claim "groups" (devops, middleware, usilo) : Grafana en déduit le rôle
# (role_attribute_path dans les values de kube-prometheus-stack).
resource "keycloak_openid_group_membership_protocol_mapper" "grafana_groups" {
  realm_id  = keycloak_realm.homelab.id
  client_id = keycloak_openid_client.grafana.id
  name      = "groups"

  claim_name          = "groups"
  full_path           = false
  add_to_id_token     = true
  add_to_access_token = true
  add_to_userinfo     = true
}

resource "vault_kv_secret_v2" "grafana_oidc" {
  mount = "kv"
  name  = "middleware/staging/clusterpayload/grafana/grafana-oidc-secret"

  data_json = jsonencode({
    client-secret = random_password.grafana_client_secret.result
  })
}
