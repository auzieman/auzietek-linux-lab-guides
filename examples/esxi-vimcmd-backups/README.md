# ESXi 8.x Backup and Recovery Patterns for Serious Labs

Status: reviewable guide refresh, scripts are teaching helpers pending live ESXi
validation

The old Auzietek ESXi backup note came from a useful place: when you do not have
enterprise backup tooling or NetApp-grade storage integration, you still need to
understand VM identity, power state, datastore paths, snapshots, copies, and
restore proof.

That lesson still matters in the ESXi 8.x era. The difference is that we need
to be much clearer about the jobs involved.

## Three different backup jobs

Do not call one shell loop “the backup.” Separate the work:

1. ESXi host configuration backup and restore.
2. VM inventory/config capture.
3. VM disk and application/data backup.

Those three jobs have different tools, risks, restore constraints, and evidence.

## 1. Host configuration backup

Broadcom's current ESXi guidance still documents host configuration backup with
`vim-cmd hostsvc/firmware/sync_config` followed by
`vim-cmd hostsvc/firmware/backup_config`.

Teaching form:

```bash
ssh root@esxi-host 'vim-cmd hostsvc/firmware/sync_config'
ssh root@esxi-host 'vim-cmd hostsvc/firmware/backup_config'
```

Restore is not just “copy it back.” Current guidance requires attention to:

- matching ESXi build/version;
- host UUID behavior;
- force restore only when the UUID mismatch is understood;
- reboot implications;
- TPM-backed encrypted configuration constraints.

Treat host configuration backup as a host recovery accelerator, not a substitute
for reinstall media, licensing records, switch configuration, storage knowledge,
and VM/application backups.

## 2. VM inventory and configuration capture

`vim-cmd vmsvc/getallvms` remains a useful teaching tool because it shows the
VMID and VMX datastore path. That path is often the most important fact to
record before any backup action.

This kit includes:

```text
scripts/
  capture-vm-inventory.sh
  backup-host-config.sh
  validate-manifest.sh
examples/
  vmhosts.example
  esx01.vmguests.example
```

The inventory script records:

- ESXi host;
- requested VM name;
- exact VMID match;
- power state;
- VMX datastore path;
- summary output;
- manifest checksums.

The old script used loose `grep`. That was fine for a sketch, but real scripts
should avoid matching `app` when the host has `app`, `app-old`, and `app-test`.

## 3. VM disk and application/data backup

VM disk backup can be approached several ways:

- supported enterprise backup product;
- vCenter/PowerCLI workflow;
- guest-level backup;
- datastore-level copy while powered off;
- hypervisor snapshot plus storage-side snapshot;
- ZFS/TrueNAS/NAS snapshot and replication pattern.

The historical Auzietek version suspended a VM, triggered an LVM snapshot of the
storage volume, then resumed the VM. That is still a useful mental model:

```text
known VM -> safe state decision -> storage snapshot -> resume -> validate
```

In a modern lab, the storage layer is more likely to be ZFS or TrueNAS than a
hand-rolled LVM volume. The same warning applies: a storage snapshot is only as
trustworthy as the consistency point you created before taking it.

## Safe decision points

Before touching a VM, decide:

- Is this a host config backup, inventory capture, or VM data backup?
- Is the VM powered on?
- Does the guest support quiesced snapshots?
- Is application-consistent backup required?
- Is suspend acceptable?
- Is there an isolated restore network for proof?
- Is there enough space for snapshot/copy growth?

## Example inventory run

Create a host list:

```text
examples/vmhosts.example
```

For each host, create a VM list named after the host:

```text
examples/esx01.vmguests.example
```

Then run:

```bash
./scripts/capture-vm-inventory.sh examples/vmhosts.example ./evidence
```

Expected evidence tree:

```text
evidence/
  esx01/
    manifest.tsv
    manifest.tsv.sha256
    VMNAME.summary.txt
```

## Restore proof

A backup pattern is not trusted until restore has been tested.

Minimum isolated restore proof:

1. select one non-production VM;
2. restore into an isolated port group or lab host;
3. keep the restored VM disconnected from production networks;
4. boot it;
5. verify filesystem/application health;
6. record exact source, destination, timestamps, and checksums;
7. delete the restore test if it was temporary.

## Teaching scripts versus supported products

This repo teaches the low-level shape so operators understand what their backup
product is doing and what evidence matters.

It does not claim:

- shell scripts are equivalent to VADP-aware backup products;
- storage snapshots are automatically application-consistent;
- suspend is always safe;
- ESXi host configuration restore works across arbitrary hardware/build/UUID
  changes.

The operator's job is to match the pattern to the risk.

## Validation status

Static review completed:

- script shell syntax kept POSIX/Bash-simple;
- exact match helper avoids loose VM name grep;
- manifest and checksum paths are explicit.

Pending live validation:

- run against an ESXi 8.x lab host;
- compare VMID/path capture with web UI inventory;
- confirm host config bundle retrieval path;
- validate isolated restore procedure with a disposable VM.
