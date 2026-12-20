# Secrets de la pile MLOps (cluster payload), générés ici et rangés dans Vault.

# ---------- SeaweedFS (stockage S3) ----------
# Identité S3 utilisée par MLflow (et les notebooks via MLflow, en mode proxy).
resource "random_password" "s3_mlflow_access_key" {
  length  = 20
  special = false
  upper   = true
  lower   = false
}

resource "random_password" "s3_mlflow_secret_key" {
  length  = 40
  special = false
}

# Configuration d'authentification S3 de SeaweedFS (clé seaweedfs_s3_config attendue par le chart).
resource "vault_kv_secret_v2" "seaweedfs_s3_config" {
  mount = vault_mount.kv.path
  name  = "middleware/${local.env}/${local.cluster}/seaweedfs/seaweedfs-s3-config"
  data_json = jsonencode({
    seaweedfs_s3_config = jsonencode({
      identities = [
        {
          name = "mlflow"
          credentials = [{
            accessKey = random_password.s3_mlflow_access_key.result
            secretKey = random_password.s3_mlflow_secret_key.result
          }]
          actions = ["Admin", "Read", "Write", "List", "Tagging"]
        },
        # Warap (warap.tf) : limité à ses deux buckets.
        {
          name = "warap"
          credentials = [{
            accessKey = random_password.s3_warap_access_key.result
            secretKey = random_password.s3_warap_secret_key.result
          }]
          actions = flatten([
            for b in ["warap-media", "warap-public"] : [
              "Admin:${b}", "Read:${b}", "Write:${b}", "List:${b}", "Tagging:${b}",
            ]
          ])
        },
        # Lecture anonyme du seul bucket public de Warap (photos de profil, etc.).
        # SeaweedFS n'applique pas une restriction par préfixe : d'où un bucket dédié.
        # warap-media (documents KYC) reste entièrement privé.
        {
          name    = "anonymous"
          actions = ["Read:warap-public"]
        },
      ]
    })
  })
}

# ---------- MLflow ----------
resource "vault_kv_secret_v2" "mlflow_s3" {
  mount = vault_mount.kv.path
  name  = "middleware/${local.env}/${local.cluster}/mlflow/mlflow-s3"
  data_json = jsonencode({
    AWS_ACCESS_KEY_ID     = random_password.s3_mlflow_access_key.result
    AWS_SECRET_ACCESS_KEY = random_password.s3_mlflow_secret_key.result
  })
}

resource "random_password" "mlflow_db" {
  length  = 32
  special = false
}

# Base CloudNativePG (secret de type basic-auth : username / password).
resource "vault_kv_secret_v2" "mlflow_db" {
  mount = vault_mount.kv.path
  name  = "middleware/${local.env}/${local.cluster}/mlflow/mlflow-db-secret"
  data_json = jsonencode({
    username = "mlflow"
    password = random_password.mlflow_db.result
  })
}
