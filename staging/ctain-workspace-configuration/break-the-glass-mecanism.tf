# module "break_the_glass" {
#   source = "../../__modules/break-the-glass"
#   env    = "staging"
#   git_groups_cluster_access = {
#     "clusterpayload" = ["plateforme-usine-logicielle"]
#   }
#   rancher_cluster_ids = data.terraform_remote_state.rancher_configuration.outputs.cluster_registration_commands
# }
