#!/usr/bin/env bash
set -euo pipefail

kit_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

cd "${kit_dir}"
puppet apply \
  --hiera_config "${kit_dir}/hiera.yaml" \
  --modulepath "${kit_dir}/modules" \
  "${kit_dir}/manifests/site.pp"
