#!/usr/bin/env python3
"""Validate the basic shape of a NetBox HA inventory."""
from __future__ import annotations

import sys
from pathlib import Path
from typing import Any

try:
    import yaml
except ImportError:  # pragma: no cover
    print("PyYAML is required: pip install pyyaml", file=sys.stderr)
    sys.exit(2)


def load_yaml(path: Path) -> dict[str, Any]:
    with path.open("r", encoding="utf-8") as fh:
        data = yaml.safe_load(fh) or {}
    if not isinstance(data, dict):
        raise ValueError("inventory root must be a YAML mapping")
    return data


def get_group(data: dict[str, Any], group: str) -> dict[str, Any]:
    children = data.get("all", {}).get("children", {})
    value = children.get(group)
    if not isinstance(value, dict):
        raise ValueError(f"missing all.children.{group}")
    return value


def main() -> int:
    if len(sys.argv) != 2:
        print("Usage: validate-inventory.py inventory/prod.yml", file=sys.stderr)
        return 2
    path = Path(sys.argv[1])
    data = load_yaml(path)
    group = get_group(data, "netbox_cluster")
    hosts = group.get("hosts", {})
    if not isinstance(hosts, dict) or not hosts:
        raise ValueError("netbox_cluster.hosts must contain hosts")
    if len(hosts) != 3:
        raise ValueError(f"compact three-node inventory expects 3 hosts, found {len(hosts)}")
    required_host_vars = {"ansible_host", "netbox_node_ip"}
    for host, vars_ in hosts.items():
        if not isinstance(vars_, dict):
            raise ValueError(f"host {host} vars must be a mapping")
        missing = sorted(required_host_vars - set(vars_))
        if missing:
            raise ValueError(f"host {host} missing {', '.join(missing)}")
    all_vars = data.get("all", {}).get("vars", {})
    for key in ["netbox_domain", "netbox_vip"]:
        if key not in all_vars:
            print(f"warning: all.vars.{key} not set in inventory; group_vars/all.yml default will be used")
    print(f"OK: {path} contains a valid three-node netbox_cluster inventory")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:  # noqa: BLE001
        print(f"ERROR: {exc}", file=sys.stderr)
        raise SystemExit(1)
