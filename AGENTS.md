# AGENTS.md - Homelab Provisioning

Terraform creates the Proxmox VMs, Ansible configures hosts, and ArgoCD deploys `kubernetes/` to a k3s cluster.

## Commands

Run Ansible and Terraform through the wrappers in `scripts/`. They resolve secrets from 1Password, so the plain commands fail or run without secrets.

```bash
ansible-galaxy install -r requirements.yml
scripts/ansible-playbook playbooks/<playbook>.yml -i inventory.ini [--limit <host>] [--check --diff]
scripts/terraform plan -var-file=prod.tfvars
```

## Secrets

Secret values live in 1Password. Reference them; never commit values.

- Ansible: add `op://` references to `group_vars/secrets.yml.tpl`. Reference items whose title contains a slash by UUID.
- Terraform: `scripts/terraform` reads the Proxmox login and SSH key.
- Kubernetes: external-secrets with the 1Password secret store.

## Hosts and VMs

`inventory.ini` groups hosts by role. VM names in Proxmox, guest hostnames and the Proxmox host a VM runs on do not always match, so use these tables to tell which machine is which.

| Host | Address | Role |
| --- | --- | --- |
| nuc1 | 192.168.5.10 | Proxmox |
| pve2 | 192.168.5.11 | Proxmox and NAS: ZFS pools `rpool` (NVMe mirror) and `tank` (raidz2), USB backup disk at `/backups` |
| gateway | 192.168.30.10 | Raspberry Pi: Zigbee and BLE to MQTT |

| VM | Proxmox host | Address | Guest hostname | Role |
| --- | --- | --- | --- | --- |
| 100 `home-assistant01` | nuc1 | 192.168.30.11 | `homeassistant01` | Home Assistant, Mosquitto, Traefik (Docker) |
| 101 `k3s-server-1` | pve2 | 192.168.10.40 | `k3s-server-nuc1-1` | k3s server: control plane and etcd |
| 102 `k3s-agent-1` | nuc1 | 192.168.10.41 | `k3s-agent-nuc1-1` | k3s agent |
| 105 `k3s-agent-pve2-1` | pve2 | 192.168.10.61 | `k3s-agent-pve2-1` | k3s agent with the GPU |
| 201 `media-windows` | pve2 | - | - | Windows media PC, usually stopped |

- SSH: `root` on Proxmox hosts, `provisioner` on VMs, `pi` on the gateway.
- VM disks on pve2 are raw files on Proxmox `local` storage (`/var/lib/vz` on `rpool/ROOT/pve-1`).
- The backup disk (`/backups` on pve2) sleeps between backups (`roles/backup_disk_sleep`). Before adding anything that reads disks, measure on pve2 that it stays asleep: `hd-idle` doesn't see SMART commands, so a tool that polls them keeps the disk awake.
- Proxmox hosts use the Proxmox firewall, not ufw. Restrict services there with systemd `IPAddressAllow` (`roles/systemd_ip_allowlist`).

| VLAN | Subnet | Purpose |
| --- | --- | --- |
| 5 | 192.168.5.0/24 | LAN: Proxmox hosts, NAS, network gear |
| 10 | 192.168.10.0/24 | Main, trusted: k3s nodes |
| 30 | 192.168.30.0/24 | IoT: Home Assistant, gateway |
| 40 | 192.168.40.0/24 | IoT untrusted |
| 50 | 192.168.50.0/24 | Media |

## Deploying

- Kubernetes: pushing to `main` deploys apps under `kubernetes/monitoring/` and `kubernetes/media/`: ArgoCD auto-syncs them with self-heal and pruning off, so a manual change in the cluster stays until the app's next sync, and deleting a manifest or app directory leaves its resources running until you delete them (`preserveResourcesOnDeletion`). Apps under `kubernetes/infra/` have no auto-sync: they deploy only when synced by hand. Check an app with `kubectl --context k3s-home -n argocd get application <app>`; force a refresh with `kubectl --context k3s-home -n argocd annotate application <app> argocd.argoproj.io/refresh=normal --overwrite`.
- Hosts and VMs: nothing deploys on push. Changes apply when you run the playbook or `scripts/terraform apply`.

## Kubernetes

- The default kubectl context is a work cluster. Pass `--context k3s-home` to every `kubectl` call. When its credentials have expired, run `playbooks/get-kubeconfig.yml` (writes `playbooks/tmp/k3s-kubeconfig`), or use `ssh provisioner@192.168.10.40 sudo k3s kubectl`.
- ArgoCD ApplicationSets (`kubernetes/infra/application-sets/`) turn every directory under `kubernetes/infra/`, `kubernetes/monitoring/` and `kubernetes/media/` into an app. `external-secrets` has its own ApplicationSet.
- Apps are Kustomize directories, some rendering Helm charts through `helmCharts`. Ingress is a Traefik `IngressRoute` with a cert-manager `Certificate`.
- Pin image and chart versions; Renovate updates them.

## Monitoring

Alloy scrapes everything and writes to VictoriaMetrics. Grafana dashboards are provisioned from the repository.

- Query metrics from outside the cluster through Grafana's datasource proxy: `https://grafana.lan.juusoleinonen.fi/api/datasources/uid/victoria-metrics/resources/api/v1/query`, with the service account token at `op://homelab/grafana-api/token`.
- Host exporters (`playbooks/setup-host-monitoring.yml`) accept connections only from the k3s nodes (`metrics_scrapers` in `group_vars/all/vars.yml`), so requests from a laptop are refused by design.
- A new monitored host needs its exporter in the playbook and a static target in `kubernetes/monitoring/alloy/alloy-config.yml`.
- A new dashboard needs its JSON under `kubernetes/monitoring/grafana/dashboards/<folder>/`, a `configMapGenerator` entry in `grafana/kustomization.yml`, and a volume and mount in `grafana/deployment.yml`. The mount's directory name becomes the Grafana folder.
- Provisioned dashboards are read-only in Grafana. Build changes as a draft in the `Drafts` folder through the API, commit the JSON, then delete the draft.

## Conventions

- Ansible: fully qualified module names (`ansible.builtin.file`), task names that start with a verb, role defaults in `defaults/main.yml`.
- Terraform: `terraform fmt`, and a `description` on every variable.
