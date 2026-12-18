# Crée le secret tls-ca dans cattle-system sur le cluster Rancher (local).
# Ce secret est lu par Rancher pour peupler le setting cacerts,
# ce qui permet aux cattle-cluster-agents des clusters importés de vérifier
# le certificat TLS de Rancher signé par la CA privée homelab.
resource "kubernetes_secret" "tls_ca" {
  count = var.rancher_ca_cert != "" ? 1 : 0

  metadata {
    name      = "tls-ca"
    namespace = "cattle-system"
  }

  type = "Opaque"

  data = {
    "cacerts.pem" = var.rancher_ca_cert
  }
}
