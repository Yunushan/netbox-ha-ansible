# Security Policy

## Supported versions

Security fixes target the `main` branch. Release branches may be created when the project starts publishing versioned releases.

## Reporting a vulnerability

Please open a private security advisory in GitHub or contact the repository maintainers directly. Do not publish secrets, hostnames, IP addresses, support bundles, or exploit details in a public issue.

## Hardening expectations

This project ships hardened templates, but production security still depends on your environment:

- Store secrets in Ansible Vault, HashiCorp Vault, SOPS, or a managed secret store.
- Use TLS for client traffic and for backend traffic when crossing untrusted networks.
- Limit management ports to administrative networks.
- Run failover and restore tests.
- Review third-party roles, collections, and packages before use.
- Keep NetBox, PostgreSQL, Redis, Python, OpenSSL, and OS packages patched.

See `docs/SECURITY.md` for the deployment hardening guide.
