resource "terraform_data" "enroll_cluster" {
  for_each = var.clusters_to_enroll

  input = {
    master_ip       = each.value.master_ip
    master_user     = each.value.master_user
    manifest_url    = each.value.manifest_url
    ssh_private_key = var.ssh_private_key
    ssh_timeout     = var.ssh_timeout
  }

  triggers_replace = [
    each.value.kubectl_command
  ]

  connection {
    type        = "ssh"
    host        = self.input.master_ip
    user        = self.input.master_user
    private_key = self.input.ssh_private_key
    timeout     = self.input.ssh_timeout
  }

  provisioner "remote-exec" {
    inline = [
      "set -e",
      "KUBECTL='/var/lib/rancher/rke2/bin/kubectl --kubeconfig /etc/rancher/rke2/rke2.yaml'",
      var.rancher_host_ip != "" ? "grep -q 'rancher.homelab.local' /etc/hosts || echo '${var.rancher_host_ip} rancher.homelab.local' >> /etc/hosts" : "echo 'No rancher_host_ip provided, skipping hosts entry'",
      "if sudo $KUBECTL get deployment cattle-cluster-agent -n cattle-system 2>/dev/null; then",
      "  echo 'Cluster ${each.key} already enrolled, skipping.'",
      "  exit 0",
      "fi",
      "echo 'Creating cattle-system namespace...'",
      "sudo $KUBECTL create namespace cattle-system --dry-run=client -o yaml | sudo $KUBECTL apply -f -",
      var.rancher_ca_cert != "" ? "echo 'Creating tls-ca secret...' && echo '${var.rancher_ca_cert}' | sudo $KUBECTL create secret generic tls-ca --from-file=cacerts.pem=/dev/stdin -n cattle-system --dry-run=client -o yaml | sudo $KUBECTL apply -f -" : "echo 'No CA cert provided, skipping tls-ca secret creation'",
      "echo 'Enrolling cluster ${each.key} into Rancher...'",
      "curl --insecure -sfL ${self.input.manifest_url} | sudo $KUBECTL apply -f -",
      "echo 'Enrollment command executed for ${each.key}'"
    ]
  }

  provisioner "remote-exec" {
    when = destroy
    inline = [
      "KUBECTL='/var/lib/rancher/rke2/bin/kubectl --kubeconfig /etc/rancher/rke2/rke2.yaml'",
      "if sudo $KUBECTL get namespace cattle-system 2>/dev/null; then",
      "  echo 'Unenrolling cluster ${each.key} from Rancher...'",
      "  curl --insecure -sfL ${self.input.manifest_url} | sudo $KUBECTL delete -f - || true",
      "  sudo $KUBECTL delete namespace cattle-system --ignore-not-found --timeout=60s || true",
      "  echo 'Cluster ${each.key} unenrolled successfully'",
      "else",
      "  echo 'cattle-system not found, nothing to clean up'",
      "fi",
      "echo 'Cleaning up Rancher webhooks...'",
      "sudo $KUBECTL delete validatingwebhookconfiguration rancher.cattle.io --ignore-not-found || true",
      "sudo $KUBECTL delete mutatingwebhookconfiguration rancher.cattle.io --ignore-not-found || true"
    ]
  }
}
