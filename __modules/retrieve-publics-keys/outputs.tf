output "cluster_public_keys" {
  description = "Clés publiques SA des clusters pour authentification Vault JWT"
  value = {
    for cluster_name, data in data.external.cluster_public_keys :
    cluster_name => try(base64decode(data.result.pem_base64), "")
  }
}
