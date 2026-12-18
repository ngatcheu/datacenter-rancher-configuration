# Clients OIDC d'Argo CD (cluster rancher) et d'Argo Workflows (cluster payload).
# Les secrets sont rangés dans Vault et livrés dans les namespaces par VSO.

locals {
  argo_clients = {
    argocd = {
      name         = "Argo CD"
      url          = "https://argocd-rancher.homelab.local"
      redirect_uri = "https://argocd-rancher.homelab.local/auth/callback"
      vault_path   = "middleware/staging/clusterrancher/argocd/argocd-oidc-secret"
    }
    argo-workflows = {
      name         = "Argo Workflows"
      url          = "https://argo.homelab.local"
      redirect_uri = "https://argo.homelab.local/oauth2/callback"
      vault_path   = "middleware/staging/clusterpayload/argo-workflows/argo-workflows-sso"
    }
  }
}

resource "random_password" "argo" {
  for_each = local.argo_clients
  length   = 40
  special  = false
}

resource "keycloak_openid_client" "argo" {
  for_each = local.argo_clients

  realm_id                   = keycloak_realm.homelab.id
  client_id                  = each.key
  name                       = each.value.name
  enabled                    = true
  access_type                = "CONFIDENTIAL"
  client_secret              = random_password.argo[each.key].result
  standard_flow_enabled      = true
  pkce_code_challenge_method = each.key == "argocd" ? "S256" : null
  root_url                   = each.value.url
  valid_redirect_uris        = [each.value.redirect_uri]
  web_origins                = [each.value.url]
}

resource "keycloak_openid_group_membership_protocol_mapper" "argo_groups" {
  for_each = local.argo_clients

  realm_id            = keycloak_realm.homelab.id
  client_id           = keycloak_openid_client.argo[each.key].id
  name                = "groups"
  claim_name          = "groups"
  full_path           = false
  add_to_id_token     = true
  add_to_access_token = true
  add_to_userinfo     = true
}

resource "vault_kv_secret_v2" "argo" {
  for_each = local.argo_clients

  mount = "kv"
  name  = each.value.vault_path
  data_json = jsonencode({
    client-id     = each.key
    client-secret = random_password.argo[each.key].result
  })
}
