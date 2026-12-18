module "rancher_enrollment" {
  source = "../../__modules/rancher-enrollment"

  ssh_private_key = var.ssh_private_key
  rancher_ca_cert = data.rancher2_setting.cacerts.value != "" ? data.rancher2_setting.cacerts.value : ""
  rancher_host_ip = var.rancher_host_ip

  clusters_to_enroll = {
    for cluster_name, cluster in data.terraform_remote_state.rancher_configuration.outputs.cluster_registration_commands :
    cluster_name => {
      kubectl_command = cluster.kubectl_command
      manifest_url    = cluster.manifest_url
      master_ip       = cluster.master_ip
      master_user     = cluster.master_user
    }
    if cluster.master_ip != "" && cluster.master_ip != "local"
  }
}

