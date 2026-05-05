#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  scripts/generate-secrets.sh
  scripts/generate-secrets.sh --write group_vars/vault.yml

Generates Ansible Vault-ready secret values. The --write mode overwrites the target file.
EOF
}

rand_b64() {
  openssl rand -base64 "${1:-48}" | tr -d '\n'
}

rand_alnum() {
  LC_ALL=C tr -dc 'A-Za-z0-9' </dev/urandom | head -c "${1:-16}"
}

render() {
  cat <<EOF
---
vault_netbox_secret_key: "$(rand_b64 48)"
vault_netbox_api_token_pepper: "$(rand_b64 32)"
vault_netbox_db_password: "$(rand_b64 32)"
vault_postgres_superuser_password: "$(rand_b64 32)"
vault_postgres_replication_password: "$(rand_b64 32)"
vault_redis_password: "$(rand_b64 32)"
vault_haproxy_stats_password: "$(rand_b64 24)"
vault_keepalived_auth_pass: "$(rand_alnum 8)"
vault_netbox_initial_superuser_password: "$(rand_b64 24)"
EOF
}

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  usage
  exit 0
fi

if [[ "${1:-}" == "--write" ]]; then
  target="${2:-}"
  if [[ -z "${target}" ]]; then
    usage >&2
    exit 2
  fi
  mkdir -p "$(dirname "${target}")"
  render > "${target}"
  chmod 0600 "${target}"
  echo "Wrote ${target}. Encrypt it with: ansible-vault encrypt ${target}"
else
  render
fi
