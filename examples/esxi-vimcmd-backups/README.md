# ESXi vim-cmd Backup Pattern

This is a practical lab backup pattern for ESXi hosts where you do not have a
full commercial backup platform or supported storage integration.

Use vendor-supported backup tooling when you have it. This guide exists because
many labs and small environments still need to understand the lower-level
pieces: VM identity, power state, snapshots, datastore copies, and restore
checks.

## Operator loop

```text
inventory -> VM ID lookup -> power/quiesce decision -> copy/snapshot -> restore state -> validate
```

## Example VM state probe

```bash
#!/usr/bin/env bash
set -euo pipefail

vmhosts_file="${1:-vmhosts}"

while read -r vmhost; do
  [ -z "$vmhost" ] && continue
  echo "### ESXi host: $vmhost"

  guests_file="${vmhost}.vmguests"
  while read -r vmguest; do
    [ -z "$vmguest" ] && continue
    echo "Guest: $vmguest"

    vmgid=$(
      ssh "$vmhost" \
        "vim-cmd vmsvc/getallvms | awk -v name='$vmguest' '$0 ~ name {print \\$1; exit}'"
    )

    if [ -z "$vmgid" ]; then
      echo "  not found"
      continue
    fi

    state=$(ssh "$vmhost" "vim-cmd vmsvc/power.getstate '$vmgid' | grep -v Retrieved")
    echo "  vmid=$vmgid state=$state"
  done < "$guests_file"
done < "$vmhosts_file"
```

## Storage-side snapshot sketch

The historical script used LVM snapshots. A modern lab might use ZFS, TrueNAS,
or a NAS target instead.

```bash
#!/usr/bin/env bash
set -euo pipefail

vol="${1:?usage: snapshot-lvm-volume VOLNAME}"
slot_file="/etc/snapshots/${vol}.last"
mkdir -p /etc/snapshots /mnt/snapshots

if [ ! -f "$slot_file" ]; then
  echo "0" > "$slot_file"
fi

slot=$(cat "$slot_file")
[ "$slot" -gt 0 ] && slot=0

mountpoint="/mnt/snapshots/${vol}.${slot}"
mkdir -p "$mountpoint"
umount "$mountpoint" 2>/dev/null || true
lvremove -f "/dev/nas0/${vol}.${slot}" 2>/dev/null || true

sizeraw=$(du -sk "/mnt/${vol}" | cut -f1)
size=$(awk "BEGIN { printf \"%d\", ${sizeraw} * 1.15 }")

lvcreate -L"${size}k" -s -n "${vol}.${slot}" "/dev/nas0/${vol}"
mount "/dev/nas0/${vol}.${slot}" "$mountpoint"

echo $((slot + 1)) > "$slot_file"
```

## ESXi 8 lab caveats

- Use SSH keys with a dedicated automation identity where possible.
- Resolve VM IDs exactly; avoid loose `grep` matching in real scripts.
- Record VMX paths and datastore names before acting.
- Prefer guest-aware quiesce or snapshots over suspend when the guest supports
  it.
- Keep backup manifests beside the copied data.
- Test restore into an isolated network.

## Validation

At minimum:

```bash
vim-cmd vmsvc/getallvms
vim-cmd vmsvc/power.getstate VMID
ls -lah /vmfs/volumes/DATASTORE/VMNAME
```

And always prove a restore path before trusting the backup.
