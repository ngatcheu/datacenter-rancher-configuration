data "terraform_remote_state" "rancher_configuration" {
  backend = "local"
  config = {
    path = "${path.module}/../rancher-configuration/terraform.tfstate"
  }
}

data "terraform_remote_state" "rancher_enrollment" {
  backend = "local"
  config = {
    path = "${path.module}/../rancher-enrollment/terraform.tfstate"
  }
}
