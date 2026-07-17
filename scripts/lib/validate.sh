#!/usr/bin/env bash
# shellcheck shell=bash source=./common.sh

_VLIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./common.sh
source "${_VLIB_DIR}/common.sh"

validate_project_name() {
    local name="$1"
    [[ -n "$name" ]] || log_die "project name is required"
    [[ "$name" =~ ^[a-z0-9][a-z0-9-]{0,30}[a-z0-9]$ ]] \
        || log_die "invalid project name: '$name' (expect kebab-case, 2..32 chars)"
}

validate_env_file_exists() {
    local project="$1"
    local path="${KIT_ROOT}/configs/projects/${project}.yml"
    [[ -f "$path" ]] || log_die "config not found: $path"
    echo "$path"
}
