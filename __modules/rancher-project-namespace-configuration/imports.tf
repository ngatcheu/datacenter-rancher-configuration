data "rancher2_role_template" "cluster_reader" {
  name = "cluster-reader"
}

data "rancher2_role_template" "user_permissions_project" {
  name = "user"
}


data "rancher2_role_template" "cicd" {
  name = "cicd"
}
