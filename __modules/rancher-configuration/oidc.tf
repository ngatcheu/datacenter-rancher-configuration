# Connexion via Keycloak (OIDC). Rancher n'accepte qu'un fournisseur externe actif :
# depends_on garantit que LDAP est désactivé avant l'activation de l'OIDC.
resource "rancher2_auth_config_generic_oidc" "keycloak" {
  count = var.auth_provider == "generic_oidc" ? 1 : 0

  issuer        = var.oidc.issuer
  client_id     = var.oidc.client_id
  client_secret = var.oidc.client_secret
  rancher_url   = var.oidc.rancher_url
  scopes        = "openid profile email"
  groups_field  = "groups"

  # Seuls les membres des groupes qui ont un rôle global peuvent se connecter.
  access_mode           = "restricted"
  allowed_principal_ids = [for b in var.global_role_bindings : "genericoidc_group://${b.group_cn}"]
  enabled               = true

  depends_on = [rancher2_auth_config_openldap.openldap]
}
