# Runbook

## Initial deployment

1. Build three hosts with static IPs and working DNS.
2. Create an Ansible user with privilege escalation.
3. Copy `inventory/example/hosts.yml` to `inventory/prod.yml`.
4. Generate and encrypt `group_vars/vault.yml`.
5. Run platform detection.
6. Deploy.
7. Validate health and failover.

```bash
./scripts/validate-inventory.py inventory/prod.yml
ansible-playbook -i inventory/prod.yml playbooks/detect-platform.yml --ask-vault-pass
ansible-playbook -i inventory/prod.yml playbooks/deploy.yml --ask-vault-pass
ansible-playbook -i inventory/prod.yml playbooks/health.yml --ask-vault-pass
```

## Planned PostgreSQL failover test

On the current primary:

```bash
patronictl -c /etc/patroni/netbox.yml list
patronictl -c /etc/patroni/netbox.yml switchover
```

Then validate:

```bash
pg_isready -h 127.0.0.1 -p 6432 -U netbox
curl -fsS http://127.0.0.1:8080/api/status/
```

## VIP failover test

On the VIP owner:

```bash
systemctl stop keepalived
```

Confirm the VIP appears on another node:

```bash
ip addr show
curl -k https://netbox.example.com/api/status/
```

Restart keepalived after testing.

## Upgrade NetBox

1. Read NetBox release notes.
2. Test in staging using a copy of production data.
3. Edit `netbox_version`.
4. Run the upgrade playbook with `serial: 1` behavior.

```bash
ansible-playbook -i inventory/prod.yml playbooks/backup.yml --ask-vault-pass
ansible-playbook -i inventory/prod.yml playbooks/upgrade.yml --ask-vault-pass
```

## Add or replace a node

1. Add the host to inventory.
2. Ensure `netbox_expected_nodes` reflects the intended cluster size.
3. Run `playbooks/add-node.yml` targeting the new node.
4. Confirm Patroni, etcd, Redis Sentinel, HAProxy, and web membership.

```bash
ansible-playbook -i inventory/prod.yml playbooks/add-node.yml -e netbox_target_node=nb-ha-3 --ask-vault-pass
```

## Remove a node

1. Drain traffic from HAProxy or stop web service on the node.
2. Confirm PostgreSQL is not primary.
3. Remove Redis/Patroni/etcd membership according to their operational commands.
4. Run the remove playbook.
5. Remove the host from inventory.

```bash
ansible-playbook -i inventory/prod.yml playbooks/remove-node.yml \
  -e netbox_target_node=nb-ha-3 \
  -e netbox_remove_confirm=true \
  --ask-vault-pass
```

## Support bundle

```bash
sudo /usr/local/sbin/netbox-ha-support-bundle
```

Review and redact secrets before sharing.
