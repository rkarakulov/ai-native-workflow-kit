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
ansible.cfg           Ansible config
requirements.yml      Ansible collections
inventory/            Inventory + group_vars
playbooks/            site/provision/deploy/audit/rollback playbooks
roles/                Ansible roles (common, docker, nginx, claude_code,
                      cao, aionui, n8n, project)
configs/projects/     Project deployment .yml configs
secrets/              ansible-vault encrypted secrets (per project)
prompts/              Prompts for Claude Code
templates/            Raw templates for CAO, n8n, nginx, systemd, project
scripts/              Bash wrappers (audit/deploy/rollback/bootstrap) + lib
docs/                 Architecture and operating documentation
examples/             Example configurations
```

## Quick start

```bash
git clone <repo-url> ai-native-workflow-kit
cd ai-native-workflow-kit
ansible-galaxy collection install -r requirements.yml
cp inventory/hosts.yml inventory/hosts.local.yml
# редактируем inventory/hosts.local.yml под свой сервер
ansible-playbook -i inventory/hosts.local.yml playbooks/provision-server.yml --check
```

## Добавить новый проект

1. Скопировать `configs/projects/_template.yml` → `configs/projects/<name>.yml`.
2. Заполнить параметры проекта.
3. Положить секреты в `secrets/<name>/` через `ansible-vault encrypt`.
4. Запустить audit: `scripts/audit-project.sh <name>`.
5. Применить: `scripts/deploy-project.sh <name>`.

Подробности — в `docs/adding-a-project.md`.

## Документация

- `docs/architecture.md` — как устроен kit целиком.
- `docs/isolation-model.md` — модель изоляции проектов.
- `docs/secrets.md` — работа с ansible-vault.
- `docs/operations.md` — runbook.
- `docs/adding-a-project.md` — пошаговое добавление проекта.
- `prompts/` — готовые сценарии для Claude Code.
