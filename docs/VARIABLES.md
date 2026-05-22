# Variables

Variables are defined in `group_vars/all.yml`. Copy values into your inventory, group vars, host vars, or secret backend as appropriate.

## Cluster variables

| Variable | Default | Description |
|---|---|---|
| `netbox_cluster_name` | `netbox-ha` | Logical cluster name used in Patroni/etcd labels. |
| `netbox_expected_nodes` | `3` | Expected nodes for compact topology. |
| `netbox_domain` | `netbox.example.com` | DNS name for users and API clients. |
| `netbox_vip` | `192.0.2.10` | Floating service IP. |
| `netbox_vip_interface` | `auto` | Interface used by keepalived/CARP. |
| `netbox_topology_mode` | `compact_3_node` | Compact or custom inventory design. |

## Version variables

| Variable | Default | Description |
|---|---|---|
| `netbox_version` | `4.5.9` | NetBox release to download. |
| `netbox_download_url` | GitHub tarball | Override for mirrors or internal artifact repositories. |
| `netbox_python_version` | `3.12` | Python version hint. Set `auto` to use `python3`. |
| `postgresql_version` | `auto` | PostgreSQL package version hint. |
| `redis_version` | `auto` | Redis package version hint. |

## HA mode variables

| Variable | Values | Description |
|---|---|---|
| `netbox_postgres_mode` | `patroni`, `external` | Deploy Patroni or use an external database. |
| `netbox_redis_mode` | `sentinel`, `external` | Deploy Sentinel or use external Redis/Sentinel. |
| `netbox_lb_mode` | `haproxy_keepalived`, `haproxy_only`, `external`, `none` | Load-balancer/VIP behavior. |
| `netbox_web_engine` | `nginx`, `apache`, `caddy`, `haproxy`, `traefik`, `envoy`, `external` | Node-local web/proxy behavior. |

## Secret variables

Define these in `group_vars/vault.yml` or a secrets backend:

| Variable | Purpose |
|---|---|
| `vault_netbox_secret_key` | Django/NetBox secret key. |
| `vault_netbox_api_token_pepper` | NetBox API token pepper. |
| `vault_netbox_db_password` | NetBox DB user password. |
| `vault_postgres_superuser_password` | Patroni PostgreSQL superuser password. |
| `vault_postgres_replication_password` | Patroni replication password. |
| `vault_redis_password` | Redis auth password. |
| `vault_haproxy_stats_password` | HAProxy stats page password. |
| `vault_keepalived_auth_pass` | VRRP authentication string. |

Generate and write secrets:

```bash
./scripts/generate-secrets.sh --write group_vars/vault.yml
ansible-vault encrypt group_vars/vault.yml
```

## Web/TLS variables

| Variable | Default | Description |
|---|---|---|
| `netbox_enable_tls` | `false` | Enable TLS in supported node-local web/proxy engines and HAProxy HTTPS. |
| `netbox_advanced_proxy_serves_static` | `false` | Acknowledges that advanced proxy modes have a separate static/media serving design. |
| `netbox_tls_cert_path` | `/etc/ssl/certs/netbox.crt` | Certificate path on each node. |
| `netbox_tls_key_path` | `/etc/ssl/private/netbox.key` | Private key path on each node. |
| `haproxy_tls_cert_bundle` | `/etc/haproxy/certs/netbox.pem` | HAProxy combined cert/key bundle. |
| `netbox_security_headers` | `true` | Enables baseline browser security headers. |

## Package customization

Use these when a distribution uses a different package name or when you install from internal repositories.

```yaml
netbox_skip_package_install: false
netbox_extra_packages:
  - my-internal-ca-bundle
netbox_service_overrides:
  redis: redis-server
netbox_package_overrides: {}
```

## External services

```yaml
netbox_postgres_mode: external
external_postgresql_host: postgres.service.example.com
external_postgresql_port: 5432

netbox_redis_mode: external
external_redis_host: redis.service.example.com
external_redis_port: 6379
```
