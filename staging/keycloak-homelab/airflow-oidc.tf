# Client OIDC d'Airflow (FAB, OAuth). Rappel : /auth/oauth-authorized/keycloak.
# Le secret est livré dans platform-data-airflow par VSO (airflow-oidc-secret).

resource "random_password" "airflow_client_secret" {
  length  = 40
  special = false
}

resource "keycloak_openid_client" "airflow" {
  realm_id              = keycloak_realm.homelab.id
  client_id             = "airflow"
  name                  = "Airflow"
  enabled               = true
  access_type           = "CONFIDENTIAL"
  client_secret         = random_password.airflow_client_secret.result
  standard_flow_enabled = true
  root_url              = "https://airflow.homelab.local"
  valid_redirect_uris   = ["https://airflow.homelab.local/auth/oauth-authorized/keycloak"]
  web_origins           = ["https://airflow.homelab.local"]
}

resource "keycloak_openid_group_membership_protocol_mapper" "airflow_groups" {
  realm_id            = keycloak_realm.homelab.id
  client_id           = keycloak_openid_client.airflow.id
  name                = "groups"
  claim_name          = "groups"
  full_path           = false
  add_to_id_token     = true
  add_to_access_token = true
  add_to_userinfo     = true
}

resource "vault_kv_secret_v2" "airflow_oidc" {
  mount = "kv"
  name  = "middleware/staging/clusterpayload/airflow-oidc/airflow-oidc-secret"
  data_json = jsonencode({
    client-secret = random_password.airflow_client_secret.result
  })
}
