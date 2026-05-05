# Backup and Restore

## What is backed up

The backup script captures:

- PostgreSQL database using `pg_dump -Fc`.
- NetBox `configuration.py`.
- Media, reports, and scripts directories.
- A manifest with version and cluster metadata.

## Backup now

```bash
ansible-playbook -i inventory/prod.yml playbooks/backup.yml --ask-vault-pass
```

Or on a node:

```bash
sudo /usr/local/sbin/netbox-ha-backup --once
```

Backups are stored in `netbox_backup_dir`, default `/var/backups/netbox`.

## Restore

Restores are destructive. Test restore procedures before production.

```bash
ansible-playbook -i inventory/prod.yml playbooks/restore.yml \
  -e netbox_restore_confirm=true \
  -e netbox_restore_archive=/var/backups/netbox/netbox-YYYYmmddTHHMMSSZ.tar.gz \
  --ask-vault-pass
```

## Production recommendations

- Copy backups off-cluster.
- Encrypt backup archives at rest.
- Test restore to an isolated network.
- Record RPO/RTO targets.
- Use object-lock or immutable storage where available.
- Back up external S3-compatible media buckets separately when `netbox_storage_backend: s3`.
