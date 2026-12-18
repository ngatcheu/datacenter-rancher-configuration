# Client de service utilisé par Terraform après le bootstrap : aucun mot de passe
# humain dans .env, et compatible avec la MFA des comptes admin.
data "keycloak_realm" "master" {
  realm = "master"
}

data "keycloak_role" "master_admin" {
  realm_id = data.keycloak_realm.master.id
  name     = "admin"
}

resource "keycloak_openid_client" "terraform" {
  realm_id    = data.keycloak_realm.master.id
  client_id   = "terraform"
  name        = "Terraform"
  description = "Client de service de datacenter-rancher-configuration/staging/keycloak-homelab"
  enabled     = true

  access_type                  = "CONFIDENTIAL"
  service_accounts_enabled     = true
  standard_flow_enabled        = false
  direct_access_grants_enabled = false
  implicit_flow_enabled        = false
}

# Keycloak >= 26.8.2 : l'API d'administration exige l'audience du scope kc-admin-api,
# sinon 401 (admin-cli l'a par défaut, pas les clients créés). Listes complètes : cette
# ressource remplace les scopes par défaut ET optionnels du client (valeurs Keycloak
# d'origine, plus kc-admin-api).
resource "keycloak_client_scope_assignments" "terraform" {
  realm_id  = data.keycloak_realm.master.id
  client_id = keycloak_openid_client.terraform.id
  default_scopes = [
    "web-origins",
    "service_account",
    "acr",
    "roles",
    "profile",
    "basic",
    "email",
    "kc-admin-api",
  ]
  optional_scopes = [
    "address",
    "phone",
    "offline_access",
    "organization",
    "microprofile-jwt",
  ]
}

resource "keycloak_openid_client_service_account_realm_role" "terraform_admin" {
  realm_id                = data.keycloak_realm.master.id
  service_account_user_id = keycloak_openid_client.terraform.service_account_user_id
  role                    = data.keycloak_role.master_admin.name
}
