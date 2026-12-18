# keycloak-homelab

Workspace Terraform qui configure Keycloak (https://keycloak.homelab.local, cluster payload) :

| Fichier | Contenu |
|---------|---------|
| `terraform-client.tf` | Client de service `terraform` (realm master, rôle `admin`) utilisé par ce workspace |
| `realm.tf` | Realm `homelab` : français par défaut, protection anti-force brute, **OTP obligatoire** |
| `ldap.tf` | Fédération de l'OpenLDAP de standalone-1 **en lecture seule** + groupes `devops`, `middleware`, `usilo` |
| `outputs.tf` | Émetteur OIDC du realm, secret du client `terraform` |

Keycloak lui-même est déployé par Flux (catalog-gitops-fluxcd `infra/auth/keycloak*`,
payload-gitops-fluxcd `cluster-payload/platform/keycloak`).

---

## Bootstrap (premier apply)

Le client `terraform` n'existe pas encore : le premier apply se fait avec un compte admin
du realm master, via `admin-cli`.

1. Dans `.env` (racine du dépôt, ignoré par Git) :
   ```bash
   keycloak_admin_username=<compte admin du realm master>
   keycloak_admin_password=<son mot de passe>
   ```
2. Appliquer :
   ```bash
   make env=staging keycloak-homelab-init
   make env=staging keycloak-homelab-apply
   ```
3. Récupérer le secret du client et le mettre dans `.env`, puis **retirer** les deux lignes `keycloak_admin_*` :
   ```bash
   terraform -chdir=staging/keycloak-homelab output -raw terraform_client_secret
   # .env : keycloak_terraform_client_secret=<valeur>
   ```
4. Vérifier que Terraform passe bien par le client : `make env=staging keycloak-homelab-plan` → `No changes`.

Tant que `keycloak_admin_password` est renseigné, le provider se connecte avec ce compte
(mode bootstrap) ; sinon il utilise le client `terraform` (`client_credentials`), via
`keycloak_terraform_client_secret` (`providers.tf`).

> Keycloak ≥ 26.8.2 : le client doit avoir le scope `kc-admin-api` (audience de l'API
> d'administration), sinon l'API répond 401. Il est déclaré dans `terraform-client.tf`.

## Changer le secret du client `terraform`

En cas de fuite : recréer le client (nouvel identifiant, nouveau secret), en mode bootstrap.

```bash
# .env : remettre keycloak_admin_username / keycloak_admin_password
terraform -chdir=staging/keycloak-homelab apply -replace=keycloak_openid_client.terraform
terraform -chdir=staging/keycloak-homelab output -raw terraform_client_secret
# .env : nouveau keycloak_terraform_client_secret, puis retirer keycloak_admin_*
```

---

## MFA

`CONFIGURE_TOTP` est une action requise **par défaut** : chaque utilisateur du realm
`homelab`, y compris importé depuis LDAP à sa première connexion, doit enregistrer une
application OTP (Aegis, Google Authenticator…). Le flux `browser` demande ensuite le code
à chaque connexion.

## Annuaire

Lecture seule : mots de passe, comptes et groupes se gèrent dans OpenLDAP
(datacenter-openldap-playbooks). Keycloak importe les comptes à la première connexion et
resynchronise les modifications toutes les heures (complet toutes les 24 h).

## Prérequis Harbor (harbor-oidc.tf)

Le provider `goharbor/harbor` n'accepte pas de CA personnalisée : la machine qui lance
Terraform doit faire confiance à la CA du homelab (une seule fois, sous WSL/Ubuntu) :

```bash
sudo cp ../../../terragrunt_cluster_kubernetes/live/production/payload/rke2/homelab-ca.crt \
  /usr/local/share/ca-certificates/homelab-ca.crt
sudo update-ca-certificates
```
