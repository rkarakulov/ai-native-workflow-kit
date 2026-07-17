# AI Native Workflow Kit

Reusable toolkit for deploying isolated AI-native development workflows on
Linux servers.

The kit allows multiple independent software projects to run on the same
server while keeping their repositories, prompts, state, worktrees, logs,
agent profiles and automation flows separate.

## Shared server infrastructure

The following components may be shared:

- Linux server
- Claude Code binary
- Docker
- nginx
- AionUi
- n8n

CAO can be shared through isolated profiles or deployed as a separate
instance for every project.

## Isolated project resources

Each project receives its own:

- repository directory
- project `CLAUDE.md`
- AI workflow directory
- prompts
- worktrees
- reports
- logs
- state
- secrets
- Claude launcher
- CAO profiles or CAO service
- n8n workflows
- Telegram integration

## Repository layout

```text
configs/projects/     Project deployment configuration
docs/                 Architecture and operating documentation
prompts/              Prompts for Claude Code
scripts/              Idempotent installation and validation scripts
templates/            Templates copied into projects and system services
examples/             Example configurations

