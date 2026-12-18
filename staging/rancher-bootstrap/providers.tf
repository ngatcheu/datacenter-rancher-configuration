terraform {
  required_version = "~> 1.14"
  required_providers {
    rancher2 = {
      source  = "rancher/rancher2"
      version = "~> 13.0"
    }
  }
}

# Mode bootstrap — utilise le mot de passe initial pour créer le token API
provider "rancher2" {
  alias     = "bootstrap"
  api_url   = "https://rancher.homelab.local"
  insecure  = true
  bootstrap = true
}
