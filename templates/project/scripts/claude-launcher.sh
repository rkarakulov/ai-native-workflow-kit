#!/usr/bin/env bash
# Managed by ai-native-workflow-kit
# Launcher for Claude Code, invoked by the systemd unit.
set -euo pipefail

cd "${HOME}/repo"

# TODO: run a specific prompt via `claude` CLI here,
# or wait for tasks via n8n webhook, etc.
exec claude --help
