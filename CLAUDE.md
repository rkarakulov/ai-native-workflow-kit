# CLAUDE.md — ai-native-workflow-kit

Контекст для Claude Code при работе с этим репозиторием.

## Что это

Инструментарий деплоя multi-tenant AI-native workflow'ов на общий Linux-сервер.
См. `docs/architecture.md` и `docs/superpowers/specs/2026-07-17-kit-skeleton-design.md`.

## Соглашения

- **Idempotence:** каждая роль обязана быть идемпотентной. При повторном запуске 0 changed.
- **Isolation:** роль `project` работает **только** с проектом, указанным в `--extra-vars project=<name>`. Никаких loop-ов по всем проектам сразу.
- **Secrets:** только через `ansible-vault`. Расшифрованные файлы в git не попадают (`.gitignore`).
- **Language:** документы и prompts — на русском, код и комментарии в YAML/bash — на английском.
- **Commits:** маленькие, атомарные, conventional-style (`feat:`, `fix:`, `chore:`, `docs:`).

## Двухфазный запуск

Любое изменение проекта проходит:
1. `ansible-playbook playbooks/audit-project.yml --check --diff -e project=<name>` — dry-run с diff.
2. `ansible-playbook playbooks/deploy-project.yml -e project=<name>` — apply после подтверждения.

## Prompts

Готовые сценарии — в `prompts/`. При работе через Claude Code выбирай подходящий и следуй шагам.

## Полезные команды

```bash
# Синтаксис плейбуков
ansible-playbook playbooks/site.yml --syntax-check

# Dry-run на пустом inventory
ansible-playbook -i inventory/hosts.yml playbooks/site.yml --check

# Линт (если установлен)
ansible-lint playbooks/ roles/

# Установить collections
ansible-galaxy collection install -r requirements.yml
```
