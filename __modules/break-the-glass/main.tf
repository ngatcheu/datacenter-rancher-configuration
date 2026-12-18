locals {
  gitlab_suffix = {
    "staging"    = "_dev"
    "production" = ""
  }
}
data "gitlab_group" "usine_logicielle" {
  full_path = "dsi/plateforme/usine-logicielle"
}

resource "gitlab_group_variable" "cluster_access" {
  for_each = var.git_groups_cluster_access

  group     = data.gitlab_group.usine_logicielle.id
  key       = "USILO_BREAKING_GLASS_${upper(replace(each.key, "-", "_"))}${upper(local.gitlab_suffix[var.env])}"
  value     = join(",", each.value)
  protected = false
  masked    = false
}

resource "rancher2_role_template" "admin_cluster" {
  name        = "cluster-admin"
  context     = "cluster"
  description = "Provides full access to cluster resources."

  role_template_ids = ["cluster-admin"]
}

resource "random_password" "admin_cluster_user_password" {
  for_each = var.git_groups_cluster_access

  length  = 32
  special = false
}

resource "rancher2_user" "admin_cluster_user" {
  for_each = var.git_groups_cluster_access
  name     = "${each.key}-admin"
  username = "${each.key}-admin"
  password = random_password.admin_cluster_user_password[each.key].result
  lifecycle {
    prevent_destroy = true
  }
}

resource "rancher2_cluster_role_template_binding" "cluster_binding" {
  for_each         = rancher2_user.admin_cluster_user
  name             = "${each.value.name}-admin"
  role_template_id = rancher2_role_template.admin_cluster.id
  cluster_id       = var.rancher_cluster_ids[each.key].cluster_id
  user_id          = each.value.id
}

resource "rancher2_global_role_binding" "user_api_access" {
  for_each       = rancher2_user.admin_cluster_user
  global_role_id = "user"
  user_id        = each.value.id
}

resource "vault_kv_secret_v2" "admin_cluster_user_password" {
  for_each = var.git_groups_cluster_access

  namespace = "plateforme-usine-logicielle"
  mount     = var.env
  name      = "usilo-ctain/ctain-workspace-factory/${each.key}-admin"

  data_json = jsonencode({
    password = random_password.admin_cluster_user_password[each.key].result
  })
}

