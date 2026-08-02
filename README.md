<h1 align="center">NetBox HA Ansible Deployment Kit</h1>

<p align="center">
  <strong>Enterprise-style, three-node full-HA automation for NetBox with Patroni PostgreSQL, Redis Sentinel, active/active NetBox application nodes, Nginx, Apache, Caddy, HAProxy-only, Traefik, Envoy, external web handling, VIP failover, platform discovery, backup, diagnostics, and hardened defaults.</strong>
</p>

<p align="center">
  <img alt="license 0BSD" src="https://img.shields.io/badge/license-0BSD-8bd450" />
  <img alt="ansible core" src="https://img.shields.io/badge/ansible-core%202.15%2B-ee6d4a" />
  <img alt="netbox" src="https://img.shields.io/badge/netbox-4.x%20adjustable-009bd8" />
  <img alt="postgresql" src="https://img.shields.io/badge/postgresql-14%2B%20adjustable-336791" />
  <img alt="redis" src="https://img.shields.io/badge/redis-4%2B%20adjustable-d82c20" />
  <img alt="python" src="https://img.shields.io/badge/python-3.12%20default-3776ab" />
  <img alt="linux" src="https://img.shields.io/badge/linux-Ubuntu%20%7C%20Debian%20%7C%20RHEL%20%7C%20Alma%20%7C%20Rocky%20%7C%20Oracle%20%7C%20Gentoo%20%7C%20Mint%20%7C%20Fedora%20%7C%20CentOS%20%7C%20openSUSE%20%7C%20Arch%20%7C%20Manjaro-2aa876" />
  <img alt="bsd" src="https://img.shields.io/badge/bsd-FreeBSD%20%7C%20OpenBSD%20%7C%20NetBSD-7a4dd8" />
  <img alt="web" src="https://img.shields.io/badge/web-Nginx%20%7C%20Apache%20%7C%20Caddy%20%7C%20HAProxy%20%7C%20Traefik%20%7C%20Envoy%20%7C%20external-7157c8" />
</p>

<p align="center">
  <a href="#quick-start">Quick Start</a> •
  <a href="#what-this-solves">What this solves</a> •
  <a href="#ha-topology">HA Topology</a> •
  <a href="#supported-platforms">Supported Platforms</a> •
  <a href="#customization-model">Customization</a> •
  <a href="#virtualization-and-hypervisor-detection">Virtualization Detection</a> •
  <a href="docs/RUNBOOK.md">Runbook</a> •
  <a href="docs/VARIABLES.md">Variables</a> •
  <a href="docs/BACKUP.md">Backup</a> •
  <a href="docs/SECURITY.md">Hardening</a>
</p>

---

## README Languages

The English README is canonical. Translation PRs are welcome; keep variable names and commands unchanged.

| Language | Status |
|---|---|
| [English](README.md) | Canonical |
| [Türkçe](README.tr.md) | 100% completed |

---

## What this solves

This repository is a GitHub-ready Ansible project for deploying a **three-node, highly available NetBox cluster** without forcing a single operating-system family, a single web server, or a single version policy.

It provides:

- **Active/active NetBox application nodes** behind HAProxy and a floating VIP.
- **PostgreSQL HA** using Patroni and an etcd-backed distributed configuration store.
- **Redis HA** using Redis replication plus Sentinel, with NetBox configured for Sentinel awareness.
- **Nginx, Apache, Caddy, HAProxy-only, Traefik, Envoy, or external web handling** for Gunicorn access.
- **Adjustable versions** for NetBox, Python, PostgreSQL, Redis, and package names.
- **Proxmox VE / VMware ESXi / VMware guest / generic VM / bare-metal detection** with per-host JSON reports.
- **Hardening hooks** for TLS, service sandboxing, headers, firewall, SELinux/AppArmor notes, and secret management.
- **Backup, restore, diagnostics, and health-check scripts** installed by Ansible.
- **Inventory and runbooks** for greenfield deploys, upgrades, node replacement, failover tests, and support bundles.

> This is an open-source automation kit for self-managed NetBox. It is not NetBox Enterprise and is not affiliated with NetBox Labs. Review and test it in a staging environment before production use.

