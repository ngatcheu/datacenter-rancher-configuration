terraform {
  required_version = "~> 1.14"
  required_providers {
    rancher2 = {
      source  = "rancher/rancher2"
      version = "~> 13.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.0"
    }
  }
}

locals {
  rancher_token = data.terraform_remote_state.rancher_bootstrap.outputs.rancher_token
}



provider "rancher2" {
  api_url    = "https://rancher.homelab.local"
  access_key = data.terraform_remote_state.rancher_bootstrap.outputs.rancher_token_id
  secret_key = split(":", data.terraform_remote_state.rancher_bootstrap.outputs.rancher_token)[1]
  insecure   = true
}

# Kubernetes provider via Rancher API proxy (cluster local = cluster-rancher)
provider "kubernetes" {
  host                   = "https://rancher.homelab.local/k8s/clusters/local"
  token                  = local.rancher_token
  insecure               = true
}

