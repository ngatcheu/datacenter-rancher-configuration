# Projets Harbor des applications et comptes robots associés.
# (Le provider harbor est configuré dans harbor-oidc.tf.)

# ---------- Warap ----------
resource "harbor_project" "warap" {
  name   = "warap"
  public = false
}

locals {
  harbor_registry = "harbor.homelab.local"
}

# Mots de passe des robots : 32 caractères avec majuscule, minuscule et chiffre
# (exigence de complexité Harbor).
resource "random_password" "harbor_warap_push" {
  length      = 32
  special     = false
  min_upper   = 1
  min_lower   = 1
  min_numeric = 1
}

resource "random_password" "harbor_warap_pull" {
  length      = 32
  special     = false
  min_upper   = 1
  min_lower   = 1
  min_numeric = 1
}

# Robot de publication (poste de dev : make push).
resource "harbor_robot_account" "warap_push" {
  name        = "warap-push"
  description = "Publication des images Warap (make push)"
  level       = "project"
  secret      = random_password.harbor_warap_push.result
  permissions {
    kind      = "project"
    namespace = harbor_project.warap.name
    access {
      action   = "push"
      resource = "repository"
    }
    access {
      action   = "pull"
      resource = "repository"
    }
  }
}

# Robot de lecture seule (cluster payload : imagePullSecret).
resource "harbor_robot_account" "warap_pull" {
  name        = "warap-pull"
  description = "Tirage des images Warap par le cluster payload"
  level       = "project"
  secret      = random_password.harbor_warap_pull.result
  permissions {
    kind      = "project"
    namespace = harbor_project.warap.name
    access {
      action   = "pull"
      resource = "repository"
    }
  }
}

# Identifiants de publication : à lire avec vault kv get pour docker login.
resource "vault_kv_secret_v2" "harbor_warap_push" {
  mount = "kv"
  name  = "warap/staging/clusterpayload/warap/harbor-push"
  data_json = jsonencode({
    registry = local.harbor_registry
    username = harbor_robot_account.warap_push.full_name
    password = random_password.harbor_warap_push.result
    # Format ~/.docker/config.json, monté tel quel dans les pods de build (BuildKit).
    "config.json" = jsonencode({
      auths = {
        (local.harbor_registry) = {
          auth = base64encode("${harbor_robot_account.warap_push.full_name}:${random_password.harbor_warap_push.result}")
        }
      }
    })
  })
}

# imagePullSecret du namespace apps-warap (VSO le crée en kubernetes.io/dockerconfigjson).
resource "vault_kv_secret_v2" "harbor_warap_pull" {
  mount = "kv"
  name  = "warap/staging/clusterpayload/warap/harbor-pull"
  data_json = jsonencode({
    ".dockerconfigjson" = jsonencode({
      auths = {
        (local.harbor_registry) = {
          username = harbor_robot_account.warap_pull.full_name
          password = random_password.harbor_warap_pull.result
          auth     = base64encode("${harbor_robot_account.warap_pull.full_name}:${random_password.harbor_warap_pull.result}")
        }
      }
    })
  })
}
