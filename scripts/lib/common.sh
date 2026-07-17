#!/usr/bin/env bash
# shellcheck shell=bash source=./logging.sh

_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./logging.sh
source "${_LIB_DIR}/logging.sh"

KIT_ROOT="$(cd "${_LIB_DIR}/../.." && pwd)"
export KIT_ROOT

require_cmd() {
    local cmd="$1"
    command -v "$cmd" >/dev/null 2>&1 || log_die "Required command not found: $cmd"
}

require_file() {
    local path="$1"
    [[ -f "$path" ]] || log_die "Required file missing: $path"
}
