variable "git_groups_cluster_access" {
  description = "Mapping of GitLab groups to the clusters they should have access to in break-the-glass scenario"
  type        = map(list(string))
}

variable "env" {
  type        = string
  description = "Environnement"

  validation {
    condition     = contains(["staging", "production"], var.env)
    error_message = "env must be either 'staging' or 'production'."
  }
}

variable "rancher_cluster_ids" {
  type = map(object({
    cluster_id = string
  }))
  description = "Map of cluster names to their Rancher cluster IDs"
}