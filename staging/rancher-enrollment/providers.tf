terraform {
  required_version = "~> 1.14"
  required_providers {
    rancher2 = {
      source  = "rancher/rancher2"
      version = "~> 13.0"
    }
  }
}

provider "rancher2" {
  api_url    = "https://rancher.homelab.local"
  access_key = data.terraform_remote_state.rancher_bootstrap.outputs.rancher_token_id
  secret_key = split(":", data.terraform_remote_state.rancher_bootstrap.outputs.rancher_token)[1]
  insecure   = true
}
