module "clusters_public_keys" {
  source = "../../__modules/retrieve-publics-keys"

  rancher_clusters = data.terraform_remote_state.rancher_enrollment.outputs.enrolled_clusters
}

# module "vault_ctain_authentification_access" {
#   source   = "../../__modules/ctain-vault-authentification-access"
#   for_each = module.clusters_public_keys.cluster_public_keys
#
#   cluster_name                      = each.key
#   kubernetes_cluster_public_key     = each.value
#   vault_secret_operator_policy_name = module.vault_secrets_operator_configuration.vault_secret_operator_policy_name
# }

# module "vault_secrets_operator_configuration" {
#   source = "../../__modules/vault-secrets-operator"
# }

# module "vault_kubernetes_app_access" {
#   for_each = var.kubernetes_access
#
#   source                      = "../../__modules/ctain-vault-access"
#   vault_jwt_auth_backend_path = module.vault_ctain_authentification_access[each.value.cluster_name].vault_jwt_auth_backend_path
#   vault_namespace             = each.value.vault_namespace
#   kubernetes_namespaces       = each.value.kubernetes_namespaces
#   vault_environment           = each.value.vault_environment
#   pki_certificate_access      = each.value.pki_certificate_access
# }
