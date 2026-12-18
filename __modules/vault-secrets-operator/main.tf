# Manages the transit secrets engine for the VSO client cache
resource "vault_mount" "transit" {

  path        = "vault-secret-operator-transit"
  type        = "transit"
  description = "Transit engine for VSO client cache encryption"
}

# Creates the encryption key the operator will use
resource "vault_transit_secret_backend_key" "vso_key" {

  backend = vault_mount.transit.path
  name    = "vso-client-cache"
}

# Defines the policy for the VSO to access the transit key
resource "vault_policy" "vso_client_cache" {

  name   = "vso-client-cache-policy"
  policy = <<EOT
path "${vault_mount.transit.path}/encrypt/${vault_transit_secret_backend_key.vso_key.name}" {
  capabilities = ["update"]
}
path "${vault_mount.transit.path}/decrypt/${vault_transit_secret_backend_key.vso_key.name}" {
  capabilities = ["update"]
}
EOT
}
