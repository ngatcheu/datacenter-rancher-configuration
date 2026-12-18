
data "rancher2_cluster" "clusters" {
  for_each = toset(var.rancher_clusters)
  name     = each.value
}

locals {
  # URLs des API servers — non sensibles, utilisables dans for_each
  cluster_urls = {
    for name, cluster in data.rancher2_cluster.clusters :
    name => try(
      coalesce(
        lookup(var.api_server_url_overrides, name, null),
        try(regex("server:\\s+\"(https://[^\"]+)\"", cluster.kube_config)[0], null),
        try(cluster.cluster_auth_endpoint[0].enabled ? "https://${cluster.cluster_auth_endpoint[0].fqdn}:6443" : null, null)
      ),
      ""
    )
  }

  # Tokens d'authentification — sensibles, passés uniquement dans program[]
  cluster_tokens = {
    for name, cluster in data.rancher2_cluster.clusters :
    name => coalesce(
      lookup(var.api_server_token_overrides, name, null),
      try(regex("token:\\s+\"([^\"]+)\"", cluster.kube_config)[0], null),
      ""
    )
  }

  # Map non-sensible des clusters valides (URL non vide + token non vide)
  # nonsensitive() sur le booléen uniquement — on ne révèle pas le token
  valid_cluster_urls = {
    for name, url in local.cluster_urls :
    name => url
    if url != "" && nonsensitive(local.cluster_tokens[name] != "")
  }
}

# Récupération de la clé publique SA via l'endpoint JWKS Kubernetes et conversion en PEM
# Utilise un script Python externe pour une meilleure maintenabilité et testabilité
data "external" "cluster_public_keys" {
  for_each = local.valid_cluster_urls

  program = [
    "python3",
    "${path.module}/scripts/retrieve_publics_keys.py",
    each.key,
    each.value,
    local.cluster_tokens[each.key]
  ]
}
