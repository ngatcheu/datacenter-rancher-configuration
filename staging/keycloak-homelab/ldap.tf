# Fédération de l'OpenLDAP de standalone-1, en lecture seule : l'annuaire reste la
# source (playbooks Ansible datacenter-openldap-playbooks). Même schéma que l'auth
# Rancher (__modules/rancher-configuration/ldap.tf).
resource "keycloak_ldap_user_federation" "openldap" {
  realm_id = keycloak_realm.homelab.id
  name     = "openldap"
  enabled  = true
  vendor   = "OTHER"

  connection_url  = var.ldap.url
  bind_dn         = var.ldap_service_account_username_dn
  bind_credential = var.ldap_service_account_password

  users_dn                = var.ldap.users_dn
  search_scope            = "ONE_LEVEL"
  user_object_classes     = ["inetOrgPerson"]
  username_ldap_attribute = "uid"
  rdn_ldap_attribute      = "uid"
  uuid_ldap_attribute     = "entryUUID"

  edit_mode          = "READ_ONLY"
  import_enabled     = true
  sync_registrations = false
  trust_email        = true
  pagination         = true

  full_sync_period    = 86400 # 24 h
  changed_sync_period = 3600  # 1 h
}

# Groupes devops / middleware / usilo (ou=groups, groupOfNames, member = DN complet).
resource "keycloak_ldap_group_mapper" "groups" {
  realm_id                = keycloak_realm.homelab.id
  ldap_user_federation_id = keycloak_ldap_user_federation.openldap.id
  name                    = "groups"

  ldap_groups_dn                 = var.ldap.groups_dn
  group_name_ldap_attribute      = "cn"
  group_object_classes           = ["groupOfNames"]
  membership_ldap_attribute      = "member"
  membership_attribute_type      = "DN"
  membership_user_ldap_attribute = "uid"
  user_roles_retrieve_strategy   = "LOAD_GROUPS_BY_MEMBER_ATTRIBUTE"

  mode                                 = "READ_ONLY"
  preserve_group_inheritance           = false
  drop_non_existing_groups_during_sync = false
}
