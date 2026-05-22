# Architecture

## Design goals

This kit targets a three-node self-managed NetBox deployment with no single application-node dependency. It uses standard open-source building blocks:

- NetBox application on all nodes.
- Gunicorn as the local WSGI server.
- Nginx, Apache, Caddy, HAProxy-only, Traefik, Envoy, or external web handling.
- HAProxy as the HTTP/HTTPS and PostgreSQL routing tier.
- keepalived or CARP/external routing for a floating service address.
- PostgreSQL managed by Patroni with etcd as the distributed configuration store.
- Redis with replication and Sentinel for failover discovery.

## Traffic flow

### Client traffic

1. DNS resolves `netbox_domain` to `netbox_vip`.
2. keepalived/CARP/external LB owns the VIP.
3. HAProxy receives HTTP/HTTPS traffic.
4. HAProxy load-balances to every healthy node-local web backend.
5. The selected web/proxy engine proxies to Gunicorn.
6. Gunicorn serves NetBox.

### Database traffic

NetBox connects to `127.0.0.1:6432` by default. HAProxy listens locally and routes only to the Patroni member whose REST API reports `/primary` healthy. This gives every app node a stable local database endpoint while Patroni handles PostgreSQL failover.

### Redis traffic

NetBox is rendered with Sentinel-aware Redis settings. Each app node receives the Sentinel list and asks Sentinel for the current Redis master.

## Failure behavior

| Failure | Expected result |
|---|---|
| One NetBox app process fails | Local service restart; HAProxy marks backend unhealthy until recovered. |
| One web node fails | HAProxy routes to remaining web nodes. |
| VIP owner fails | keepalived/CARP elects a new VIP owner. |
| PostgreSQL primary fails | Patroni promotes a replica; HAProxy detects the new primary. |
| Redis master fails | Sentinel promotes a replica; NetBox discovers the new master. |
| One etcd node fails | etcd quorum remains with two of three nodes. |
| Two nodes fail | Quorum-dependent services are impaired; restore one node or use documented DR procedures. |

## Media and attachments

NetBox stores uploaded media outside the database. For true active/active operation, use one of these patterns:

- S3-compatible storage via `netbox_storage_backend: s3`.
- A resilient shared filesystem designed for concurrent access.
- Controlled replication with clear conflict handling.

Do not assume local media directories remain consistent across active/active nodes without a storage design.

## Split role deployments

The example inventory runs every component on all three nodes. To split roles, define these groups separately:

- `web_cluster`
- `postgres_cluster`
- `redis_cluster`
- `load_balancers`

Then override component modes and backend host lists as needed.
