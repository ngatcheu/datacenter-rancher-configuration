terraform {
  required_version = "~> 1.14"
  required_providers {
    keycloak = {
      source  = "keycloak/keycloak"
      version = "~> 5.11"
    }
    # Secrets des clients OIDC, rangés dans Vault pour les applis (VSO).
    vault = {
      source  = "hashicorp/vault"
      version = ">=4.6.0"
    }
    # Configuration de la connexion OIDC de Harbor (harbor-oidc.tf).
    harbor = {
      source  = "goharbor/harbor"
      version = "~> 3.10"
    }
    random = {
      source  = "hashicorp/random"
      version = ">=3.6.0"
    }
  }
}

provider "vault" {
  address      = var.vault_address
  token        = var.vault_root_token
  ca_cert_file = var.ca_cert_path
}

# Deux modes de connexion (README.md, « Bootstrap ») :
# - bootstrap : keycloak_admin_password renseigné -> compte admin humain via admin-cli ;
# - courant   : client de service "terraform" (terraform-client.tf), client_credentials.
locals {
  bootstrap = var.keycloak_admin_password != ""
}

provider "keycloak" {
  url           = var.keycloak_url
  realm         = "master"
  client_id     = local.bootstrap ? "admin-cli" : "terraform"
  client_secret = local.bootstrap ? null : var.keycloak_client_secret
  username      = local.bootstrap ? var.keycloak_admin_username : null
  password      = local.bootstrap ? var.keycloak_admin_password : null

  # Certificat de la Gateway émis par la Home Lab CA (PKI Vault).
  root_ca_certificate = file(var.ca_cert_path)
}
