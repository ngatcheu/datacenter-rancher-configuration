
resource "random_password" "cicd_user_password" {
  length  = 32
  special = false
}

resource "rancher2_user" "cicd_user" {
  name     = "${var.cluster_name}-${var.project_name}-cicd"
  username = "${var.cluster_name}-${var.project_name}-cicd"
  password = random_password.cicd_user_password.result

}

resource "rancher2_project_role_template_binding" "cicd_user_binding" {
  name             = "${rancher2_user.cicd_user.name}-project-member"
  project_id       = rancher2_project.project.id
  role_template_id = data.rancher2_role_template.cicd.id
  user_id          = rancher2_user.cicd_user.id
}

resource "rancher2_cluster_role_template_binding" "cicd_user_binding" {
  name             = "${rancher2_user.cicd_user.name}-cluster-member"
  cluster_id       = var.cluster_id
  role_template_id = data.rancher2_role_template.cluster_reader.id
  user_id          = rancher2_user.cicd_user.id
}

resource "rancher2_global_role_binding" "cicd_user_api_access" {
  global_role_id = "user"
  user_id        = rancher2_user.cicd_user.id
}

# resource "vault_kv_secret_v2" "admin_cluster_user_password" {
#   namespace = "plateforme-usine-logicielle"
#   mount     = var.env
#   name      = "usilo-ctain/ctain-workspace-factory/${rancher2_user.cicd_user.name}"
#
#   data_json = jsonencode({
#     username = rancher2_user.cicd_user.username
#     password = random_password.cicd_user_password.result
#   })
# }

