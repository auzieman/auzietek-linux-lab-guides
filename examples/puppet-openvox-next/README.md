# Puppet / OpenVox Next Kit

This folder is intentionally marked as a next kit, not a finished walkthrough.

The older Auzietek Puppet article still teaches a useful configuration
management pattern:

```text
describe desired state -> apply repeatably -> notice drift -> repair drift
```

The modern public version should eventually become an OpenVox-era guide with a
real runnable module and validation path. Until that exists, this folder records
the shape without pretending the work is complete.

## Target guide shape

```text
README.md
inventory/
manifests/
modules/
examples/
tests/
docs/
```

## First service pattern

The tutorial should start with one boring service:

```text
install package
place config file
enable and start service
validate port or HTTP response
show drift repair
```

## Why not publish more yet?

Because Auzietek's rule is:

```text
validated -> published
no vaporware
```

When this kit has a tested OpenVox/Puppet-compatible example, the Linux Users
article can link here as a real companion repo instead of a promise.
