# datacenter-rancher-configuration

Configuration Rancher via Terraform — bootstrap, configuration LDAP/settings, enrôlement des clusters, projets/namespaces.

## Structure

```
staging/
  rancher-bootstrap/                       # Étape 1 : init mot de passe admin + token API
  rancher-configuration/                   # Étape 2 : LDAP, settings, global role bindings, clusters
  rancher-enrollment/                      # Étape 3 : enrôlement des clusters downstream
  rancher-project-namespace-configuration/ # Étape 4 : projets et namespaces
  ctain-workspace-configuration/           # Étape 5 : workspaces ctain
  vault-homelab/                           # Configuration Vault (JWT auth, policies)
__modules/
  rancher-configuration/
  rancher-enrollment/
  rancher-project-namespace-configuration/
  retrieve-publics-keys/
  ctain-vault-access/
```

---

## Prérequis

- Terraform >= 1.14
- Rancher déployé et accessible sur `https://rancher.homelab.local`
- OpenLDAP opérationnel avec les groupes et utilisateurs créés (voir section LDAP)
- Accès kubectl vers les clusters à enrôler

---

## Secrets (.env)

Les secrets sont chargés depuis `.env` à la racine du projet :

```bash
# .env
env=staging
ldap_service_account_password=<mot-de-passe-admin-openldap>
SSH_KEY=/home/<user>/.ssh/id_rsa
vault_root_token=<vault-root-token>
api_server_url_override_clusterrancher=https://<ip>:6443
api_server_token_override_clusterrancher=<token-rke2>
```

Les credentials Rancher (bootstrap password, admin password) sont dans `terraform.tfvars` de chaque workspace — **ne pas commiter**.

---

## Workflow initial (premier déploiement)

### Étape 1 — Bootstrap

Crée le token API Rancher à partir du mot de passe initial :

```bash
# Créer staging/rancher-bootstrap/terraform.tfvars
cat > staging/rancher-bootstrap/terraform.tfvars <<EOF
rancher_bootstrap_password = "<mot-de-passe-initial-helm-chart>"
rancher_admin_password     = "<nouveau-mot-de-passe-admin>"
EOF

make env=staging rancher-bootstrap-apply
```

> Le token est stocké dans le tfstate et transmis automatiquement aux étapes suivantes via `terraform_remote_state`.

### Étape 2 — Configuration Rancher

Configure LDAP, feature flags, global settings et crée les clusters dans Rancher :

```bash
make env=staging rancher-configuration-apply
```

Ce que ça fait :
- Active l'authentification OpenLDAP (`192.168.1.231:389`)
- Crée les global role bindings LDAP
- Déploie les feature flags
- Crée l'emplacement `clusterpayload` dans Rancher

### Étape 3 — Enrôlement des clusters

Enrôle cluster-payload dans Rancher en appliquant le manifest d'import :

```bash
# Via kubectl directement (contexte cluster-payload)
curl --insecure -sfL $(terraform -chdir=staging/rancher-configuration output -json | \
  python3 -c "import sys,json; print(json.load(sys.stdin)['cluster_registration_commands']['value']['clusterpayload']['kubectl_command'].split('| ')[0].strip())") \
  | kubectl apply -f -

# Ou via le workspace Terraform (nécessite une clé SSH vers le master)
make env=staging rancher-enrollment-apply
```

Vérifie que l'agent démarre :

```bash
kubectl get pods -n cattle-system
```

### Étape 4 — Projets et namespaces

```bash
make env=staging rancher-project-namespace-configuration-apply
```

---

## LDAP

### Base DN et OUs

| Élément | Valeur |
|---------|--------|
| Base DN | `dc=homelab,dc=local` |
| Admin DN | `cn=admin,dc=homelab,dc=local` |
| Users OU | `ou=users,dc=homelab,dc=local` |
| Groups OU | `ou=groups,dc=homelab,dc=local` |

### Groupes Rancher

| Groupe | Role Rancher |
|--------|-------------|
| `devops` | admin global |
| `middleware` | admin global |
| `usilo` | user |

### Créer un utilisateur LDAP

```bash
LDAP_PASS=$(kubectl get secret -n openldap openldap-secret \
  -o jsonpath='{.data.admin-password}' | base64 -d)

cat <<EOF | kubectl exec -i -n openldap deploy/openldap-ldap-stack-openldap -- \
  ldapadd -x -H ldap://localhost:389 -D "cn=admin,dc=homelab,dc=local" -w "$LDAP_PASS"
dn: uid=jdoe,ou=users,dc=homelab,dc=local
objectClass: inetOrgPerson
uid: jdoe
cn: John Doe
sn: Doe
mail: jdoe@homelab.local
userPassword: <password>
EOF
```

