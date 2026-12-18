# Bootstrap Rancher : définit le mot de passe admin et crée un token API Terraform
resource "rancher2_bootstrap" "admin" {
  provider         = rancher2.bootstrap
  initial_password = var.rancher_bootstrap_password
  password         = var.rancher_admin_password
}
