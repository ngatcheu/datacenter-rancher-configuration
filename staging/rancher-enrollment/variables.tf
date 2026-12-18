variable "rancher_host_ip" {
  description = "IP de Rancher à injecter dans /etc/hosts des nodes si DNS non configuré"
  type        = string
  default     = ""
}

variable "ssh_private_key" {
  description = "Contenu de la clé SSH privée pour se connecter aux masters"
  type        = string
  sensitive   = true
}

