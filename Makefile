ifneq (,$(wildcard ./.env))
	include .env
	export
endif
SHELL := /bin/bash

.PHONY: all

export TF_VAR_ldap_service_account_password := ${ldap_service_account_password}
export TF_VAR_ldap_service_account_username := ${ldap_service_account_username}
export TF_VAR_ldap_service_account_username_dn := ${ldap_service_account_username_dn}
export TF_VAR_gitlab_access_token := ${gitlab_access_token}
export TF_VAR_vault_root_token := ${vault_root_token}
# keycloak-homelab : admin_* au bootstrap seulement, puis client_secret (README du workspace).
export TF_VAR_keycloak_admin_username := ${keycloak_admin_username}
export TF_VAR_keycloak_admin_password := ${keycloak_admin_password}
export TF_VAR_keycloak_client_secret := ${keycloak_terraform_client_secret}
export TF_VAR_api_server_url_overrides := {"clusterrancher":"${api_server_url_override_clusterrancher}"}
export TF_VAR_api_server_token_overrides := {"clusterrancher":"${api_server_token_override_clusterrancher}"}

SSH_KEY ?= $(HOME)/.ssh/id_rsa

all:
	@echo "Choose an option: make check, <workspace>-init, <workspace>-validate, <workspace>-plan, <workspace>-apply, <workspace>-destroy"
	@echo "Available workspaces: infrastructure, middleware, application, scheduler"

check:
	terraform -chdir=. fmt -check -recursive -write=false
	tflint --format compact  --recursive --call-module-type=none --config $$PWD/.tflint.hcl
	checkov --no-cert-verify --download-external-modules=false -d .

rancher-bootstrap-init:
	terraform -chdir=${env}/rancher-bootstrap init

rancher-bootstrap-plan:
	terraform -chdir=${env}/rancher-bootstrap plan

rancher-bootstrap-apply:
	terraform -chdir=${env}/rancher-bootstrap apply

rancher-bootstrap-destroy:
	terraform -chdir=${env}/rancher-bootstrap destroy

rancher-configuration-init:
	terraform -chdir=${env}/rancher-configuration init

rancher-configuration-validate:
	terraform -chdir=${env}/rancher-configuration validate

rancher-configuration-plan:
	terraform -chdir=${env}/rancher-configuration plan

rancher-configuration-apply:
	terraform -chdir=${env}/rancher-configuration apply

rancher-configuration-destroy:
	terraform -chdir=${env}/rancher-configuration destroy

rancher-project-namespace-configuration-init:
	terraform -chdir=${env}/rancher-project-namespace-configuration init

rancher-project-namespace-configuration-validate:
	terraform -chdir=${env}/rancher-project-namespace-configuration validate

rancher-project-namespace-configuration-plan:
	terraform -chdir=${env}/rancher-project-namespace-configuration plan

rancher-project-namespace-configuration-apply:
	terraform -chdir=${env}/rancher-project-namespace-configuration apply

rancher-project-namespace-configuration-destroy:
	terraform -chdir=${env}/rancher-project-namespace-configuration destroy

ctain-workspace-configuration-init:
	terraform -chdir=${env}/ctain-workspace-configuration init

ctain-workspace-configuration-validate:
	terraform -chdir=${env}/ctain-workspace-configuration validate

ctain-workspace-configuration-plan:
	terraform -chdir=${env}/ctain-workspace-configuration plan

ctain-workspace-configuration-apply:
	terraform -chdir=${env}/ctain-workspace-configuration apply

ctain-workspace-configuration-destroy:
	terraform -chdir=${env}/ctain-workspace-configuration destroy

rancher-enrollment-kubeconfig:
	$(eval TOKEN := $(shell terraform -chdir=${env}/rancher-bootstrap output -raw rancher_token))
	@curl -sk -H "Authorization: Bearer $(TOKEN)" \
	  -X POST https://rancher.homelab.local/v3/clusters/local?action=generateKubeconfig \
	  | python3 -c "import sys,json; print(json.load(sys.stdin)['config'])" \
	  > ${env}/rancher-enrollment/kubeconfig-local.yaml
	@echo "kubeconfig-local.yaml generated"

rancher-enrollment-init:
	terraform -chdir=${env}/rancher-enrollment init

rancher-enrollment-validate:
	terraform -chdir=${env}/rancher-enrollment validate

rancher-enrollment-plan:
	@printf 'ssh_private_key = <<-EOT\n%s\nEOT\n' "$$(cat $(SSH_KEY))" > ${env}/rancher-enrollment/secrets.auto.tfvars
	terraform -chdir=${env}/rancher-enrollment plan
	@rm -f ${env}/rancher-enrollment/secrets.auto.tfvars

rancher-enrollment-apply:
	@printf 'ssh_private_key = <<-EOT\n%s\nEOT\n' "$$(cat $(SSH_KEY))" > ${env}/rancher-enrollment/secrets.auto.tfvars
	terraform -chdir=${env}/rancher-enrollment apply
	@rm -f ${env}/rancher-enrollment/secrets.auto.tfvars

rancher-enrollment-destroy:
	@printf 'ssh_private_key = <<-EOT\n%s\nEOT\n' "$$(cat $(SSH_KEY))" > ${env}/rancher-enrollment/secrets.auto.tfvars
	terraform -chdir=${env}/rancher-enrollment destroy
	@rm -f ${env}/rancher-enrollment/secrets.auto.tfvars

vault-hcp-init:
	terraform -chdir=${env}/vault-hcp init 

vault-hcp-validate:
	terraform -chdir=${env}/vault-hcp validate

vault-hcp-plan:
	terraform -chdir=${env}/vault-hcp plan

vault-hcp-apply:
	terraform -chdir=${env}/vault-hcp apply

vault-hcp-destroy:
	terraform -chdir=${env}/vault-hcp destroy

vault-homelab-init:
	terraform -chdir=${env}/vault-homelab init

vault-homelab-validate:
	terraform -chdir=${env}/vault-homelab validate

vault-homelab-plan:
	terraform -chdir=${env}/vault-homelab plan

vault-homelab-apply:
	terraform -chdir=${env}/vault-homelab apply

vault-homelab-destroy:
	terraform -chdir=${env}/vault-homelab destroy

keycloak-homelab-init:
	terraform -chdir=${env}/keycloak-homelab init

keycloak-homelab-validate:
	terraform -chdir=${env}/keycloak-homelab validate

keycloak-homelab-plan:
	terraform -chdir=${env}/keycloak-homelab plan

keycloak-homelab-apply:
	terraform -chdir=${env}/keycloak-homelab apply

keycloak-homelab-destroy:
	terraform -chdir=${env}/keycloak-homelab destroy

