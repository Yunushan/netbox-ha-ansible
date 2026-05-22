# Support Matrix

## Operating systems

| Distribution | Family | Package manager | Service manager | Notes |
|---|---|---|---|---|
| Ubuntu | Debian | apt | systemd | Tier 1 default. |
| Debian | Debian | apt | systemd | Tier 1 default. |
| Linux Mint | Debian | apt | systemd | Uses Debian-family mappings. |
| RHEL | Red Hat | dnf/yum | systemd | EPEL may be needed for Patroni/etcd. |
| AlmaLinux | Red Hat | dnf/yum | systemd | Uses Red Hat-family mappings. |
| Rocky Linux | Red Hat | dnf/yum | systemd | Uses Red Hat-family mappings. |
| Oracle Linux | Red Hat | dnf/yum | systemd | Uses Red Hat-family mappings. |
| Fedora | Red Hat | dnf | systemd | Package versions move quickly; pin in production. |
| CentOS | Red Hat | yum/dnf | systemd | Legacy CentOS may need repository overrides. |
| CentOS Stream | Red Hat | dnf | systemd | Uses Red Hat-family mappings. |
| openSUSE | SUSE | zypper | systemd | Tier 2; validate package names. |
| Arch Linux | Arch | pacman | systemd | Tier 2 rolling release. |
| Manjaro | Arch | pacman | systemd | Tier 2 rolling release. |
| Gentoo | Gentoo | emerge | OpenRC/systemd | Tier 2; USE flags and overlays may be required. |
| FreeBSD | BSD | pkg | rc.d | Tier 3; validate runtime. |
| OpenBSD | BSD | pkg_add | rc.d | Tier 3; validate runtime. |
| NetBSD | BSD | pkgin/pkg_add | rc.d | Tier 3; validate runtime. |

## Web servers

| Web engine | Variable | Default backend |
|---|---|---|
| Nginx | `netbox_web_engine: nginx` | `127.0.0.1:8001` |
| Apache | `netbox_web_engine: apache` | `127.0.0.1:8001` |
| Caddy | `netbox_web_engine: caddy` | `127.0.0.1:8001` |
| HAProxy-only | `netbox_web_engine: haproxy` | Direct HAProxy backend to Gunicorn; requires reachable `netbox_gunicorn_bind` |
| Traefik | `netbox_web_engine: traefik` | `127.0.0.1:8001` |
| Envoy | `netbox_web_engine: envoy` | `127.0.0.1:8001` |
| External | `netbox_web_engine: external` | User-managed |

Nginx, Apache, and Caddy serve NetBox static/media assets locally. HAProxy-only, Traefik, Envoy, and external modes are advanced proxy modes and require an explicit static/media serving design.

## Component versions

The project defaults are intentionally adjustable.

| Component | Default variable | Notes |
|---|---|---|
| NetBox | `netbox_version: "4.5.9"` | Pin a tested version in production. |
| Python | `netbox_python_version: "3.12"` | Use a version supported by your NetBox release. |
| PostgreSQL | `postgresql_version: auto` | Use distro stable package, or override to 14/15/16/17. |
| Redis | `redis_version: auto` | Use distro stable package, or override package names. |

## Override example

```yaml
netbox_package_overrides:
  postgresql_server: postgresql16-server
  redis: redis7
netbox_extra_packages:
  - python3.12
  - python3.12-dev
netbox_service_overrides:
  redis: redis7
```
