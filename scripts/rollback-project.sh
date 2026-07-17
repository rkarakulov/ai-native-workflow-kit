#!/usr/bin/env bash
set -euo pipefail
_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./lib/validate.sh
source "${_DIR}/lib/validate.sh"

project="${1:-}"
ref="${2:-}"
validate_project_name "$project"
[[ -n "$ref" ]] || log_die "Usage: $0 <project> <git-ref>"

log_info "Rollback $project to $ref"
exec ansible-playbook \
    -i "${KIT_ROOT}/inventory/hosts.local.yml" \
    "${KIT_ROOT}/playbooks/rollback-project.yml" \
    -e project="$project" -e rollback_ref="$ref"
