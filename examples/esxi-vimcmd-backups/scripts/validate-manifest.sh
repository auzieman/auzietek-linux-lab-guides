#!/usr/bin/env bash
set -euo pipefail

manifest="${1:?usage: validate-manifest.sh MANIFEST_TSV}"

if [ ! -f "${manifest}" ]; then
  echo "missing manifest: ${manifest}" >&2
  exit 1
fi

awk -F '\t' '
  NR == 1 {
    if ($1 != "host" || $2 != "vm_name" || $3 != "vmid" || $4 != "power_state" || $5 != "vmx_path") {
      print "fail: unexpected header" > "/dev/stderr"
      exit 1
    }
    next
  }
  $3 == "NOT_FOUND" {
    print "warn: VM not found: " $2 > "/dev/stderr"
    next
  }
  $3 !~ /^[0-9]+$/ {
    print "fail: invalid VMID for " $2 > "/dev/stderr"
    exit 1
  }
  $5 !~ /\.vmx$/ {
    print "warn: VMX path not captured for " $2 > "/dev/stderr"
  }
  END {
    print "ok: manifest parsed"
  }
' "${manifest}"
