resource "rancher2_global_role_binding" "ldap_binding" {
  for_each = var.global_role_bindings

  name               = "${each.key}-ldap-binding"
  global_role_id     = each.value.global_role_id
  group_principal_id = var.auth_provider == "openldap" ? "openldap_group://cn=${each.value.group_cn},ou=${each.value.group_ou},${var.ldap.base_dn}" : "genericoidc_group://${each.value.group_cn}"
}

