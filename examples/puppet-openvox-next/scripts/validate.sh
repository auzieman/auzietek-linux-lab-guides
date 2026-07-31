#!/usr/bin/env bash
set -euo pipefail

if command -v figlet >/dev/null 2>&1; then
  echo "ok: figlet command is available"
else
  echo "fail: figlet command is missing" >&2
  exit 1
fi

if grep -q "Auzietek OpenVox lab node" /etc/motd.d/99-auzietek-openvox 2>/dev/null; then
  echo "ok: managed MOTD marker found"
else
  echo "fail: managed MOTD marker missing" >&2
  exit 1
fi

if [ -x /usr/local/sbin/auzietek-openvox-check ]; then
  echo "ok: validation script is executable"
else
  echo "fail: validation script missing or not executable" >&2
  exit 1
fi
