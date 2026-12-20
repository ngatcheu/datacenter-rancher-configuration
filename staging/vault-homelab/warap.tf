# Secrets de l'application Warap (namespace apps-warap, cluster payload).
# Tout est généré ici : aucun secret applicatif n'est écrit en clair dans un dépôt.
# Lus dans le cluster par VSO (VaultStaticSecret, payload apps/warap/vault-secrets.yaml).

# --- Base PostgreSQL (CloudNativePG warap-db : 8 bases, un seul propriétaire) ---
resource "random_password" "warap_db" {
  length  = 32
  special = false
}

# Remplace l'ancienne version (identifiants lus dans var.secrets) : même adresse,
# même chemin Vault, mise à jour en place.
resource "vault_kv_secret_v2" "warap_db" {
  mount = vault_mount.kv.path
  name  = "warap/${local.env}/${local.cluster}/warap/warap-db-secret"
  data_json = jsonencode({
    username = "warap"
    password = random_password.warap_db.result
  })
}

# --- Clé de signature des JWT, partagée par les 9 services ---
resource "random_id" "warap_secret_key" {
  byte_length = 32
}

resource "vault_kv_secret_v2" "warap_app" {
  mount = vault_mount.kv.path
  name  = "warap/${local.env}/${local.cluster}/warap/warap-app"
  data_json = jsonencode({
    SECRET_KEY  = random_id.warap_secret_key.hex
    DB_PASSWORD = random_password.warap_db.result
  })
}

# --- Identité S3 SeaweedFS (bucket warap-media uniquement) ---
# Déclarée dans la config S3 de SeaweedFS (mlops.tf, seaweedfs_s3_config).
resource "random_password" "s3_warap_access_key" {
  length  = 20
  special = false
  upper   = true
  lower   = false
}

resource "random_password" "s3_warap_secret_key" {
  length  = 40
  special = false
}

resource "vault_kv_secret_v2" "warap_s3" {
  mount = vault_mount.kv.path
  name  = "warap/${local.env}/${local.cluster}/warap/warap-s3"
  data_json = jsonencode({
    S3_ACCESS_KEY         = random_password.s3_warap_access_key.result
    S3_SECRET_KEY         = random_password.s3_warap_secret_key.result
    AWS_ACCESS_KEY_ID     = random_password.s3_warap_access_key.result
    AWS_SECRET_ACCESS_KEY = random_password.s3_warap_secret_key.result
  })
}

# --- Fournisseurs externes (SMS, e-mail, Mobile Money, Firebase) ---
# Créé vide : les vraies valeurs se saisissent dans Vault (UI ou CLI), jamais dans Git.
# ignore_changes : Terraform ne les écrase pas après la saisie.
resource "vault_kv_secret_v2" "warap_external" {
  mount = vault_mount.kv.path
  name  = "warap/${local.env}/${local.cluster}/warap/warap-external"
  data_json = jsonencode({
    SMS_API_KEY               = ""
    SMS_USERNAME              = "sandbox"
    SMTP_USER                 = ""
    SMTP_PASSWORD             = ""
    EMAIL_FROM                = ""
    MTN_MOMO_API_KEY          = ""
    MTN_MOMO_API_USER         = ""
    MTN_MOMO_SUBSCRIPTION_KEY = ""
    ORANGE_MONEY_API_KEY      = ""
    "firebase.json"           = "{}"
  })

  lifecycle {
    ignore_changes = [data_json]
  }
}

# --- Clé de déploiement GitHub (lecture seule) pour le build des images (Argo Workflows) ---
# Le dépôt warap-application est privé. La clé privée ne quitte jamais Vault ; la clé
# publique (output warap_git_deploy_public_key) s'ajoute à la main dans GitHub :
# Settings → Deploy keys → Add deploy key, SANS cocher « Allow write access ».
resource "tls_private_key" "warap_git" {
  algorithm = "ED25519"
}

resource "vault_kv_secret_v2" "warap_git" {
  mount = vault_mount.kv.path
  name  = "warap/${local.env}/${local.cluster}/warap/warap-git"
  data_json = jsonencode({
    ssh-privatekey = tls_private_key.warap_git.private_key_openssh
  })
}

output "warap_git_deploy_public_key" {
  description = "Clé publique à ajouter en Deploy key (lecture seule) sur ngatcheu/warap-application"
  value       = tls_private_key.warap_git.public_key_openssh
}
