data "rancher2_setting" "cacerts" {
  name = "cacerts"
}

data "terraform_remote_state" "rancher_configuration" {
  backend = "local"
  config = {
    path = "../rancher-configuration/terraform.tfstate"
  }
}

data "terraform_remote_state" "rancher_bootstrap" {
  backend = "local"
  config = {
    path = "../rancher-bootstrap/terraform.tfstate"
  }
}