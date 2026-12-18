# Administrateur permanent du realm master, qui remplace l'admin temporaire (bootstrap).
# Mot de passe généré ici et rangé dans Vault ; OTP demandé à la première connexion.

resource "random_password" "master_admin" {
  length  = 32
  special = false
}

resource "keycloak_user" "master_admin" {
  realm_id       = data.keycloak_realm.master.id
  username       = "kcadmin"
  enabled        = true
  email          = "kcadmin@homelab.local"
  email_verified = true
  first_name     = "Keycloak"
  last_name      = "Admin"

  initial_password {
    value     = random_password.master_admin.result
    temporary = false
  }

  required_actions = ["CONFIGURE_TOTP"]

  # Keycloak retire CONFIGURE_TOTP une fois l'OTP enregistré : ne pas le remettre.
  lifecycle {
    ignore_changes = [required_actions]
  }
}

resource "keycloak_user_roles" "master_admin" {
  realm_id = data.keycloak_realm.master.id
  user_id  = keycloak_user.master_admin.id
  role_ids = [data.keycloak_role.master_admin.id]
}

resource "vault_kv_secret_v2" "master_admin" {
  mount = "kv"
  name  = "middleware/staging/clusterpayload/keycloak/keycloak-permanent-admin"
  data_json = jsonencode({
    username = keycloak_user.master_admin.username
    password = random_password.master_admin.result
  })
}
