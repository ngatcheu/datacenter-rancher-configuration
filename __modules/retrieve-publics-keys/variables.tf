variable "rancher_clusters" {
  description = "Liste des noms de clusters Rancher depuis lesquels récupérer les clés publiques"
  type        = list(string)
}

variable "api_server_url_overrides" {
  description = "Override des URLs API server par cluster (utile quand le proxy Rancher ne supporte pas /openid/v1/jwks)"
  type        = map(string)
  default     = {}
}

variable "api_server_token_overrides" {
  description = "Override des tokens d'authentification par cluster (token RKE2 direct au lieu du token Rancher)"
  type        = map(string)
  default     = {}
  sensitive   = true
}
