#!/usr/bin/env bash
set -euo pipefail

target="/etc/motd.d/99-auzietek-openvox"

if [ ! -e "${target}" ]; then
  echo "Cannot induce drift; ${target} does not exist yet." >&2
  exit 1
fi

cp -a "${target}" "${target}.before-drift"
printf 'This file was deliberately damaged for the drift-repair lesson.\n' > "${target}"
echo "drift induced: ${target}"