---

## HA Topology

Default mode is a compact three-node topology. Every node can run the NetBox app, PostgreSQL/Patroni, Redis/Sentinel, HAProxy, and the selected web server. You can also split roles using inventory groups.

```text
                         users / API clients
                                │
                                ▼
                      ┌───────────────────────┐
                      │ Floating VIP / DNS    │
                      │ 10.10.10.10 / netbox  │
                      └──────────┬────────────┘
                                 │
                   keepalived / CARP / external LB
                                 │
             ┌───────────────────┼───────────────────┐
             ▼                   ▼                   ▼
      ┌─────────────┐     ┌─────────────┐     ┌─────────────┐
      │ nb-ha-1     │     │ nb-ha-2     │     │ nb-ha-3     │
      │ HAProxy     │     │ HAProxy     │     │ HAProxy     │
      │ Web proxy   │     │ Web proxy   │     │ Web proxy   │
      │ Gunicorn    │     │ Gunicorn    │     │ Gunicorn    │
      │ NetBox RQ   │     │ NetBox RQ   │     │ NetBox RQ   │
      │ Patroni/PG  │◄───►│ Patroni/PG  │◄───►│ Patroni/PG  │
      │ Redis/Sent. │◄───►│ Redis/Sent. │◄───►│ Redis/Sent. │
      │ etcd        │◄───►│ etcd        │◄───►│ etcd        │
      └─────────────┘     └─────────────┘     └─────────────┘
```

Default data path:

```text
HTTPS :443  → HAProxy frontend → Web proxy :8080 → Gunicorn :8001 → NetBox
DB    :6432 → local HAProxy     → Patroni primary PostgreSQL :5432
Redis        NetBox Sentinel config → Redis Sentinel :26379 → active Redis master :6379
```

### Deployment modes

| Mode | Variable | Use when |
|---|---|---|
| Compact full HA | `netbox_topology_mode: compact_3_node` | Three equivalent nodes; simplest HA design. |
| Split roles | inventory groups | Separate app, DB, Redis, and LB tiers. |
| External PostgreSQL | `netbox_postgres_mode: external` | You already operate managed PostgreSQL/Patroni. |
| External Redis | `netbox_redis_mode: external` | You already operate Redis/Sentinel. |
| External load balancer | `netbox_lb_mode: external` | F5, AVI, NLB, HAProxy pair, or cloud LB owns the VIP. |

### Web engine modes

| Engine | Variable | Static/media behavior |
|---|---|---|
| Nginx | `netbox_web_engine: nginx` | Serves `/static/` and `/media/` locally. |
| Apache | `netbox_web_engine: apache` | Serves `/static/` and `/media/` locally. |
| Caddy | `netbox_web_engine: caddy` | Serves `/static/` and `/media/` locally. |
| HAProxy-only | `netbox_web_engine: haproxy` | Proxies directly to Gunicorn; requires a reachable `netbox_gunicorn_bind` and external static/media handling. |
| Traefik | `netbox_web_engine: traefik` | Proxies to Gunicorn; use external static/media handling. |
| Envoy | `netbox_web_engine: envoy` | Proxies to Gunicorn; use external static/media handling. |
| External | `netbox_web_engine: external` | Ansible does not configure a node-local web proxy. |

---

## Supported Platforms

The project includes OS-family mappings and override hooks for the requested distributions.

| Family | Distributions | Package manager | Service manager | Support tier |
|---|---|---:|---:|---:|
| Debian | Ubuntu, Debian, Linux Mint | apt | systemd | Tier 1 |
| Red Hat | RHEL, AlmaLinux, Rocky Linux, Oracle Linux, Fedora, CentOS, CentOS Stream | dnf/yum | systemd | Tier 1 |
| SUSE | openSUSE Leap/Tumbleweed | zypper | systemd | Tier 2 |
| Arch | Arch Linux, Manjaro | pacman | systemd | Tier 2 |
| Gentoo | Gentoo | emerge | OpenRC/systemd | Tier 2 |
| BSD | FreeBSD, OpenBSD, NetBSD | pkg/pkg_add/pkgin | rc.d | Tier 3 |

