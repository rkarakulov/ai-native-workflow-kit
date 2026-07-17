#!/usr/bin/env bash
set -euo pipefail
_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./lib/common.sh
source "${_DIR}/lib/common.sh"

require_cmd ansible-playbook
require_file "${KIT_ROOT}/inventory/hosts.local.yml"

log_info "Provisioning shared server infrastructure"
exec ansible-playbook \
    -i "${KIT_ROOT}/inventory/hosts.local.yml" \
    "${KIT_ROOT}/playbooks/provision-server.yml"
