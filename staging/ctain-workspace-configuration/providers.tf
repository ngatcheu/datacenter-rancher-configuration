terraform {
  required_version = "~> 1.14"
  required_providers {
    rancher2 = {
      source  = "rancher/rancher2"
      version = "~> 13.0"
    }
    # vault = {
    #   source  = "hashicorp/vault"
    #   version = ">=4.6.0"
    # }
    # gitlab = {
    #   source  = "gitlabhq/gitlab"
    #   version = "~>17"
    # }
    external = {
      source  = "hashicorp/external"
      version = "~> 2.0"
    }
  }
}

provider "rancher2" {
  api_url    = "https://rancher.homelab.local"
  access_key = var.rancher_terraform_access_key
  secret_key = var.rancher_terraform_secret_key
  insecure   = true
}

# provider "vault" {
#   token     = data.terraform_remote_state.admin_token_state.outputs.cluster_admin_token
#   address   = "https://sacem-usilo-hcp-vault-dev-private-vault-b3ba525f.e87934c7.z1.hashicorp.cloud:8200"
#   namespace = "admin/sacem"
# }

# provider "gitlab" {
#   base_url = "https://gitlab.prusilo.interne.cloud.sacem.fr"
#   token    = var.gitlab_access_token
# }
