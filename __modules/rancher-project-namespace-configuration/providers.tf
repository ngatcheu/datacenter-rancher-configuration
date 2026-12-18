terraform {
  required_version = "~> 1.14"
  required_providers {
    rancher2 = {
      source  = "rancher/rancher2"
      version = "~> 13.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.8"
    }
    # vault = {
    #   source  = "hashicorp/vault"
    #   version = ">=4.6.0"
    # }
  }
}
