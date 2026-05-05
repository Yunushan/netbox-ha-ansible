#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 inventory/prod.yml [ansible-playbook args...]" >&2
  exit 2
fi

inventory="$1"
shift
ansible -i "${inventory}" netbox_cluster -b -m command -a /usr/local/sbin/netbox-ha-support-bundle "$@"
