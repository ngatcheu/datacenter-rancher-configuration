# Secrets d'Artifactory OSS (cluster payload), générés ici et rangés dans Vault.

# Clés de cluster exigées par le chart : master key (64 hex) et join key (32 hex).
# Ne pas les changer après l'installation : la master key chiffre des données en base.
resource "random_id" "artifactory_master_key" {
  byte_length = 32
}

resource "random_id" "artifactory_join_key" {
  byte_length = 16
}

resource "vault_kv_secret_v2" "artifactory_keys" {
  mount = vault_mount.kv.path
  name  = "middleware/${local.env}/${local.cluster}/artifactory/artifactory-keys"
  data_json = jsonencode({
    master-key = random_id.artifactory_master_key.hex
    join-key   = random_id.artifactory_join_key.hex
  })
}

# ---------- Base PostgreSQL (CloudNativePG) ----------
resource "random_password" "artifactory_db" {
  length  = 32
  special = false
}

# Pour CNPG (secret de type basic-auth : username / password).
resource "vault_kv_secret_v2" "artifactory_db" {
  mount = vault_mount.kv.path
  name  = "middleware/${local.env}/${local.cluster}/artifactory/artifactory-db-secret"
  data_json = jsonencode({
    username = "artifactory"
    password = random_password.artifactory_db.result
  })
}

# Pour Artifactory (database.secrets du chart : utilisateur, mot de passe, URL JDBC).
resource "vault_kv_secret_v2" "artifactory_db_conn" {
  mount = vault_mount.kv.path
  name  = "middleware/${local.env}/${local.cluster}/artifactory/artifactory-db-conn"
  data_json = jsonencode({
    db-user     = "artifactory"
    db-password = random_password.artifactory_db.result
    db-url      = "jdbc:postgresql://artifactory-db-rw:5432/artifactory"
  })
}

# ---------- Compte admin ----------
# Le chart recopie bootstrap.creds à chaque démarrage du pod : Artifactory
# réapplique alors ce mot de passe. Vault reste donc la référence.
resource "random_password" "artifactory_admin" {
  length      = 24
  special     = false
  min_upper   = 1
  min_lower   = 1
  min_numeric = 1
}

resource "vault_kv_secret_v2" "artifactory_admin" {
  mount = vault_mount.kv.path
  name  = "middleware/${local.env}/${local.cluster}/artifactory/artifactory-admin"
  data_json = jsonencode({
    password          = random_password.artifactory_admin.result
    "bootstrap.creds" = "admin@*=${random_password.artifactory_admin.result}"
  })
}
