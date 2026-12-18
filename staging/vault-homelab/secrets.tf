locals {
  cluster = "clusterpayload"
  env     = "staging"
}

resource "vault_kv_secret_v2" "openldap" {
  mount = vault_mount.kv.path
  name  = "middleware/${local.env}/${local.cluster}/openldap/openldap-secret"

  data_json = jsonencode({
    admin-password  = var.secrets["openldap_admin_password"]
    config-password = var.secrets["openldap_config_password"]
  })
}

resource "vault_kv_secret_v2" "phpipam" {
  mount = vault_mount.kv.path
  name  = "middleware/${local.env}/${local.cluster}/phpipam/phpipam-secret"

  data_json = jsonencode({
    database-password = var.secrets["phpipam_database_password"]
  })
}

# Mot de passe admin de Harbor généré ici (l'ancien, dans secrets.auto.tfvars, a fuité).
# Harbor ne le lit qu'à sa première installation : après un changement, l'appliquer
# aussi dans Harbor via l'API (voir README.md, « Rotation du mot de passe admin Harbor »).
resource "random_password" "harbor_admin" {
  length  = 32
  special = false
}

resource "vault_kv_secret_v2" "harbor" {
  mount = vault_mount.kv.path
  name  = "middleware/${local.env}/${local.cluster}/harbor/harbor-secret"

  data_json = jsonencode({
    harborAdminPassword = random_password.harbor_admin.result
    secretKey           = var.secrets["harbor_secret_key"]
  })
}

resource "vault_kv_secret_v2" "adminer_basic_auth" {
  mount = vault_mount.kv.path
  name  = "middleware/${local.env}/${local.cluster}/adminer/adminer-basic-auth"

  data_json = jsonencode({
    auth = var.secrets["adminer_basic_auth"]
  })
}

# Mot de passe de démarrage de Rancher (VaultStaticSecret rancher-bootstrap-secret,
# cluster Rancher) : sans lui, la HelmRelease rancher reste bloquée.
resource "vault_kv_secret_v2" "rancher" {
  mount = vault_mount.kv.path
  name  = "middleware/${local.env}/clusterrancher/rancher/rancher-secret"

  data_json = jsonencode({
    bootstrapPassword = var.secrets["rancher_bootstrap_password"]
  })
}

resource "vault_kv_secret_v2" "warap_db" {
  mount = vault_mount.kv.path
  name  = "warap/${local.env}/${local.cluster}/warap/warap-db-secret"

  data_json = jsonencode({
    username = var.secrets["warap_db_username"]
    password = var.secrets["warap_db_password"]
  })
}

# Compte admin Airflow (createUserJob, FAB) : généré ici, jamais écrit en clair dans
# un dépôt. Lu par la HelmRelease airflow (VaultStaticSecret airflow-admin-secret dans
# flux-system, valuesFrom). Pour le voir :
#   vault kv get -field=adminPassword kv/middleware/staging/clusterpayload/airflow/airflow-secret
resource "random_password" "airflow_admin" {
  length  = 24
  special = false
}

resource "vault_kv_secret_v2" "airflow" {
  mount = vault_mount.kv.path
  name  = "middleware/${local.env}/${local.cluster}/airflow/airflow-secret"

  data_json = jsonencode({
    adminPassword = random_password.airflow_admin.result
  })
}

# Keycloak (namespace infra-auth-keycloak) : mots de passe générés ici, jamais écrits
# en clair dans un dépôt. Clés username/password attendues telles quelles par
# l'opérateur Keycloak (bootstrapAdmin) et par CloudNativePG (bootstrap.initdb.secret).
#   vault kv get kv/middleware/staging/clusterpayload/keycloak/keycloak-admin-secret
resource "random_password" "keycloak_admin" {
  length  = 24
  special = false
}

resource "random_password" "keycloak_db" {
  length  = 32
  special = false
}

# Compte admin temporaire : Keycloak demande de le remplacer par un admin permanent.
resource "vault_kv_secret_v2" "keycloak_admin" {
  mount = vault_mount.kv.path
  name  = "middleware/${local.env}/${local.cluster}/keycloak/keycloak-admin-secret"

  data_json = jsonencode({
    username = "admin"
    password = random_password.keycloak_admin.result
  })
}

resource "vault_kv_secret_v2" "keycloak_db" {
  mount = vault_mount.kv.path
  name  = "middleware/${local.env}/${local.cluster}/keycloak/keycloak-db-secret"

  data_json = jsonencode({
    username = "keycloak"
    password = random_password.keycloak_db.result
  })
}
