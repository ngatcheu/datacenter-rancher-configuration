#!/usr/bin/env bash
# Applique dans Harbor le mot de passe admin rangé dans Vault (après terraform apply).
#   nouveau : version actuelle de kv/middleware/staging/clusterpayload/harbor/harbor-secret
#   ancien  : version précédente du même secret (celle d avant terraform apply)
# Aucun mot de passe n'est affiché. Prérequis : vault (VAULT_ADDR/VAULT_TOKEN), curl, jq.
set -euo pipefail

URL=${HARBOR_URL:-https://harbor.homelab.local}
CA=${CA:-$(dirname "$0")/../../../../terragrunt_cluster_kubernetes/live/production/payload/rke2/homelab-ca.crt}

P=kv/middleware/staging/clusterpayload/harbor/harbor-secret
V=$(vault kv metadata get -format=json "$P" | jq -r .data.current_version)
OLD=$(vault kv get -version=$((V - 1)) -field=harborAdminPassword "$P")
NEW=$(vault kv get -version="$V" -field=harborAdminPassword "$P")

code() { curl -s --cacert "$CA" -o /dev/null -w '%{http_code}' -u "admin:$1" "$URL/api/v2.0/users/current"; }

if [ "$(code "$NEW")" = 200 ]; then echo "Déjà appliqué : le nouveau mot de passe fonctionne."; exit 0; fi
[ "$(code "$OLD")" = 200 ] || { echo "ERREUR : l'ancien mot de passe est refusé, rien n'est modifié." >&2; exit 1; }

UID_ADMIN=$(curl -s --cacert "$CA" -u "admin:$OLD" "$URL/api/v2.0/users/current" | jq -r .user_id)
BODY=$(jq -nc --arg o "$OLD" --arg n "$NEW" '{old_password:$o, new_password:$n}')
HTTP=$(curl -s --cacert "$CA" -o /dev/null -w '%{http_code}' -u "admin:$OLD" -X PUT \
  -H 'Content-Type: application/json' --data @- "$URL/api/v2.0/users/$UID_ADMIN/password" <<<"$BODY")
[ "$HTTP" = 200 ] || { echo "ERREUR : Harbor a répondu $HTTP au changement de mot de passe." >&2; exit 1; }

echo "Nouveau mot de passe : $(code "$NEW") (attendu 200)"
echo "Ancien mot de passe  : $(code "$OLD") (attendu 401)"
