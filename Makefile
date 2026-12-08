ifeq ($(wildcard .env),)
$(error Missing .env; create it from .env.example with: cp .env.example .env)
endif

include .env

export PROJECT_ROOT ARTIFACTS_DIR CONFIGS_DIR SSH_PUBLIC_KEY_DIR SSH_PRIVATE_KEY_DIR
export ROUTEROS_VERSION ROUTEROS_VDI_FILENAME ROUTEROS_VDI_PATH ROUTEROS_BOX_NAME ROUTEROS_BOX_FILE
export VBOX_ROOT_GROUP VM_ROUTERS_GROUP VM_TEMPLATES_GROUP VBOXMANAGE_BIN
export DEBIAN_VERSION DEBIAN_ISO DEBIAN_URL
export PROXMOX_VERSION PROXMOX_ISO PROXMOX_URL PROXMOX_SHA256
export TEMPLATE_SERVER TEMPLATE_DESKTOP
export DELEGACION RED_DELEGACION
BASH_DIR := $(PROJECT_ROOT)/infrastructure/bash
BOOTSTRAP_DIR := $(PROJECT_ROOT)/automation/scripts/bootstrap

.PHONY: help deploy-routers delete-routers reset-routers reset_routers ssh-keys routeros-box

help:
	@printf '%s\n' \
	  'Targets:' \
	  '  deploy-routers  Create and configure the router VMs' \
	  '  delete-routers  Delete the router VM group' \
	  '  reset-routers   Delete and redeploy the router VMs' \
	  '  ssh-keys        Generate the project SSH keys' \
	  '  routeros-box    Build the RouterOS Vagrant box'

deploy-routers:
	"$(BASH_DIR)/deploy_routers.sh"

delete-routers:
	"$(BASH_DIR)/del_vbox_group.sh" --routers

reset-routers:
	"$(BASH_DIR)/del_vbox_group.sh" --routers
	"$(BASH_DIR)/deploy_routers.sh"

# Keep the original target name available for existing callers.
reset_routers: reset-routers

ssh-keys:
	"$(BOOTSTRAP_DIR)/create_ssh_keys.sh"

routeros-box:
	"$(BOOTSTRAP_DIR)/create_mikrotik_box.sh"
.PHONY: check-versions

check-versions:
	@echo "Debian: $(DEBIAN_VERSION)"
	@echo "ISO Debian: $(DEBIAN_ISO)"
	@echo "URL Debian: $(DEBIAN_URL)"
	@echo "Proxmox: $(PROXMOX_VERSION)"
	@echo "ISO Proxmox: $(PROXMOX_ISO)"
	@echo "URL Proxmox: $(PROXMOX_URL)"
	@echo "Delegacion: $(DELEGACION)"

# Descargar las ISO de Debian y Proxmox
.PHONY: download-isos

download-isos:
	"$(BASH_DIR)/download_isos.sh"

.PHONY: create_templates

create_templates: download-isos
	"$(BASH_DIR)/create_templates.sh"

.PHONY: deploy_equipment

deploy_equipment: create_templates
	"$(BASH_DIR)/deploy_equipment.sh"
	"$(BASH_DIR)/configure_equipment.sh"
	"$(BASH_DIR)/deploy_proxmox.sh"

.PHONY: deploy_dhcp
deploy_dhcp:
	cd infrastructure/terraform/proxmox && terraform init -input=false
	cd infrastructure/terraform/proxmox && terraform plan -var-file=terraform.local.tfvars
	cd infrastructure/terraform/proxmox && terraform apply -auto-approve -var-file=terraform.local.tfvars
	cd automation/ansible && ANSIBLE_HOST_KEY_CHECKING=False ansible-playbook -i inventories/dhcp.yml -i inventories/dhcp_routers.yml playbooks/configure_dhcp_dns.yml

.PHONY: deploy_dns
deploy_dns:
	cd infrastructure/terraform/proxmox && terraform init -input=false
	cd infrastructure/terraform/proxmox && terraform plan -var-file=terraform.local.tfvars
	cd infrastructure/terraform/proxmox && terraform apply -auto-approve -var-file=terraform.local.tfvars
	cd automation/ansible && ANSIBLE_HOST_KEY_CHECKING=False ansible-playbook -i inventories/dhcp.yml -i inventories/proxmox_lxc.yml -l dhcp01 playbooks/configure_dhcp_dns.yml
	cd automation/ansible && ANSIBLE_HOST_KEY_CHECKING=False ansible-playbook -i inventories/dhcp.yml -i inventories/proxmox_lxc.yml playbooks/configure_bind_dns.yml
