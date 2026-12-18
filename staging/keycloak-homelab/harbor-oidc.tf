# Harbor en mode OIDC (Keycloak). Le compte local admin reste utilisable
# (« LOGIN VIA LOCAL DB ») ; les utilisateurs sont créés à leur première connexion.
# Groupe LDAP devops -> administrateur Harbor.
#
# Prérequis : la machine qui lance Terraform fait confiance à la CA du homelab
# (le provider harbor n'a pas d'option de CA), voir README.md.

resource "random_password" "harbor_client_secret" {
  length  = 40
  special = false
}

resource "keycloak_openid_client" "harbor" {
  realm_id              = keycloak_realm.homelab.id
  client_id             = "harbor"
  name                  = "Harbor"
  enabled               = true
  access_type           = "CONFIDENTIAL"
  client_secret         = random_password.harbor_client_secret.result
  standard_flow_enabled = true
  root_url              = "https://harbor.homelab.local"
  valid_redirect_uris   = ["https://harbor.homelab.local/c/oidc/callback"]
  web_origins           = ["https://harbor.homelab.local"]
}

resource "keycloak_openid_group_membership_protocol_mapper" "harbor_groups" {
  realm_id            = keycloak_realm.homelab.id
  client_id           = keycloak_openid_client.harbor.id
  name                = "groups"
  claim_name          = "groups"
  full_path           = false
  add_to_id_token     = true
  add_to_access_token = true
  add_to_userinfo     = true
}

# Mot de passe admin de Harbor, déjà rangé dans Vault par vault-homelab.
data "vault_kv_secret_v2" "harbor" {
  mount = "kv"
  name  = "middleware/staging/clusterpayload/harbor/harbor-secret"
}

provider "harbor" {
  url      = "https://harbor.homelab.local"
  username = "admin"
  password = data.vault_kv_secret_v2.harbor.data["harborAdminPassword"]
}

resource "harbor_config_auth" "oidc" {
  auth_mode          = "oidc_auth"
  oidc_name          = "Keycloak"
  oidc_endpoint      = "https://keycloak.homelab.local/realms/homelab"
  oidc_client_id     = keycloak_openid_client.harbor.client_id
  oidc_client_secret = random_password.harbor_client_secret.result
  oidc_scope         = "openid,profile,email,offline_access"
  oidc_groups_claim  = "groups"
  oidc_admin_group   = "devops"
  oidc_user_claim    = "preferred_username"
  oidc_verify_cert   = true
  oidc_auto_onboard  = true
}
