# Client OIDC d'oauth2-proxy : protège les outils sans connexion intégrée
# (Prometheus, Alertmanager, Longhorn, Kafka UI, Adminer) via le forward-auth de Traefik.
# Le rappel se fait sur un domaine unique, oauth.homelab.local ; le cookie vaut pour *.homelab.local.

resource "random_password" "oauth2_proxy_client_secret" {
  length  = 40
  special = false
}

# 32 caractères = clé AES-256 attendue par oauth2-proxy pour chiffrer le cookie.
resource "random_password" "oauth2_proxy_cookie_secret" {
  length  = 32
  special = false
}

resource "keycloak_openid_client" "oauth2_proxy" {
  realm_id                   = keycloak_realm.homelab.id
  client_id                  = "oauth2-proxy"
  name                       = "oauth2-proxy (outils sans SSO)"
  enabled                    = true
  access_type                = "CONFIDENTIAL"
  client_secret              = random_password.oauth2_proxy_client_secret.result
  standard_flow_enabled      = true
  pkce_code_challenge_method = "S256"
  root_url                   = "https://oauth.homelab.local"
  valid_redirect_uris        = ["https://oauth.homelab.local/oauth2/callback"]
  web_origins                = ["https://oauth.homelab.local"]
}

resource "keycloak_openid_group_membership_protocol_mapper" "oauth2_proxy_groups" {
  realm_id            = keycloak_realm.homelab.id
  client_id           = keycloak_openid_client.oauth2_proxy.id
  name                = "groups"
  claim_name          = "groups"
  full_path           = false
  add_to_id_token     = true
  add_to_access_token = true
  add_to_userinfo     = true
}

# oauth2-proxy vérifie que le jeton d'accès lui est destiné (claim aud).
resource "keycloak_openid_audience_protocol_mapper" "oauth2_proxy_audience" {
  realm_id                 = keycloak_realm.homelab.id
  client_id                = keycloak_openid_client.oauth2_proxy.id
  name                     = "audience"
  included_client_audience = keycloak_openid_client.oauth2_proxy.client_id
  add_to_id_token          = true
  add_to_access_token      = true
}

resource "vault_kv_secret_v2" "oauth2_proxy" {
  mount = "kv"
  name  = "middleware/staging/clusterpayload/oauth2-proxy/oauth2-proxy-secret"
  data_json = jsonencode({
    client-id     = keycloak_openid_client.oauth2_proxy.client_id
    client-secret = random_password.oauth2_proxy_client_secret.result
    cookie-secret = random_password.oauth2_proxy_cookie_secret.result
  })
}
