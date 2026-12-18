variable "ldap_service_account_username_dn" {
  description = "Nom d'utilisateur du compte de service LDAP"
  type        = string
  sensitive   = true
}

variable "ldap_service_account_username" {
  description = "Nom d'utilisateur du compte de service LDAP"
  type        = string
  sensitive   = true
}

variable "ldap_service_account_password" {
  description = "Mot de passe du compte de service LDAP"
  type        = string
  sensitive   = true
}

variable "cluster_list" {
  description = "Map of downstream clusters to manage in Rancher"
  type = map(object({
    owners = optional(map(object({
      group = string
      train = string
    })), {})
    master_ip   = optional(string, "")
    master_user = optional(string, "root")
    is_local    = optional(bool, false) # true for k3d/kind/minikube clusters
  }))
}

variable "global_role_bindings" {
  description = "Map of global role bindings for LDAP groups"
  type = map(object({
    global_role_id = string
    group_cn       = string
    group_ou       = string
  }))
  default = {}
}

variable "global_settings" {
  description = "Map of global settings to apply in Rancher"
  type        = any
}

variable "feature_flags" {
  description = "Map of feature flags to enable/disable in Rancher"
  type        = map(bool)
  default     = {}
}

variable "ldap" {
  description = "Configuration de la connexion LDAP"
  type = object({
    url           = string
    port          = number
    base_dn       = string
    test_username = string
    test_password = string
  })
}

variable "auth_provider" {
  description = "Fournisseur d'identité de Rancher : openldap (LDAP direct) ou generic_oidc (Keycloak). Un seul actif à la fois."
  type        = string
  default     = "openldap"
  validation {
    condition     = contains(["openldap", "generic_oidc"], var.auth_provider)
    error_message = "auth_provider doit valoir openldap ou generic_oidc."
  }
}

variable "oidc" {
  description = "Connexion OIDC (Keycloak), utilisée si auth_provider = generic_oidc."
  type = object({
    issuer        = string
    client_id     = string
    client_secret = string
    rancher_url   = string
  })
  default   = null
  sensitive = true
}
