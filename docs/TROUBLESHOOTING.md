# Troubleshooting

## Platform detection says `unknown`

Run:

```bash
ansible -i inventory/prod.yml all -m setup -a 'filter=ansible_virtualization*'
ansible-playbook -i inventory/prod.yml playbooks/detect-platform.yml
```

Check `reports/platform/<host>.json`. If your platform uses unusual DMI strings, add host vars such as:

```yaml
netbox_platform_override: vmware_guest
```

## NetBox cannot connect to PostgreSQL

Check:

```bash
pg_isready -h 127.0.0.1 -p 6432 -U netbox
patronictl -c /etc/patroni/netbox.yml list
echo 'show stat' | socat - /run/haproxy/admin.sock | grep patroni
```

Common causes:

- Patroni has no primary.
- HAProxy cannot reach Patroni REST port 8008.
- PostgreSQL password mismatch.
- Firewall blocks 5432/8008 between nodes.

## NetBox cannot connect to Redis

Check:

```bash
redis-cli -h 127.0.0.1 -p 26379 -a '<password>' SENTINEL get-master-addr-by-name netbox-redis
redis-cli -h <master-ip> -p 6379 -a '<password>' PING
```

Common causes:

- Sentinel quorum not reached.
- Redis `requirepass` and Sentinel `auth-pass` mismatch.
- Firewall blocks 6379/26379.

## Web returns 502

Check:

```bash
systemctl status netbox netbox-rq nginx apache2 httpd caddy haproxy traefik envoy
journalctl -u netbox -u netbox-rq -n 200 --no-pager
curl -v http://127.0.0.1:8001/
curl -v http://127.0.0.1:8080/api/status/
```

## BSD package failure

BSD package names vary by release. Override package lists:

```yaml
netbox_extra_packages:
  - py311-pip
netbox_skip_package_install: true
```

Install packages manually or via your OS build pipeline, then rerun the playbook.
