variable "rancher_bootstrap_password" {
  description = "Mot de passe bootstrap initial défini dans le chart Rancher (bootstrapPassword)"
  type        = string
  sensitive   = true
}

variable "rancher_admin_password" {
  description = "Nouveau mot de passe admin Rancher après bootstrap"
  type        = string
  sensitive   = true
}
