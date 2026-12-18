data "aws_secretsmanager_secret_version" "hcp_secrets" {
  secret_id = "hcp_secret"
}

data "hcp_vault_cluster" "cluster" {
  cluster_id = "sacem-usilo-hcp-vault-dev"
}



resource "hcp_vault_cluster_admin_token" "admin_token" {
  cluster_id = data.hcp_vault_cluster.cluster.cluster_id
}
