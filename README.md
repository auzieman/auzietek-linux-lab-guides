# Auzietek Linux Lab Guides

Practical Linux, virtualization, and automation guides distilled from real
Auzietek lab work and older field notes.

This repository is intentionally small. It is a companion to the public
Auzietek, Linux Users, and BlackKnightController articles, not a dumping ground
for every old script.

## Current guides

- [ESXi vim-cmd backup pattern](examples/esxi-vimcmd-backups/README.md)
- [Docker Swarm for small teams](examples/docker-swarm-small-team/README.md)
- [Ansible + Grafana sandbox](examples/ansible-grafana-sandbox/README.md)
- [Puppet/OpenVox next kit placeholder](examples/puppet-openvox-next/README.md)

## Editorial rules

- Keep examples readable before clever.
- Preserve useful caveats from the original field notes.
- Do not publish secrets, private hostnames, production customer data, or
  unsupported claims.
- Prefer tested commands and expected validation output.
- If a guide is not yet runnable, label it clearly as a next kit.

## Relationship to BlackKnightController

BlackKnightController is the full operating fabric: pipelines, fragments,
inventory, graph context, and validation evidence.

This repo is the teaching layer. A BKC pipeline can become:

```text
public article -> guide repo -> manual steps -> Ansible/Puppet/OpenVox companion
```

The public article explains why the pattern matters. This repo shows how a
learner or operator can reproduce the important pieces.