Tier notes:

- **Tier 1** has first-class package variables and systemd templates.
- **Tier 2** has package variables and service-manager support, but your repository/package choices may need overrides.
- **Tier 3** includes playbook branches, rc.d templates, and CARP notes. NetBox upstream deployment patterns are Linux-first, so BSD should be staged and validated carefully.

All package lists are overrideable via `netbox_package_overrides`, `netbox_extra_packages`, and per-host/group variables.

---

## Quick Start

### 1. Install controller dependencies

```bash
python3 -m venv .venv
. .venv/bin/activate
pip install --upgrade pip
pip install ansible-core ansible-lint yamllint passlib netaddr
ansible-galaxy collection install -r requirements.yml
```

### 2. Copy the inventory and vault example

```bash
cp inventory/example/hosts.yml inventory/prod.yml
cp group_vars/vault.example.yml group_vars/vault.yml
./scripts/generate-secrets.sh --write group_vars/vault.yml
```

Encrypt secrets before committing anything sensitive:

```bash
ansible-vault encrypt group_vars/vault.yml
```

### 3. Edit inventory

Set each node address, the VIP, DNS name, interface, and access user.

```yaml
all:
  vars:
    ansible_user: ansible
    ansible_become: true
  children:
    netbox_cluster:
      hosts:
        nb-ha-1:
          ansible_host: 10.10.10.11
          netbox_node_ip: 10.10.10.11
          netbox_node_priority: 110
        nb-ha-2:
          ansible_host: 10.10.10.12
          netbox_node_ip: 10.10.10.12
          netbox_node_priority: 100
        nb-ha-3:
          ansible_host: 10.10.10.13
          netbox_node_ip: 10.10.10.13
          netbox_node_priority: 90
```

### 4. Adjust deployment variables

Edit `group_vars/all.yml` or add environment-specific files.

```yaml
netbox_domain: netbox.example.com
netbox_vip: 10.10.10.10
netbox_web_engine: nginx              # nginx, apache, caddy, haproxy, traefik, envoy, or external
netbox_version: "4.5.9"               # adjustable
netbox_python_version: "3.12"         # adjustable or auto
postgresql_version: "auto"            # auto uses distro stable package
redis_version: "auto"                 # auto uses distro stable package
netbox_postgres_mode: patroni          # patroni or external
netbox_redis_mode: sentinel            # sentinel or external
netbox_lb_mode: haproxy_keepalived     # haproxy_keepalived, haproxy_only, external
```

### 5. Detect platform and hypervisor facts

```bash
ansible-playbook -i inventory/prod.yml playbooks/detect-platform.yml --ask-vault-pass
```

Reports are written to `reports/platform/<host>.json`.

### 6. Deploy

```bash
ansible-playbook -i inventory/prod.yml playbooks/deploy.yml --ask-vault-pass
```

### 7. Validate

```bash
ansible-playbook -i inventory/prod.yml playbooks/health.yml --ask-vault-pass
curl -k https://netbox.example.com/api/status/
```

---

## Customization model

All major components have explicit variables and safe defaults.

| Component | Default | Adjustable variables |
|---|---|---|
| NetBox | `netbox_version: "4.5.9"` | `netbox_version`, `netbox_download_url`, `netbox_plugins`, `netbox_configuration_extra` |
| Python | `3.12` | `netbox_python_version`, `netbox_python_bin`, `netbox_venv_path` |
| PostgreSQL | distro stable / 14+ | `postgresql_version`, `netbox_postgres_mode`, `postgresql_port`, `postgresql_parameters` |
| Redis | distro stable / 4+ | `redis_version`, `netbox_redis_mode`, `redis_port`, `redis_sentinel_port` |
| Web | Nginx | `netbox_web_engine` (`nginx`, `apache`, `caddy`, `haproxy`, `traefik`, `envoy`, `external`), `netbox_web_listen_port`, `netbox_enable_tls` |
| HAProxy | enabled | `netbox_lb_mode`, `haproxy_*`, `netbox_vip` |
| VIP | keepalived | `netbox_vip_provider`, `netbox_vip_interface`, `keepalived_*` |
| OS packages | per OS family | `netbox_package_overrides`, `netbox_extra_packages` |
| Security | hardened templates | `netbox_security_headers`, `netbox_systemd_hardening`, TLS variables |

