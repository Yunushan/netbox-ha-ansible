# Contributing

Thank you for improving the NetBox HA Ansible Deployment Kit.

## Development standards

- Keep playbooks idempotent.
- Put OS-specific values in variables instead of hardcoding package paths.
- Prefer safe defaults and explicit opt-in for destructive operations.
- Document every new variable in `docs/VARIABLES.md`.
- Keep secrets out of examples.
- Test with `yamllint`, `ansible-lint`, and at least one disposable VM.

## Local checks

```bash
python3 -m venv .venv
. .venv/bin/activate
pip install ansible-core ansible-lint yamllint
ansible-galaxy collection install -r requirements.yml
yamllint .
ansible-lint
./scripts/validate-inventory.py inventory/example/hosts.yml
```

## Pull request checklist

- [ ] README and docs updated.
- [ ] Variable defaults remain backward compatible.
- [ ] New OS support includes package and service-manager notes.
- [ ] Sensitive values are marked `no_log` where applicable.
- [ ] Upgrade or rollback behavior is documented when changed.
