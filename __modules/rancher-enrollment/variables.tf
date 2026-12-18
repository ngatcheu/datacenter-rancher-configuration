variable "clusters_to_enroll" {
  description = "Map of remote clusters to enroll (SSH). Must only contain clusters with master_ip != \"local\"."
  type = map(object({
    kubectl_command = string
    manifest_url    = string
    master_ip       = string
    master_user     = string
  }))
}

variable "ssh_private_key" {
  description = "SSH private key content for connecting to cluster masters"
  type        = string
  sensitive   = true
}

variable "ssh_timeout" {
  description = "Timeout for SSH connection"
  type        = string
  default     = "5m"
}

variable "rancher_host_ip" {
  description = "IP de Rancher à injecter dans /etc/hosts des nodes si DNS non configuré"
  type        = string
  default     = ""
}

variable "rancher_ca_cert" {
  description = "Rancher CA certificate (PEM) to create tls-ca secret in cattle-system on downstream clusters"
  type        = string
  sensitive   = true
  default     = ""
}
