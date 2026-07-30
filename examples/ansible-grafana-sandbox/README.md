# Ansible + Grafana Sandbox

This guide preserves the practical shape of an older Auzietek monitoring
sandbox: use Ansible to prepare a host, create persistent paths, deploy
containerized services, and validate that the UI responds.

It is intentionally small. The point is to teach the operating pattern, not to
pretend this is a production observability platform.

## Files

- [inventory.example.yml](inventory.example.yml)
- [prepare-host.yml](prepare-host.yml)
- [compose.yml](compose.yml)

## Run

```bash
ansible-playbook -i inventory.example.yml prepare-host.yml
docker compose -f compose.yml up -d
```

## Validate

```bash
docker compose -f compose.yml ps
curl -fsS http://localhost:3000/api/health
```

Expected Grafana health response includes:

```json
{"database":"ok"}
```

## What this teaches

- Create persistent paths before containers mount them.
- Keep service state somewhere obvious, such as `/srv/grafana`.
- Validate with HTTP, not just `docker ps`.
- Treat the example as a sandbox. Add auth, backups, dashboards, and log/metric
  retention before using anything like this for real operations.
