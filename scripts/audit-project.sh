#!/usr/bin/env bash
set -euo pipefail
_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./lib/validate.sh
source "${_DIR}/lib/validate.sh"

project="${1:-}"
validate_project_name "$project"
validate_env_file_exists "$project" >/dev/null

log_info "Audit project: $project (check + diff)"
exec ansible-playbook \
    -i "${KIT_ROOT}/inventory/hosts.local.yml" \
    "${KIT_ROOT}/playbooks/audit-project.yml" \
    --check --diff \
    -e project="$project"
