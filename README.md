# Homelab Provisioning
[Available ansible playbooks](#available-playbooks) • [Terraform](#terraform) • [Home Assistant](#home-assistant) • [Network](./docs/network.md) • [Kubernetes Manifests](./kubernetes) 

This repository contains the ansible playbooks, terraform modules and kubernetes manifests to provision my home network environment. Secrets are read at runtime from the `homelab` vault in 1Password; nothing sensitive is committed.

## Quickstart

First install the tools needed

```bash
brew install --cask 1password/tap/1password-cli
brew install ansible
brew install terraform
brew install kubectl
```

```bash
export OP_ACCOUNT=my.1password.com
./scripts/terraform init
./scripts/terraform apply
ansible-galaxy install -r requirements.yml
./scripts/ansible-playbook -i inventory.ini playbooks/provision-homelab.yml
```

## Overview

- PFsense is managed by hand
- Unifi equipment is managed by hand
- Terraform spins up all VMs
- Ansible is used for provisioning those + other computers and bootstrapping the k3s cluster
- ArgoCD deploys everything under [./kubernetes](./kubernetes)

### Network

See the documentation [here](./docs/network.md)

### Hardware
- Intel NUC i3-8109U/16Gb RAM/480Gb running Proxmox
- AMD Ryzen 3700 NAS running Proxmox with 21Tb of usable space
- Raspberry Pi 3B running Raspberry Pi OS
- Netgate SG-3100 with Pfsense as router/firewall/dns/vpn
- Unifi access points and switches

## Home Assistant
The Home Assistant instance currently runs on a VM inside a proxmox in a intel nuc, with a friend mqtt gateway running on a old Raspberry Pi 3B.

The configurations can be found [roles/home_assistant](./roles/home_assistant/files/home_assistant_config). Most of the integrations are through MQTT whenever it's available. [Overview of connections](./docs/network.md#home-assistant) 

Sensor history is kept in [VictoriaMetrics](./kubernetes/monitoring/victoria-metrics) for five years. Alloy in the k3s cluster scrapes Home Assistant's Prometheus endpoint; metrics are prefixed with `homeassistant_`.

### Home Assistant VM

* [Traefik](./roles/traefik) as a reverse proxy
* [Mosquitto](./roles/mosquitto) as a MQTT broker
* [Home Assistant](./roles/home_assistant)

### Gateway computer
* [Zigbee2MQTT](./roles/zigbee2mqtt) with a Conbee II stick for various zigbee device communications
* [Ble2MQTT](./roles/ble2mqtt) Gateway (https://github.com/lordthorzonus/ble2mqtt-gateway) for BLE sensors

### Devices/Integrations in use

* Sensors
  * Xiaomi Aqara water and door/window sensors
  * Xiaomi Miio illuminance sensor
  * Netatmo weather station
  * Aeotec motion sensors
  * RuuviTags
  * MiFlora Flower Care sensors
* Energy
  * Shelly plug S for monitoring energy usage and remote control of some devices
  * [Home Assistant Glow](https://github.com/klaasnicolaas/home-assistant-glow) for energy monitoring
* Lights
  * Philips hue lamps for everything inside
  * Ledvance smart+ outdoor plug for Balcony lights
* Google
  * Nest hub as a command center, tts target and voice assistant
* Media
  * Samsung Q8 Smart TV
  * Denon X3400H AVR network receiver
* Vacuum
  * Roborock S7


## Terraform

Proxmox API credentials come from the `homelab` vault (`proxmox/terraform` item) and
the SSH key from the `Private` vault (`id_rsa`). `scripts/terraform` materializes the
key into a temporary file, exports the `TF_VAR_*` values, and then runs Terraform.

```bash
export OP_ACCOUNT=my.1password.com
./scripts/terraform init
./scripts/terraform plan
./scripts/terraform apply
```

## Ansible

Ansible secrets are declared as `op://` references in `group_vars/secrets.yml.tpl` and
resolved at run time. Always use the wrapper instead of `ansible-playbook`:

```bash
./scripts/ansible-playbook -i inventory.ini playbooks/your-playbook.yml
```

The wrapper runs `op inject` once, passes the result to Ansible as extra vars, and
deletes the temporary file on exit. It uses `OP_SERVICE_ACCOUNT_TOKEN` when set,
otherwise the 1Password desktop app with `OP_ACCOUNT=my.1password.com`.

To change a secret, edit the item in 1Password. To add a new one, add a line to
`group_vars/secrets.yml.tpl` and use the variable name in `group_vars` or a template.

The inventory.ini is updated manually for now. So run first the terraform if you are provisioning new servers and modify inventory.ini after that. 

### Running

First remember to 

```bash
ansible-galaxy install -r requirements.yml
```

```bash
ansible-playbook playbooks/your-playbook.yml -i inventory.ini
```

Available playbooks are in [./playbooks](./playbooks)

## Kubernetes

### Bootstrapping a new cluster

- Use [terraform](#running) to spin up the k3s nodes.
- Run `ansible-playbook playbooks/bootstrap-k3s-cluster.yml -i inventory.ini` for boostrapping the cluster
- ArgoCD will deploy the rest
