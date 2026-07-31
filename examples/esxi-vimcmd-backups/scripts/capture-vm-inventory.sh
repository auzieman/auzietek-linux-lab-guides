#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "usage: $0 VMHOSTS_FILE OUTPUT_DIR" >&2
}

if [ "$#" -ne 2 ]; then
  usage
  exit 2
fi

vmhosts_file="$1"
output_dir="$2"

if [ ! -f "${vmhosts_file}" ]; then
  echo "missing VM hosts file: ${vmhosts_file}" >&2
  exit 1
fi

mkdir -p "${output_dir}"

while IFS= read -r vmhost; do
  [ -z "${vmhost}" ] && continue
  case "${vmhost}" in \#*) continue ;; esac

  guests_file="$(dirname "${vmhosts_file}")/${vmhost}.vmguests"
  if [ ! -f "${guests_file}" ]; then
    echo "missing guest list for ${vmhost}: ${guests_file}" >&2
    continue
  fi

  host_dir="${output_dir}/${vmhost}"
  mkdir -p "${host_dir}"
  manifest="${host_dir}/manifest.tsv"
  printf 'host\tvm_name\tvmid\tpower_state\tvmx_path\n' > "${manifest}"

  all_vms="$(ssh "${vmhost}" "vim-cmd vmsvc/getallvms")"

  while IFS= read -r vmguest; do
    [ -z "${vmguest}" ] && continue
    case "${vmguest}" in \#*) continue ;; esac

    vm_line="$(printf '%s\n' "${all_vms}" | awk -v name="${vmguest}" 'NR > 1 && $2 == name { print; exit }')"
    if [ -z "${vm_line}" ]; then
      printf '%s\t%s\t%s\t%s\t%s\n' "${vmhost}" "${vmguest}" "NOT_FOUND" "unknown" "unknown" >> "${manifest}"
      continue
    fi

    vmid="$(printf '%s\n' "${vm_line}" | awk '{print $1}')"
    vmx_path="$(printf '%s\n' "${vm_line}" | sed -n 's/^[0-9][0-9]*[[:space:]]*[^[:space:]]*[[:space:]]*\\(\\[[^]]*\\][^[:space:]]*\\.vmx\\).*/\\1/p')"
    power_state="$(ssh "${vmhost}" "vim-cmd vmsvc/power.getstate '${vmid}'" | grep -v Retrieved | tail -1 | tr ' ' '_')"

    ssh "${vmhost}" "vim-cmd vmsvc/get.summary '${vmid}'" > "${host_dir}/${vmguest}.summary.txt"
    printf '%s\t%s\t%s\t%s\t%s\n' "${vmhost}" "${vmguest}" "${vmid}" "${power_state}" "${vmx_path}" >> "${manifest}"
  done < "${guests_file}"

  sha256sum "${manifest}" > "${manifest}.sha256"
done < "${vmhosts_file}"
