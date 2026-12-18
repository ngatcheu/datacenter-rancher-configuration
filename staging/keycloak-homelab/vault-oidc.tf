# Connexion à Vault via Keycloak (méthode OIDC, chemin auth/oidc).
# Le token root et la méthode jwt (VSO) restent en place ; l'OIDC s'ajoute à côté.
# Droits : groupe LDAP devops -> admin ; middleware -> lecture des secrets kv/middleware ;
# les autres n'ont que la policy "default".

locals {
  vault_ui_url = "https://vault.homelab.local"
  vault_redirect_uris = [
    "${local.vault_ui_url}/ui/vault/auth/oidc/oidc/callback",
    "http://localhost:8250/oidc/callback", # vault login -method=oidc (CLI)
  ]
}

# ---------- Côté Keycloak ----------

resource "random_password" "vault_client_secret" {
  length  = 40
  special = false
}

resource "keycloak_openid_client" "vault" {
  realm_id              = keycloak_realm.homelab.id
  client_id             = "vault"
  name                  = "Vault"
  enabled               = true
  access_type           = "CONFIDENTIAL"
  client_secret         = random_password.vault_client_secret.result
  standard_flow_enabled = true
  root_url              = local.vault_ui_url
  valid_redirect_uris   = local.vault_redirect_uris
  web_origins           = [local.vault_ui_url]
}

resource "keycloak_openid_group_membership_protocol_mapper" "vault_groups" {
  realm_id            = keycloak_realm.homelab.id
  client_id           = keycloak_openid_client.vault.id
  name                = "groups"
  claim_name          = "groups"
  full_path           = false
  add_to_id_token     = true
  add_to_access_token = true
  add_to_userinfo     = true
}

# ---------- Côté Vault ----------

resource "vault_jwt_auth_backend" "oidc" {
  path                  = "oidc"
  type                  = "oidc"
  description           = "Connexion via Keycloak (realm homelab)"
  oidc_discovery_url    = "https://keycloak.homelab.local/realms/homelab"
  oidc_discovery_ca_pem = file(var.ca_cert_path)
  oidc_client_id        = keycloak_openid_client.vault.client_id
  oidc_client_secret    = random_password.vault_client_secret.result
  default_role          = "default"

  tune {
    listing_visibility = "unauth" # méthode proposée sur la page de connexion de l'UI
    default_lease_ttl  = "8h"
    max_lease_ttl      = "12h"
    token_type         = "default-service"
  }
}

resource "vault_jwt_auth_backend_role" "oidc_default" {
  backend               = vault_jwt_auth_backend.oidc.path
  role_name             = "default"
  role_type             = "oidc"
  user_claim            = "preferred_username"
  groups_claim          = "groups"
  oidc_scopes           = ["openid", "profile", "email"]
  allowed_redirect_uris = local.vault_redirect_uris
  token_policies        = ["default"]
  token_ttl             = 28800 # 8h
}

resource "vault_policy" "oidc_admin" {
  name   = "oidc-admin"
  policy = <<-EOT
    path "*" {
      capabilities = ["create", "read", "update", "patch", "delete", "list", "sudo"]
    }
  EOT
}

resource "vault_policy" "oidc_middleware_read" {
  name   = "oidc-middleware-read"
  policy = <<-EOT
    path "kv/data/middleware/*" {
      capabilities = ["read"]
    }
    path "kv/metadata/middleware/*" {
      capabilities = ["read", "list"]
    }
  EOT
}

locals {
  vault_oidc_groups = {
    devops     = [vault_policy.oidc_admin.name]
    middleware = [vault_policy.oidc_middleware_read.name]
  }
}

# Groupes "externes" : leur appartenance vient du claim groups du jeton Keycloak.
resource "vault_identity_group" "oidc" {
  for_each = local.vault_oidc_groups
  name     = "oidc-${each.key}"
  type     = "external"
  policies = each.value
}

resource "vault_identity_group_alias" "oidc" {
  for_each       = local.vault_oidc_groups
  name           = each.key
  mount_accessor = vault_jwt_auth_backend.oidc.accessor
  canonical_id   = vault_identity_group.oidc[each.key].id
}
