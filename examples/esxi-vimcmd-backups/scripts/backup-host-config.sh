#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "usage: $0 ESXI_HOST OUTPUT_DIR" >&2
}

if [ "$#" -ne 2 ]; then
  usage
  exit 2
fi

vmhost="$1"
output_dir="$2"
stamp="$(date -u +%Y%m%dT%H%M%SZ)"
host_dir="${output_dir}/${vmhost}/${stamp}"

mkdir -p "${host_dir}"

ssh "${vmhost}" "vim-cmd hostsvc/firmware/sync_config"
ssh "${vmhost}" "vim-cmd hostsvc/firmware/backup_config" | tee "${host_dir}/backup_config.output.txt"

cat > "${host_dir}/RESTORE-NOTES.md" <<'NOTES'
# ESXi host configuration restore notes

Before restore, verify:

- target ESXi build/version matches the backup expectation;
- host UUID mismatch is understood before using forced restore;
- TPM/encrypted configuration behavior is understood;
- host can reboot;
- config bundle has been copied to the documented restore path.

Do not treat this host config bundle as a VM data backup.
NOTES

sha256sum "${host_dir}/backup_config.output.txt" > "${host_dir}/backup_config.output.txt.sha256"
echo "host config backup evidence written to ${host_dir}"
