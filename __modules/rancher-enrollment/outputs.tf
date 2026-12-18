output "enrolled_clusters" {
  description = "Liste des noms de clusters enrôlés par ce module"
  value       = [for k, v in terraform_data.enroll_cluster : k]
}

output "enrollment_status" {
  description = "Statut d'enrollment par cluster"
  value = {
    for k, v in terraform_data.enroll_cluster : k => {
      id        = v.id
      master_ip = var.clusters_to_enroll[k].master_ip
      status    = "enrolled"
    }
  }
}