### Ajouter un utilisateur à un groupe

```bash
LDAP_PASS=$(kubectl get secret -n openldap openldap-secret \
  -o jsonpath='{.data.admin-password}' | base64 -d)

cat <<EOF | kubectl exec -i -n openldap deploy/openldap-ldap-stack-openldap -- \
  ldapmodify -x -H ldap://localhost:389 -D "cn=admin,dc=homelab,dc=local" -w "$LDAP_PASS"
dn: cn=devops,ou=groups,dc=homelab,dc=local
changetype: modify
add: member
member: uid=jdoe,ou=users,dc=homelab,dc=local
EOF
```

---

## Workflow redeploiement (Rancher réinstallé)

Si Rancher est réinstallé from scratch :

```bash
# Nettoyer les anciens états
make env=staging rancher-enrollment-destroy
make env=staging rancher-configuration-destroy

# Recréer le terraform.tfvars bootstrap avec le nouveau mot de passe initial
# puis relancer dans l'ordre
make env=staging rancher-bootstrap-apply
make env=staging rancher-configuration-apply
make env=staging rancher-enrollment-apply
make env=staging rancher-project-namespace-configuration-apply
```

---

## Commandes disponibles

| Cible | Description |
|-------|-------------|
| `make env=staging rancher-bootstrap-apply` | Init mot de passe admin + génère token API |
| `make env=staging rancher-configuration-apply` | LDAP, settings, clusters, role bindings |
| `make env=staging rancher-enrollment-apply` | Enrôle les clusters downstream |
| `make env=staging rancher-project-namespace-configuration-apply` | Crée projets et namespaces |
| `make env=staging vault-homelab-apply` | Configure Vault (JWT auth, policies, secrets KV) |

La clé SSH peut être surchargée pour l'enrollment :

```bash
make env=staging rancher-enrollment-apply SSH_KEY=~/.ssh/autre_cle
```

---

## Vault — État de la configuration (staging)

### Engines activés

| Mount | Type | Usage |
|-------|------|-------|
| `kv/` | KV v2 | Secrets applicatifs |
| `vault-secret-operator-transit/` | Transit | Chiffrement cache VSO |

### JWT Auth backends

| Backend | Cluster | Usage |
|---------|---------|-------|
| `clusterpayload` | cluster-payload | Auth ServiceAccounts Kubernetes via JWT |

### Squads et namespaces configurés

| Squad | Namespaces K8s | Role JWT |
|-------|---------------|----------|
| `warap` | `warap` | `jwt-clusterpayload-warap-staging-warap` |
| `devsecops` | `devsecops` | `jwt-clusterpayload-devsecops-staging-devsecops` |
| `middleware` | `openldap`, `phpipam`, `harbor`, `adminer` | `jwt-clusterpayload-middleware-staging-<namespace>` |

### Secrets stockés

| Path KV | Clés |
|---------|------|
| `kv/warap/staging/clusterpayload/warap/warap-db-secret` | `username`, `password` |
| `kv/middleware/staging/clusterpayload/openldap/openldap-secret` | `admin-password`, `config-password` |
| `kv/middleware/staging/clusterpayload/phpipam/phpipam-secret` | `database-password` |
| `kv/middleware/staging/clusterpayload/harbor/harbor-secret` | `harborAdminPassword`, `secretKey` |
| `kv/middleware/staging/clusterpayload/adminer/adminer-basic-auth` | `auth` |

### Ajouter un secret

**Via Terraform** — ajouter dans `staging/vault-homelab/secrets.tf` + valeur dans `secrets.auto.tfvars` puis `make vault-homelab-apply env=staging`.

**Via kubectl exec** :
```bash
VAULT_TOKEN=$(grep vault_root_token .env | cut -d= -f2 | tr -d '\r')
kubectl exec -n vault vault-0 -- sh -c "
  export VAULT_ADDR=http://127.0.0.1:8200
  export VAULT_TOKEN=$VAULT_TOKEN
  vault kv put kv/<squad>/staging/clusterpayload/<namespace>/<secret-name> \
    key=value
"
```

> Voir `staging/vault-homelab/README.md` pour le guide complet.
