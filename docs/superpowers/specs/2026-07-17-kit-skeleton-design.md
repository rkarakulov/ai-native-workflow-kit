# AI Native Workflow Kit — Skeleton Design

- Date: 2026-07-17
- Status: Approved (brainstorming phase)
- Author: Roman Karakulov (via Claude Code)

## 1. Goal

Скелет репозитория `ai-native-workflow-kit` — переиспользуемый инструментарий
для деплоя изолированных AI-native workflow'ов на общий Linux-сервер.
Skeleton поставляется как «полный kit»: рабочие Ansible-playbook'и,
Docker-Compose-манифесты, шаблоны и prompts. Наполнение доменной логикой —
итеративно поверх этого скелета.

## 2. Scope

**В скелете:**

- Ansible playbooks + roles с рабочими entrypoint'ами и тонкими тасками.
- Docker Compose как транспорт для прикладных сервисов (AionUi, n8n).
- Шаблоны per-project: `CLAUDE.md`, `.ai/`, systemd unit'ы, nginx site,
  CAO profile, n8n workflow-заготовка.
- Prompts для Claude Code сценариев (audit, deploy, provision, rollback,
  add-project).
- Bash-обёртки в `scripts/` для локального запуска.
- Docs: architecture, isolation model, secrets, operations runbook.
- `configs/projects/_template.env` + `configs/projects/example.env`.
- Инициализированный git-репо, `.gitignore`, `.editorconfig`, `ansible.cfg`.

**Вне скелета (наполнение позже):**

- Доменная логика конкретных проектов.
- Реальные секреты и vault-файлы.
- Настройка CI для самого kit-репо.
- Prometheus/Grafana мониторинг.

## 3. Ключевые решения

| Область | Решение |
|---|---|
| IaC-стек | Гибрид: Ansible + Docker Compose |
| Server OS | Ubuntu 24.04 LTS |
| Изоляция проектов | Отдельный Linux-пользователь на проект (HOME = `/srv/<project>`), без контейнеров per project |
| Секреты | `ansible-vault` для committed-секретов + per-project `.env` в `/srv/<project>/secrets/` (0600, gitignore) |
| nginx | Subdomain-per-project (`<project>.<base_domain>`) → reverse proxy на per-project порты |
| AionUi, n8n | Docker Compose (shared instance per сервер, изолированные volumes) |
| CAO | AWS Labs `cli-agent-orchestrator`, установка системно через `uv tool install`, профили per-user в `~/.cao/profiles/` |
| Telegram | Bot-token в vault секретов проекта, интеграция через n8n workflow |

## 4. Раскладка репозитория

```text
ai-native-workflow-kit/
├── README.md
├── CLAUDE.md
├── ansible.cfg
├── requirements.yml
├── .gitignore
├── .editorconfig
│
├── inventory/
│   ├── hosts.yml
│   └── group_vars/all.yml
│
├── playbooks/
│   ├── site.yml
│   ├── provision-server.yml
│   ├── deploy-project.yml
│   ├── audit-project.yml
│   └── rollback-project.yml
│
├── roles/
│   ├── common/
│   ├── docker/
│   ├── nginx/
│   ├── claude_code/
│   ├── cao/
│   ├── aionui/
│   ├── n8n/
│   └── project/
│       ├── tasks/{main,user,directories,secrets,repo,cao_profile,
│       │           n8n_workflows,nginx_site,systemd_units,telegram}.yml
│       ├── defaults/main.yml
│       ├── templates/{CLAUDE.md.j2,nginx-site.conf.j2,
│       │              systemd-claude-launcher.service.j2,
│       │              systemd-cao.service.j2,env.j2,cao-profile.md.j2}
│       └── handlers/main.yml
│
├── configs/projects/
│   ├── _template.yml
│   └── example.yml
│
├── secrets/                           # ansible-vault файлы, per-project
│   └── .gitkeep                       # в скелете пусто, инструкция в docs/secrets.md
│
├── prompts/
│   ├── deploy-project.md
│   ├── audit-project.md
│   ├── provision-server.md
│   ├── rollback-project.md
│   └── add-project.md
│
├── templates/
│   ├── project/
│   │   ├── CLAUDE.md
│   │   ├── .ai/{prompts,worktrees,reports,logs,state}/
│   │   └── scripts/claude-launcher.sh
│   ├── cao/profiles/supervisor.md
│   ├── n8n/workflows/telegram-notifier.json
│   ├── nginx/site.conf
│   └── systemd/{claude-launcher.service,cao.service}
│
├── scripts/
│   ├── lib/{common,logging,validate}.sh
│   ├── audit-project.sh
│   ├── deploy-project.sh
│   ├── rollback-project.sh
│   └── bootstrap-server.sh
│
├── docs/
│   ├── architecture.md
│   ├── isolation-model.md
│   ├── secrets.md
│   ├── operations.md
│   ├── adding-a-project.md
│   └── superpowers/specs/2026-07-17-kit-skeleton-design.md
│
└── examples/
    ├── minimal-project/
    └── inventory-single-host.yml
```

