# Security and Hardening

## Secrets

Never commit `group_vars/vault.yml`. Generate secrets with:

```bash
./scripts/generate-secrets.sh --write group_vars/vault.yml
ansible-vault encrypt group_vars/vault.yml
```

For enterprise environments, replace Ansible Vault with your central secret store and inject variables at runtime.

## TLS

Set:

```yaml
netbox_enable_tls: true
netbox_tls_cert_path: /etc/ssl/certs/netbox.crt
netbox_tls_key_path: /etc/ssl/private/netbox.key
haproxy_tls_cert_bundle: /etc/haproxy/certs/netbox.pem
```

## Network ports

Restrict backend ports to cluster management networks. Public users should need only HTTP/HTTPS through the VIP or enterprise load balancer.

| Port | Purpose | Exposure |
|---:|---|---|
| 80/443 | User/API traffic | Client networks |
| 8080/8443 | Node-local web backend | Load balancer only |
| 6432 | Local PostgreSQL HAProxy | Localhost only by default |
| 5432 | PostgreSQL | Cluster nodes only |
| 8008 | Patroni API | Cluster/admin only |
| 2379/2380 | etcd | Cluster nodes only |
| 6379 | Redis | Cluster nodes only |
| 26379 | Redis Sentinel | Cluster nodes only |
| 8404 | HAProxy stats | Localhost/admin only |

## Systemd hardening

The NetBox services include `NoNewPrivileges`, `PrivateTmp`, `ProtectHome`, `ProtectSystem`, and restricted address families by default. Adjust `netbox_systemd_readwrite_paths` for plugins or custom scripts that need additional write locations.

## OS hardening

Recommended baseline:

- SSH key-only authentication.
- Minimal sudo privileges for the automation user.
- Central logging.
- NTP/chrony time sync.
- Host firewall or network ACLs.
- SELinux/AppArmor policy review.
- Regular unattended security patching with staged maintenance windows.
