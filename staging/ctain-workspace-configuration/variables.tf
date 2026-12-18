variable "rancher_terraform_access_key" {
  description = "Rancher Terraform provider access key"
  type        = string
  sensitive   = true
}

variable "rancher_terraform_secret_key" {
  description = "Rancher Terraform provider secret key"
  type        = string
  sensitive   = true
}

# variable "kubernetes_access" {
#   description = "Nested map of Kubernetes access configurations per environment and application."
#   type = map(object({
#     cluster_name          = string
#     vault_namespace       = string
#     kubernetes_namespaces = list(string)
#     vault_environment     = string
#     pki_certificate_access = optional(object({
#       enabled         = optional(bool, false)
#       mount_path      = optional(string)
#       allowed_domains = optional(list(string))
#       }), {
#       enabled = false
#     })
#   }))
# }

# variable "gitlab_access_token" {
#   description = "Gitlab access token"
#   type        = string
#   sensitive   = true
# }