## 5. Контракт `configs/projects/<project>.yml`

> **2026-07-17 fix:** формат переключён с `.env` (shell KEY=VALUE) на `.yml`
> (YAML dict) для совместимости с `ansible.builtin.include_vars`, который
> требует YAML/JSON-формат. Имена ключей не изменились.

Единственный вход для деплоя одного проекта. Playbook `deploy-project.yml`
читает файл через `include_vars` и маппит в переменные роли `project`.

```yaml
---
PROJECT_NAME: webtrader-prod
PROJECT_LINUX_USER: wt-prod
PROJECT_HOME: /srv/webtrader-prod
PROJECT_DOMAIN: wt-prod.example.com

REPO_URL: git@gitlab.com:org/webtrader.git
REPO_BRANCH: main
REPO_DEPLOY_KEY_PATH: secrets/webtrader-prod/deploy.key

CAO_PROFILE: supervisor
CAO_ENABLED: true

N8N_WORKFLOWS_DIR: templates/n8n/webtrader
TELEGRAM_BOT_TOKEN_VAULT_KEY: telegram_bot_token
TELEGRAM_CHAT_ID: -100xxxxxxxxxx

NGINX_UPSTREAM_PORT: 8081
```

Секреты (`TELEGRAM_BOT_TOKEN`, deploy key) в `.yml` не лежат — только их
ключи из vault. Разрешение — в role `project/tasks/secrets.yml`.

## 6. Двухфазный запуск: audit → apply

- `prompts/deploy-project.md` — сценарий для Claude Code: сначала
  `audit-project.yml --check --diff`, показать diff, дождаться
  подтверждения, затем `deploy-project.yml`.
- `scripts/audit-project.sh` и `scripts/deploy-project.sh` — thin bash
  обёртки для локального запуска без агента.
- Оба режима **не трогают чужие проекты**: role `project` условится на
  конкретное `PROJECT_NAME`, никаких `with_items` по всем проектам.

## 7. Что попадает в git

**В git:**
- Playbooks, roles, templates, prompts, docs.
- `configs/projects/_template.yml`, `configs/projects/*.yml` (без секретов).
- Зашифрованные ansible-vault файлы в `secrets/` (создаются на этапе
  наполнения, в скелете — только `.gitkeep` + инструкция в `docs/secrets.md`).

**Не в git** (`.gitignore`):
- Расшифрованные секреты, `*.local.yml`, приватные ключи, локальные
  inventory-оверрайды.

## 8. Наполнение файлов в скелете

Все файлы структуры создаются с **реальным минимальным содержимым**, не
пустышками:

- Playbook'и — рабочие, вызывают роли по контракту, но роли тонкие
  (комментарии + 1–2 демо-таски `debug: msg=...`).
- Ansible-шаблоны и «сырые» шаблоны — валидные, с `# TODO:` в местах,
  требующих доменного контента.
- Prompts — с описанием шагов, конкретные команды помечены `# TODO`.
- README + `docs/*.md` — со скелетом разделов и одним параграфом
  описания на файл.
- `configs/projects/_template.yml` — полный, с комментариями.
- `configs/projects/example.yml` — рабочий пример на fake-проекте.

**Критерий готовности скелета:**
`git clone && ansible-playbook -i inventory/hosts.yml playbooks/site.yml --check`
завершается без ошибок на пустом inventory (0 tasks changed).

## 9. Открытые пункты

- Prompts inventory (deploy/audit/provision/rollback/add-project) —
  утверждён по умолчанию; уточним при ревью, если нужно добавить
  сценарии (например, `remove-project`, `update-project`).
- `docs/superpowers/specs/` держим как зона дизайн-документов; сам этот
  файл коммитится в git вместе со скелетом.

## 10. Следующий шаг

Invoke `writing-plans` skill → написать пошаговый implementation-plan
для скаффолдинга всех файлов скелета.
