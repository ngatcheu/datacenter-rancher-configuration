variable "keycloak_url" {
  description = "URL de Keycloak (HTTPRoute de payload-gitops-fluxcd)."
  type        = string
  default     = "https://keycloak.homelab.local"
}

variable "vault_address" {
  description = "Adresse de Vault, où sont rangés les secrets des clients OIDC."
  type        = string
  default     = "https://vault.homelab.local"
}

variable "vault_root_token" {
  description = "Token Vault (Makefile : TF_VAR_vault_root_token depuis .env)."
  type        = string
  sensitive   = true
}

variable "ca_cert_path" {
  description = "Certificat de la Home Lab CA, qui signe le certificat de la Gateway."
  type        = string
  default     = "../../../terragrunt_cluster_kubernetes/live/production/payload/rke2/homelab-ca.crt"
}

variable "keycloak_admin_username" {
  description = "Bootstrap uniquement : compte admin du realm master (.env keycloak_admin_username)."
  type        = string
  default     = ""
}

variable "keycloak_admin_password" {
  description = "Bootstrap uniquement : mot de passe du compte admin (.env keycloak_admin_password)."
  type        = string
  default     = ""
  sensitive   = true
}

variable "keycloak_client_secret" {
  description = "Secret du client de service terraform (output terraform_client_secret, .env keycloak_terraform_client_secret). Ignoré si keycloak_admin_password est renseigné (bootstrap)."
  type        = string
  default     = ""
  sensitive   = true
}

variable "ldap" {
  description = "Annuaire OpenLDAP de standalone-1 (datacenter-openldap-playbooks)."
  type = object({
    url       = string
    users_dn  = string
    groups_dn = string
  })
  default = {
    url       = "ldap://192.168.1.120:389"
    users_dn  = "ou=people,dc=homelab,dc=local"
    groups_dn = "ou=groups,dc=homelab,dc=local"
  }
}

# Même compte de lecture que Rancher (Makefile : TF_VAR_ldap_service_account_*).
variable "ldap_service_account_username_dn" {
  description = "DN du compte de lecture de l'annuaire."
  type        = string
}

variable "ldap_service_account_password" {
  description = "Mot de passe du compte de lecture de l'annuaire."
  type        = string
  sensitive   = true
}
