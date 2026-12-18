data "terraform_remote_state" "rancher_bootstrap" {
  backend = "local"
  config = {
    path = "../rancher-bootstrap/terraform.tfstate"
  }
}

# Secret du client OIDC rancher, créé par le workspace keycloak-homelab.
data "terraform_remote_state" "keycloak_homelab" {
  backend = "local"
  config = {
    path = "../keycloak-homelab/terraform.tfstate"
  }
}
