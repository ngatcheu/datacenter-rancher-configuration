# Realm des utilisateurs du homelab (le realm master reste réservé à l'administration).
resource "keycloak_realm" "homelab" {
  realm        = "homelab"
  enabled      = true
  display_name = "Home Lab"

  ssl_required             = "external"
  login_with_email_allowed = true
  duplicate_emails_allowed = false
  # Annuaire en lecture seule : mots de passe et profils se gèrent dans OpenLDAP.
  reset_password_allowed = false
  edit_username_allowed  = false

  internationalization {
    supported_locales = ["fr", "en"]
    default_locale    = "fr"
  }

  # Valeurs compatibles avec toutes les applis d'authentification (Aegis, Google Authenticator…).
  otp_policy {
    type      = "totp"
    algorithm = "HmacSHA1"
    digits    = 6
    period    = 30
  }

  security_defenses {
    brute_force_detection {
      max_login_failures = 5
    }
  }
}

# MFA obligatoire : tout nouvel utilisateur (y compris importé depuis LDAP à sa première
# connexion) doit configurer un OTP. Le flux "browser" demande ensuite l'OTP à chaque
# connexion, puisqu'il est configuré.
resource "keycloak_required_action" "configure_totp" {
  realm_id       = keycloak_realm.homelab.id
  alias          = "CONFIGURE_TOTP"
  name           = "Configure OTP"
  enabled        = true
  default_action = true
}