See [docs/VARIABLES.md](docs/VARIABLES.md) for the full variable catalog.

---

## Virtualization and hypervisor detection

The `platform_detect` role collects and stores:

- Ansible virtualization facts.
- DMI product, vendor, chassis, and BIOS data when readable.
- `systemd-detect-virt` result when available.
- Proxmox VE signals: `/etc/pve`, `pveversion`, `pve-manager`, and KVM/LXC hints.
- VMware signals: DMI strings, `vmware-toolbox-cmd`, `open-vm-tools`, ESXi-related product names, guest/host hints.
- Classification: `proxmox_ve_host`, `proxmox_guest`, `vmware_esxi_host`, `vmware_guest`, `generic_vm`, `container`, `bare_metal`, or `unknown`.

Run:

```bash
ansible-playbook -i inventory/prod.yml playbooks/detect-platform.yml
```

Example report:

```json
{
  "provider": "vmware_guest",
  "virtualization_type": "VMware",
  "virtualization_role": "guest",
  "product_name": "VMware Virtual Platform",
  "recommended_inventory_tags": ["vmware", "guest"]
}
```

---

## Repository layout

```text
.
├── ansible.cfg
├── group_vars/
│   ├── all.yml
│   └── vault.example.yml
├── inventory/example/hosts.yml
├── playbooks/
│   ├── deploy.yml
│   ├── detect-platform.yml
│   ├── health.yml
│   ├── backup.yml
│   ├── restore.yml
│   ├── upgrade.yml
│   ├── add-node.yml
│   └── remove-node.yml
├── roles/
│   ├── preflight/
│   ├── platform_detect/
│   ├── os_packages/
│   ├── postgres_patroni/
│   ├── redis_sentinel/
│   ├── load_balancer/
│   ├── netbox/
│   ├── web/
│   ├── backup/
│   └── diagnostics/
├── scripts/
├── docs/
├── .github/
├── LICENSE
├── SECURITY.md
└── CONTRIBUTING.md
```

---

## Production checklist

Before production, complete these items:

- Replace all `192.0.2.0/24` example addresses and `example.com` values.
- Encrypt `group_vars/vault.yml` using Ansible Vault or your own secrets backend.
- Provide real TLS certificates or connect the VIP to an enterprise TLS terminator.
- Confirm storage performance and latency for PostgreSQL.
- Confirm firewall rules for only required ports.
- Confirm backups restore to a clean test environment.
- Run a planned failover test for PostgreSQL, Redis, web, and VIP.
- Confirm media storage strategy. For true active/active NetBox, use shared/S3-compatible media storage or replicate `/opt/netbox/netbox/media` safely.
- Pin versions in production and upgrade through staging first.

---

## Useful commands

```bash
# Check inventory shape before deploy
./scripts/validate-inventory.py inventory/prod.yml

# Deploy everything
ansible-playbook -i inventory/prod.yml playbooks/deploy.yml --ask-vault-pass

# Health checks
ansible-playbook -i inventory/prod.yml playbooks/health.yml --ask-vault-pass

# Manual platform discovery
ansible-playbook -i inventory/prod.yml playbooks/detect-platform.yml

# Backup now
ansible-playbook -i inventory/prod.yml playbooks/backup.yml --ask-vault-pass

# Upgrade NetBox version after editing group_vars/all.yml
ansible-playbook -i inventory/prod.yml playbooks/upgrade.yml --ask-vault-pass
```

---

## Documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Support Matrix](docs/SUPPORT_MATRIX.md)
- [Variables](docs/VARIABLES.md)
- [Runbook](docs/RUNBOOK.md)
- [Backup and Restore](docs/BACKUP.md)
- [Security and Hardening](docs/SECURITY.md)
- [Troubleshooting](docs/TROUBLESHOOTING.md)
- [Reference Links](docs/REFERENCE.md)

---

## License

0BSD. See [LICENSE](LICENSE).
