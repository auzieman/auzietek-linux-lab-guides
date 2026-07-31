# Puppet to OpenVox: Desired State Without the Drama

Status: reviewable teaching kit, live apply not yet validated

This guide modernizes an older Auzietek Puppet field note into an OpenVox-era
lesson. The point is not to worship a tool. The point is the operational shape:

```text
describe desired state -> apply -> prove idempotence -> induce drift -> repair drift
```

That shape is still useful whether the operator later uses OpenVox, Ansible,
BlackKnightController pipelines, or a small shell template.

## Why this matters

The original article started from a familiar admin feeling: tired of logging
into machines to repair the same packages, users, files, and services by hand.
That story remains current. A server should not depend on one engineer
remembering which config file was edited during a long afternoon.

OpenVox is the community-maintained open source continuation of the Puppet
model. Current OpenVox documentation describes OpenVox 8 as functionally
equivalent to Puppet 8.11 for command names, config paths, modules, and common
tooling, while warning that Puppet and OpenVox packages should not be installed
side-by-side on the same system.

## Safety boundary

- Use a disposable Debian/Ubuntu/Fedora lab VM first.
- Do not point this at production.
- Back up `/etc/puppetlabs/` before migrating an existing Puppet host.
- Treat the commands below as a teaching path until the exact distribution and
  OpenVox package version have been validated in your lab.

## Install posture

The current OpenVox install path is:

1. enable the OpenVox 8 repository for your distribution;
2. install `openvox-agent`;
3. begin with local `puppet apply`;
4. only then decide whether a full OpenVox server is needed.

Repository packages are published under:

- Debian family: `https://apt.voxpupuli.org`
- Red Hat family: `https://yum.voxpupuli.org`

After enabling the repository, the agent package is:

```bash
sudo apt install openvox-agent
```

or:

```bash
sudo yum install openvox-agent
```

OpenVox preserves familiar command names, so the local apply flow still uses
`puppet apply`.

## Kit layout

```text
examples/puppet-openvox-next/
  manifests/site.pp
  modules/auzietek_boring_service/
    manifests/init.pp
    templates/motd.epp
  data/common.yaml
  hiera.yaml
  scripts/
    apply.sh
    validate.sh
    induce-drift.sh
```

The example manages one boring service-like state:

- install a useful package;
- write a managed MOTD file;
- ensure a small local validation script exists;
- show idempotence;
- deliberately damage the managed file;
- re-apply and prove repair.

This uses `figlet` as a harmless package because it is easy to validate without
opening network ports.

## First apply

From this directory:

```bash
sudo ./scripts/apply.sh
```

Expected signs of a first successful apply:

```text
Notice: Applied catalog
```

and resource changes for package/file resources.

## Validate state

```bash
./scripts/validate.sh
```

Expected output:

```text
ok: figlet command is available
ok: managed MOTD marker found
ok: validation script is executable
```

## Second apply proves idempotence

Run the apply again:

```bash
sudo ./scripts/apply.sh
```

The useful result is no meaningful corrective changes. In OpenVox/Puppet terms,
that is the boring victory: the declared state already matches the machine.

## Induce drift and repair it

```bash
sudo ./scripts/induce-drift.sh
./scripts/validate.sh
sudo ./scripts/apply.sh
./scripts/validate.sh
```

The middle validation should report a damaged marker. The final validation
should return to `ok`.

## Where Hiera fits

This kit uses `data/common.yaml` for a small message string. That is enough to
teach the separation:

```text
manifest logic -> module structure
data values     -> Hiera
local proof     -> scripts/validate.sh
```

Do not turn a first module into a clever data maze. Use Hiera when a value is
data, not when it hides behavior the reader should understand.

## Migration note for old Puppet configurations

Older Puppet-era setups may have:

- `/etc/puppet/` instead of `/etc/puppetlabs/`;
- distro-packaged modules;
- old `auth.conf` and fileserver assumptions;
- legacy service names such as `puppetmaster`;
- certificate names tied to historical DNS choices.

OpenVox aims for compatibility, but the safe migration pattern is still:

```text
backup -> clone/test -> apply small catalog -> compare behavior -> migrate wider
```

Do not promise a universal drop-in migration until your modules, package
sources, facts, Hiera data, and certificates have been tested.

## Testing notes

This kit has static validation files and shell scripts, but live execution is
pending a disposable VM run. Candidate next tests:

- Debian 12 or 13 VM with OpenVox repository enabled;
- Fedora VM with OpenVox repository enabled;
- `puppet parser validate manifests/site.pp`;
- `puppet apply --noop manifests/site.pp`;
- first apply / second apply / drift / repair loop.

For module test tooling, review current OpenVox developer guidance around
VoxBox, Jig, and the post-PDK migration posture before choosing a project-wide
test scaffold.
