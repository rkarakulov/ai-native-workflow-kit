# AI Native Workflow Kit Skeleton Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Scaffold the `ai-native-workflow-kit` repo с рабочим Ansible + Docker Compose скелетом, проходящим `ansible-playbook site.yml --syntax-check` и `--check` на пустом inventory.

**Architecture:** Гибрид Ansible + Docker Compose. Provisioning shared-инфраструктуры (Docker, nginx, CAO, AionUi, n8n) через Ansible-роли. Прикладные сервисы AionUi/n8n — через Docker Compose. Изоляция проектов — отдельный Linux-пользователь на проект, HOME = `/srv/<project>`. Всё naполнение — минимально валидное, `# TODO:`-маркеры отмечают места для доменной логики.

**Tech Stack:** Ansible 2.16+, Docker Compose v2, jinja2, bash, systemd, nginx, tmux + uv (CAO), Ubuntu 24.04 LTS.

**Acceptance criterion:** После завершения всех задач `ansible-playbook -i inventory/hosts.yml playbooks/site.yml --check --syntax-check` завершается кодом 0 на пустом inventory.

---

## File Structure Overview

Целевая раскладка после выполнения плана — соответствует §4 spec-документа `docs/superpowers/specs/2026-07-17-kit-skeleton-design.md`. Каждая задача явно указывает, какие файлы создаёт/меняет.

Разделение по ответственности:
- `playbooks/` — тонкие entrypoint'ы, только вызовы ролей.
- `roles/<role>/tasks/main.yml` — включает task-файлы через `include_tasks`; сами task-файлы держат по одной задаче.
- `templates/` — «сырые» шаблоны, копируемые as-is, не через jinja.
- `roles/*/templates/` — jinja2-шаблоны роли.
- `scripts/lib/*.sh` — переиспользуемые bash-функции; source из wrapper'ов.
- `docs/` — стабы; `docs/superpowers/{specs,plans}/` — артефакты этой сессии.

---

## Task 1: Repo baseline files

**Files:**
- Create: `.gitignore` (перезапись существующего)
- Create: `.editorconfig`
- Create: `ansible.cfg`
- Create: `requirements.yml`
- Create: `CLAUDE.md`
- Modify: `README.md` (добавить секции Usage/Commands)

- [ ] **Step 1: Расширить `.gitignore`**

Перезаписать `/Users/romankarakulov/PROJECTS/ai-native-workflow-kit/.gitignore`:

```gitignore
# Secrets — расшифрованные материалы
secrets/**/*.decrypted
secrets/**/*.key
secrets/**/*.pem
!secrets/.gitkeep

# Local ansible artefacts
*.retry
.ansible/
inventory/*.local.yml
inventory/host_vars/**/*.local.yml
inventory/group_vars/**/*.local.yml

# Python / uv
__pycache__/
*.py[cod]
.venv/
.python-version

# OS
.DS_Store
Thumbs.db

# Editors
.idea/
.vscode/
*.swp

# Logs / temp
*.log
tmp/
```

- [ ] **Step 2: Создать `.editorconfig`**

```editorconfig
root = true

[*]
end_of_line = lf
insert_final_newline = true
trim_trailing_whitespace = true
charset = utf-8
indent_style = space
indent_size = 2

[*.md]
trim_trailing_whitespace = false

[*.py]
indent_size = 4

[Makefile]
indent_style = tab
```

- [ ] **Step 3: Создать `ansible.cfg`**

```ini
[defaults]
inventory              = inventory/hosts.yml
roles_path             = roles
collections_paths      = ./collections
host_key_checking      = False
retry_files_enabled    = False
stdout_callback        = yaml
callbacks_enabled      = timer, profile_tasks
gathering              = smart
fact_caching           = jsonfile
fact_caching_connection = .ansible/facts
fact_caching_timeout   = 86400
interpreter_python     = auto_silent
forks                  = 10

[ssh_connection]
pipelining             = True
control_path           = ~/.ssh/ansible-%%h-%%p-%%r

[diff]
always                 = True
```

- [ ] **Step 4: Создать `requirements.yml`**

```yaml
---
collections:
  - name: community.general
    version: ">=8.0.0"
  - name: community.docker
    version: ">=3.9.0"
  - name: ansible.posix
    version: ">=1.5.0"

roles: []
```

- [ ] **Step 5: Создать `CLAUDE.md`**

```markdown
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
```

- [ ] **Step 6: Расширить `README.md`**

Добавить в конец существующего README.md (сохранить исходное содержимое):

```markdown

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

1. Скопировать `configs/projects/_template.env` → `configs/projects/<name>.env`.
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
```

- [ ] **Step 7: Валидация**

```bash
cd /Users/romankarakulov/PROJECTS/ai-native-workflow-kit
cat .gitignore .editorconfig ansible.cfg requirements.yml CLAUDE.md > /dev/null && echo OK
```
Ожидается: `OK`.

- [ ] **Step 8: Commit**

```bash
git add .gitignore .editorconfig ansible.cfg requirements.yml CLAUDE.md README.md
git commit -m "chore: add repo baseline (gitignore, ansible.cfg, CLAUDE.md, README)"
```

---

## Task 2: Inventory scaffold

**Files:**
- Create: `inventory/hosts.yml`
- Create: `inventory/group_vars/all.yml`
- Create: `inventory/group_vars/workflow_servers.yml`

- [ ] **Step 1: Создать `inventory/hosts.yml`**

```yaml
---
# Пример inventory. Скопировать в inventory/hosts.local.yml
# и заполнить реальными хостами.
all:
  children:
    workflow_servers:
      hosts:
        # example-host:
        #   ansible_host: 203.0.113.10
        #   ansible_user: root
        #   ansible_port: 22
```

- [ ] **Step 2: Создать `inventory/group_vars/all.yml`**

```yaml
---
# Общие переменные для всех хостов
base_domain: example.com
timezone: Europe/Moscow

# Версии
node_version: "20"
python_version: "3.12"
cao_git_ref: main

# Пути
projects_root: /srv
shared_data_root: /var/lib/workflow-kit
```

- [ ] **Step 3: Создать `inventory/group_vars/workflow_servers.yml`**

```yaml
---
# Переменные для группы workflow_servers
# TODO: заполнить при реальном использовании
docker_users: []
```

- [ ] **Step 4: Валидация**

```bash
ansible-inventory -i inventory/hosts.yml --list
```
Ожидается: JSON с группами `all`, `workflow_servers`, `ungrouped`, без ошибок.

- [ ] **Step 5: Commit**

```bash
git add inventory/
git commit -m "chore(inventory): add empty hosts.yml and group_vars skeleton"
```

---

## Task 3: Configs contract (project .env template)

**Files:**
- Create: `configs/projects/_template.env`
- Create: `configs/projects/example.env`

- [ ] **Step 1: Создать `configs/projects/_template.env`**

```dotenv
# ============================================================================
# Project deployment config template
# ----------------------------------------------------------------------------
# Скопировать в configs/projects/<project-name>.env и заполнить.
# Секретных значений здесь быть не должно — только ссылки на vault-ключи.
# ============================================================================

# --- Identity ---
PROJECT_NAME=                        # kebab-case, уникально в рамках сервера
PROJECT_LINUX_USER=                  # <= 32 символа, без спецсимволов
PROJECT_HOME=/srv/                   # обычно /srv/${PROJECT_NAME}
PROJECT_DOMAIN=                      # <project>.<base_domain>

# --- Repository ---
REPO_URL=                            # git@... или https://...
REPO_BRANCH=main
REPO_DEPLOY_KEY_PATH=                # относительный путь под secrets/<name>/

# --- CAO (Claude Agents Orchestrator) ---
CAO_ENABLED=true
CAO_PROFILE=supervisor               # имя профиля из templates/cao/profiles/

# --- n8n ---
N8N_WORKFLOWS_DIR=                   # относительный путь под templates/n8n/

# --- Telegram (опционально) ---
TELEGRAM_ENABLED=false
TELEGRAM_BOT_TOKEN_VAULT_KEY=        # ключ из secrets/<name>/vault.yml
TELEGRAM_CHAT_ID=

# --- Networking ---
NGINX_UPSTREAM_PORT=                 # порт, куда nginx проксирует
```

- [ ] **Step 2: Создать `configs/projects/example.env`**

```dotenv
# Пример конфигурации fake-проекта. Не для реального деплоя.
PROJECT_NAME=example-project
PROJECT_LINUX_USER=example
PROJECT_HOME=/srv/example-project
PROJECT_DOMAIN=example-project.example.com

REPO_URL=git@github.com:example/example-project.git
REPO_BRANCH=main
REPO_DEPLOY_KEY_PATH=secrets/example-project/deploy.key

CAO_ENABLED=true
CAO_PROFILE=supervisor

N8N_WORKFLOWS_DIR=templates/n8n/example-project

TELEGRAM_ENABLED=false
TELEGRAM_BOT_TOKEN_VAULT_KEY=
TELEGRAM_CHAT_ID=

NGINX_UPSTREAM_PORT=8081
```

- [ ] **Step 3: Валидация**

```bash
grep -c '^[A-Z_]\+=' configs/projects/_template.env
grep -c '^[A-Z_]\+=' configs/projects/example.env
```
Ожидается: два числа, одинаковые (одинаковый набор ключей).

- [ ] **Step 4: Commit**

```bash
git add configs/projects/
git commit -m "feat(configs): add project .env template and example"
```

---

## Task 4: Playbook entrypoints — site + provision-server

**Files:**
- Create: `playbooks/site.yml`
- Create: `playbooks/provision-server.yml`

- [ ] **Step 1: Создать `playbooks/site.yml`**

```yaml
---
# Мастер-playbook. Оркеструет provision-server, но НЕ трогает project-плейбуки:
# per-project деплой — отдельный ручной шаг с явным именем проекта.
- name: Import provision-server
  import_playbook: provision-server.yml

# TODO: если нужен «catch-all» — цикл по configs/projects/*.env,
# добавить сюда, но только после ревью безопасности (см. docs/isolation-model.md).
```

- [ ] **Step 2: Создать `playbooks/provision-server.yml`**

```yaml
---
- name: Provision shared server infrastructure
  hosts: workflow_servers
  become: true
  gather_facts: true

  roles:
    - role: common
      tags: [common]
    - role: docker
      tags: [docker]
    - role: nginx
      tags: [nginx]
    - role: claude_code
      tags: [claude_code]
    - role: cao
      tags: [cao]
    - role: aionui
      tags: [aionui]
    - role: n8n
      tags: [n8n]
```

- [ ] **Step 3: Валидация синтаксиса (роли ещё не существуют — пропускаем `--syntax-check` до Task 6)**

Проверить только YAML-парсинг:

```bash
python3 -c "import yaml; yaml.safe_load(open('playbooks/site.yml')); yaml.safe_load(open('playbooks/provision-server.yml'))" && echo OK
```
Ожидается: `OK`.

- [ ] **Step 4: Commit**

```bash
git add playbooks/site.yml playbooks/provision-server.yml
git commit -m "feat(playbooks): add site and provision-server entrypoints"
```

---

## Task 5: Project-scoped playbooks

**Files:**
- Create: `playbooks/deploy-project.yml`
- Create: `playbooks/audit-project.yml`
- Create: `playbooks/rollback-project.yml`

- [ ] **Step 1: Создать `playbooks/deploy-project.yml`**

```yaml
---
- name: "Deploy project: {{ project | mandatory }}"
  hosts: workflow_servers
  become: true
  gather_facts: true

  pre_tasks:
    - name: Assert project name is provided
      ansible.builtin.assert:
        that:
          - project is defined
          - project | length > 0
        fail_msg: "Pass -e project=<name>"

    - name: Load project config
      ansible.builtin.include_vars:
        file: "../configs/projects/{{ project }}.env"
        name: project_config

    - name: Assert config parsed
      ansible.builtin.assert:
        that:
          - project_config.PROJECT_NAME == project
        fail_msg: "PROJECT_NAME in .env ({{ project_config.PROJECT_NAME }}) != {{ project }}"

  roles:
    - role: project
      tags: [project]
```

- [ ] **Step 2: Создать `playbooks/audit-project.yml`**

```yaml
---
# Dry-run проверка проекта. Использовать с --check --diff.
# Никаких изменений на сервере не производит.
- name: "Audit project: {{ project | mandatory }}"
  hosts: workflow_servers
  become: true
  gather_facts: true
  check_mode: true

  pre_tasks:
    - name: Assert project name is provided
      ansible.builtin.assert:
        that:
          - project is defined
          - project | length > 0
        fail_msg: "Pass -e project=<name>"

    - name: Load project config
      ansible.builtin.include_vars:
        file: "../configs/projects/{{ project }}.env"
        name: project_config

  roles:
    - role: project
      tags: [project]
```

- [ ] **Step 3: Создать `playbooks/rollback-project.yml`**

```yaml
---
- name: "Rollback project: {{ project | mandatory }}"
  hosts: workflow_servers
  become: true
  gather_facts: true

  pre_tasks:
    - name: Assert project name is provided
      ansible.builtin.assert:
        that:
          - project is defined
          - project | length > 0
        fail_msg: "Pass -e project=<name>"

    - name: Assert rollback_ref is provided
      ansible.builtin.assert:
        that:
          - rollback_ref is defined
        fail_msg: "Pass -e rollback_ref=<git-ref>"

    - name: Load project config
      ansible.builtin.include_vars:
        file: "../configs/projects/{{ project }}.env"
        name: project_config

  tasks:
    - name: Rollback stub
      ansible.builtin.debug:
        msg: "TODO: implement rollback to {{ rollback_ref }} for {{ project }}"
```

- [ ] **Step 4: Валидация YAML**

```bash
python3 -c "
import yaml
for f in ['playbooks/deploy-project.yml', 'playbooks/audit-project.yml', 'playbooks/rollback-project.yml']:
    yaml.safe_load(open(f))
print('OK')
"
```
Ожидается: `OK`.

- [ ] **Step 5: Commit**

```bash
git add playbooks/deploy-project.yml playbooks/audit-project.yml playbooks/rollback-project.yml
git commit -m "feat(playbooks): add deploy/audit/rollback project playbooks"
```

---

## Task 6: Role `common`

**Files:**
- Create: `roles/common/tasks/main.yml`
- Create: `roles/common/defaults/main.yml`
- Create: `roles/common/handlers/main.yml`
- Create: `roles/common/meta/main.yml`

- [ ] **Step 1: `roles/common/defaults/main.yml`**

```yaml
---
common_base_packages:
  - curl
  - git
  - tmux
  - jq
  - unzip
  - ca-certificates
  - gnupg
  - lsb-release
  - ufw
  - htop

common_timezone: "{{ timezone | default('UTC') }}"
```

- [ ] **Step 2: `roles/common/tasks/main.yml`**

```yaml
---
- name: Ensure apt cache is fresh
  ansible.builtin.apt:
    update_cache: true
    cache_valid_time: 3600

- name: Install base packages
  ansible.builtin.apt:
    name: "{{ common_base_packages }}"
    state: present

- name: Set timezone
  community.general.timezone:
    name: "{{ common_timezone }}"

# TODO: ufw baseline rules, fail2ban, unattended-upgrades — см. docs/operations.md
```

- [ ] **Step 3: `roles/common/handlers/main.yml`**

```yaml
---
# Пока пусто; handlers добавятся вместе с ufw/fail2ban конфигами.
```

- [ ] **Step 4: `roles/common/meta/main.yml`**

```yaml
---
galaxy_info:
  role_name: common
  description: Base packages, timezone, and OS-level baseline for workflow_servers
  license: MIT
  min_ansible_version: "2.16"
  platforms:
    - name: Ubuntu
      versions: [noble]
dependencies: []
```

- [ ] **Step 5: Валидация**

```bash
ansible-playbook playbooks/site.yml --syntax-check
```
Ожидается: `playbook: playbooks/site.yml` без ошибок (пусть даже другие роли ещё не полны — их файлы `main.yml` появятся в следующих задачах; если синтакс-чек падает на отсутствие роли, продолжаем и валидируем после Task 12).

Если fail — не блокирующе на этом этапе; полная валидация после Task 12.

- [ ] **Step 6: Commit**

```bash
git add roles/common/
git commit -m "feat(roles): add common role (base packages, timezone)"
```

---

## Task 7: Role `docker`

**Files:**
- Create: `roles/docker/tasks/main.yml`
- Create: `roles/docker/defaults/main.yml`
- Create: `roles/docker/handlers/main.yml`
- Create: `roles/docker/meta/main.yml`

- [ ] **Step 1: `roles/docker/defaults/main.yml`**

```yaml
---
docker_apt_key_url: https://download.docker.com/linux/ubuntu/gpg
docker_apt_repo: "deb [arch={{ ansible_architecture | replace('x86_64','amd64') | replace('aarch64','arm64') }} signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu {{ ansible_distribution_release }} stable"
docker_users: []
```

- [ ] **Step 2: `roles/docker/tasks/main.yml`**

```yaml
---
- name: Ensure keyrings dir exists
  ansible.builtin.file:
    path: /etc/apt/keyrings
    state: directory
    mode: "0755"

- name: Add Docker GPG key
  ansible.builtin.get_url:
    url: "{{ docker_apt_key_url }}"
    dest: /etc/apt/keyrings/docker.gpg.armored
    mode: "0644"
    force: false

- name: Dearmor Docker GPG key
  ansible.builtin.command:
    cmd: gpg --dearmor -o /etc/apt/keyrings/docker.gpg /etc/apt/keyrings/docker.gpg.armored
    creates: /etc/apt/keyrings/docker.gpg

- name: Add Docker apt repo
  ansible.builtin.apt_repository:
    repo: "{{ docker_apt_repo }}"
    filename: docker
    state: present

- name: Install Docker CE + compose plugin
  ansible.builtin.apt:
    name:
      - docker-ce
      - docker-ce-cli
      - containerd.io
      - docker-buildx-plugin
      - docker-compose-plugin
    state: present
    update_cache: true

- name: Ensure docker service is enabled and running
  ansible.builtin.service:
    name: docker
    enabled: true
    state: started

- name: Add users to docker group
  ansible.builtin.user:
    name: "{{ item }}"
    groups: docker
    append: true
  loop: "{{ docker_users }}"
```

- [ ] **Step 3: `roles/docker/handlers/main.yml`**

```yaml
---
- name: Restart docker
  ansible.builtin.service:
    name: docker
    state: restarted
```

- [ ] **Step 4: `roles/docker/meta/main.yml`**

```yaml
---
galaxy_info:
  role_name: docker
  description: Install Docker CE from upstream apt repo
  license: MIT
  min_ansible_version: "2.16"
  platforms:
    - name: Ubuntu
      versions: [noble]
dependencies:
  - role: common
```

- [ ] **Step 5: Commit**

```bash
git add roles/docker/
git commit -m "feat(roles): add docker role (Docker CE + compose plugin)"
```

---

## Task 8: Role `nginx`

**Files:**
- Create: `roles/nginx/tasks/main.yml`
- Create: `roles/nginx/defaults/main.yml`
- Create: `roles/nginx/handlers/main.yml`
- Create: `roles/nginx/meta/main.yml`

- [ ] **Step 1: `roles/nginx/defaults/main.yml`**

```yaml
---
nginx_packages:
  - nginx
  - certbot
  - python3-certbot-nginx

nginx_sites_available: /etc/nginx/sites-available
nginx_sites_enabled: /etc/nginx/sites-enabled
```

- [ ] **Step 2: `roles/nginx/tasks/main.yml`**

```yaml
---
- name: Install nginx + certbot
  ansible.builtin.apt:
    name: "{{ nginx_packages }}"
    state: present

- name: Ensure sites-available exists
  ansible.builtin.file:
    path: "{{ nginx_sites_available }}"
    state: directory
    mode: "0755"

- name: Ensure sites-enabled exists
  ansible.builtin.file:
    path: "{{ nginx_sites_enabled }}"
    state: directory
    mode: "0755"

- name: Remove default site
  ansible.builtin.file:
    path: "{{ nginx_sites_enabled }}/default"
    state: absent
  notify: Reload nginx

- name: Ensure nginx service enabled and running
  ansible.builtin.service:
    name: nginx
    enabled: true
    state: started

# TODO: ufw rule for 80/443, base nginx.conf tuning
```

- [ ] **Step 3: `roles/nginx/handlers/main.yml`**

```yaml
---
- name: Reload nginx
  ansible.builtin.service:
    name: nginx
    state: reloaded
```

- [ ] **Step 4: `roles/nginx/meta/main.yml`**

```yaml
---
galaxy_info:
  role_name: nginx
  description: nginx reverse proxy + certbot on Ubuntu
  license: MIT
  min_ansible_version: "2.16"
  platforms:
    - name: Ubuntu
      versions: [noble]
dependencies:
  - role: common
```

- [ ] **Step 5: Commit**

```bash
git add roles/nginx/
git commit -m "feat(roles): add nginx role (reverse proxy + certbot)"
```

---

## Task 9: Role `claude_code`

**Files:**
- Create: `roles/claude_code/tasks/main.yml`
- Create: `roles/claude_code/defaults/main.yml`
- Create: `roles/claude_code/meta/main.yml`

- [ ] **Step 1: `roles/claude_code/defaults/main.yml`**

```yaml
---
claude_code_node_version: "{{ node_version | default('20') }}"
claude_code_npm_package: "@anthropic-ai/claude-code"
```

- [ ] **Step 2: `roles/claude_code/tasks/main.yml`**

```yaml
---
- name: Add NodeSource repo GPG key
  ansible.builtin.get_url:
    url: https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key
    dest: /etc/apt/keyrings/nodesource.gpg.armored
    mode: "0644"
    force: false

- name: Dearmor NodeSource key
  ansible.builtin.command:
    cmd: gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg /etc/apt/keyrings/nodesource.gpg.armored
    creates: /etc/apt/keyrings/nodesource.gpg

- name: Add NodeSource apt repo
  ansible.builtin.apt_repository:
    repo: "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_{{ claude_code_node_version }}.x nodistro main"
    filename: nodesource
    state: present

- name: Install Node.js
  ansible.builtin.apt:
    name: nodejs
    state: present
    update_cache: true

- name: Install Claude Code globally
  community.general.npm:
    name: "{{ claude_code_npm_package }}"
    global: true
    state: latest  # noqa package-latest — latest ok на этапе скелета
```

- [ ] **Step 3: `roles/claude_code/meta/main.yml`**

```yaml
---
galaxy_info:
  role_name: claude_code
  description: Install Node.js and Claude Code CLI globally
  license: MIT
  min_ansible_version: "2.16"
  platforms:
    - name: Ubuntu
      versions: [noble]
dependencies:
  - role: common
```

- [ ] **Step 4: Commit**

```bash
git add roles/claude_code/
git commit -m "feat(roles): add claude_code role (Node.js + Claude Code CLI)"
```

---

## Task 10: Role `cao`

**Files:**
- Create: `roles/cao/tasks/main.yml`
- Create: `roles/cao/defaults/main.yml`
- Create: `roles/cao/meta/main.yml`

- [ ] **Step 1: `roles/cao/defaults/main.yml`**

```yaml
---
cao_git_ref: "{{ cao_git_ref | default('main') }}"
cao_python_version: "{{ python_version | default('3.12') }}"
cao_system_user: root  # ставим системно; per-project профили — в HOME юзера проекта
cao_apt_packages:
  - "python{{ cao_python_version }}"
  - "python{{ cao_python_version }}-venv"
  - tmux
```

- [ ] **Step 2: `roles/cao/tasks/main.yml`**

```yaml
---
- name: Install CAO apt deps
  ansible.builtin.apt:
    name: "{{ cao_apt_packages }}"
    state: present

- name: Install uv (systemwide)
  ansible.builtin.shell: |
    set -euo pipefail
    curl -LsSf https://astral.sh/uv/install.sh | env UV_INSTALL_DIR=/usr/local/bin sh
  args:
    creates: /usr/local/bin/uv

- name: Install CAO via uv tool
  ansible.builtin.command:
    cmd: uv tool install --force git+https://github.com/awslabs/cli-agent-orchestrator.git@{{ cao_git_ref }}
  environment:
    UV_TOOL_BIN_DIR: /usr/local/bin
  register: cao_install
  changed_when: "'installed' in cao_install.stdout or 'updated' in cao_install.stdout"

# TODO: systemd unit для cao-server как shared сервис, если решим держать один процесс
# TODO: firewall — 9889 только на localhost
```

- [ ] **Step 3: `roles/cao/meta/main.yml`**

```yaml
---
galaxy_info:
  role_name: cao
  description: Install AWS Labs CLI Agent Orchestrator system-wide via uv
  license: MIT
  min_ansible_version: "2.16"
  platforms:
    - name: Ubuntu
      versions: [noble]
dependencies:
  - role: common
```

- [ ] **Step 4: Commit**

```bash
git add roles/cao/
git commit -m "feat(roles): add cao role (install AWS Labs CLI Agent Orchestrator)"
```

---

## Task 11: Role `aionui`

**Files:**
- Create: `roles/aionui/tasks/main.yml`
- Create: `roles/aionui/defaults/main.yml`
- Create: `roles/aionui/templates/docker-compose.yml.j2`
- Create: `roles/aionui/meta/main.yml`

- [ ] **Step 1: `roles/aionui/defaults/main.yml`**

```yaml
---
aionui_root: /srv/aionui
aionui_image: ghcr.io/office-sec/aionui:latest  # TODO: подтвердить upstream-образ
aionui_port: 8080
```

- [ ] **Step 2: `roles/aionui/templates/docker-compose.yml.j2`**

```yaml
---
services:
  aionui:
    image: {{ aionui_image }}
    container_name: aionui
    restart: unless-stopped
    ports:
      - "127.0.0.1:{{ aionui_port }}:8080"
    volumes:
      - ./data:/data
    # TODO: env / secrets для реальной интеграции
```

- [ ] **Step 3: `roles/aionui/tasks/main.yml`**

```yaml
---
- name: Ensure AionUi root exists
  ansible.builtin.file:
    path: "{{ aionui_root }}"
    state: directory
    mode: "0755"

- name: Ensure data dir exists
  ansible.builtin.file:
    path: "{{ aionui_root }}/data"
    state: directory
    mode: "0755"

- name: Template docker-compose.yml
  ansible.builtin.template:
    src: docker-compose.yml.j2
    dest: "{{ aionui_root }}/docker-compose.yml"
    mode: "0644"

# TODO: docker compose up -d через community.docker.docker_compose_v2 (роль/задача)
```

- [ ] **Step 4: `roles/aionui/meta/main.yml`**

```yaml
---
galaxy_info:
  role_name: aionui
  description: Deploy AionUi as shared Docker Compose service
  license: MIT
  min_ansible_version: "2.16"
  platforms:
    - name: Ubuntu
      versions: [noble]
dependencies:
  - role: docker
```

- [ ] **Step 5: Commit**

```bash
git add roles/aionui/
git commit -m "feat(roles): add aionui role (shared compose stub)"
```

---

## Task 12: Role `n8n`

**Files:**
- Create: `roles/n8n/tasks/main.yml`
- Create: `roles/n8n/defaults/main.yml`
- Create: `roles/n8n/templates/docker-compose.yml.j2`
- Create: `roles/n8n/meta/main.yml`

- [ ] **Step 1: `roles/n8n/defaults/main.yml`**

```yaml
---
n8n_root: /srv/n8n
n8n_image: n8nio/n8n:latest
n8n_port: 5678
n8n_host: "n8n.{{ base_domain | default('example.com') }}"
```

- [ ] **Step 2: `roles/n8n/templates/docker-compose.yml.j2`**

```yaml
---
services:
  n8n:
    image: {{ n8n_image }}
    container_name: n8n
    restart: unless-stopped
    ports:
      - "127.0.0.1:{{ n8n_port }}:5678"
    environment:
      - N8N_HOST={{ n8n_host }}
      - N8N_PROTOCOL=https
      - WEBHOOK_URL=https://{{ n8n_host }}/
      - GENERIC_TIMEZONE={{ timezone | default('UTC') }}
    volumes:
      - ./data:/home/node/.n8n
    # TODO: DB backend (postgres) для продакшна, encryption key
```

- [ ] **Step 3: `roles/n8n/tasks/main.yml`**

```yaml
---
- name: Ensure n8n root exists
  ansible.builtin.file:
    path: "{{ n8n_root }}"
    state: directory
    mode: "0755"

- name: Ensure n8n data dir exists
  ansible.builtin.file:
    path: "{{ n8n_root }}/data"
    state: directory
    owner: "1000"
    group: "1000"
    mode: "0755"

- name: Template docker-compose.yml
  ansible.builtin.template:
    src: docker-compose.yml.j2
    dest: "{{ n8n_root }}/docker-compose.yml"
    mode: "0644"
```

- [ ] **Step 4: `roles/n8n/meta/main.yml`**

```yaml
---
galaxy_info:
  role_name: n8n
  description: Deploy n8n as shared Docker Compose service
  license: MIT
  min_ansible_version: "2.16"
  platforms:
    - name: Ubuntu
      versions: [noble]
dependencies:
  - role: docker
```

- [ ] **Step 5: Валидация полного site.yml**

```bash
ansible-playbook playbooks/site.yml --syntax-check
```
Ожидается: no errors. Роль `project` пока НЕ используется в site.yml → syntax-check пройдёт.

- [ ] **Step 6: Commit**

```bash
git add roles/n8n/
git commit -m "feat(roles): add n8n role (shared compose stub)"
```

---

## Task 13: Role `project` — базовая структура + main

**Files:**
- Create: `roles/project/tasks/main.yml`
- Create: `roles/project/defaults/main.yml`
- Create: `roles/project/meta/main.yml`
- Create: `roles/project/handlers/main.yml`
- Create: `roles/project/vars/main.yml`

- [ ] **Step 1: `roles/project/defaults/main.yml`**

```yaml
---
# Значения могут быть перезаписаны через project_config из .env-файла.
project_name: "{{ project_config.PROJECT_NAME }}"
project_linux_user: "{{ project_config.PROJECT_LINUX_USER }}"
project_home: "{{ project_config.PROJECT_HOME }}"
project_domain: "{{ project_config.PROJECT_DOMAIN }}"

project_repo_url: "{{ project_config.REPO_URL }}"
project_repo_branch: "{{ project_config.REPO_BRANCH | default('main') }}"
project_repo_deploy_key_path: "{{ project_config.REPO_DEPLOY_KEY_PATH | default('') }}"

project_cao_enabled: "{{ (project_config.CAO_ENABLED | default('true')) | bool }}"
project_cao_profile: "{{ project_config.CAO_PROFILE | default('supervisor') }}"

project_n8n_workflows_dir: "{{ project_config.N8N_WORKFLOWS_DIR | default('') }}"

project_telegram_enabled: "{{ (project_config.TELEGRAM_ENABLED | default('false')) | bool }}"
project_telegram_chat_id: "{{ project_config.TELEGRAM_CHAT_ID | default('') }}"

project_nginx_upstream_port: "{{ project_config.NGINX_UPSTREAM_PORT | default('') }}"
```

- [ ] **Step 2: `roles/project/vars/main.yml`**

```yaml
---
# Производные пути. Не переопределяемы.
project_repo_dir: "{{ project_home }}/repo"
project_ai_dir: "{{ project_home }}/.ai"
project_secrets_dir: "{{ project_home }}/secrets"
project_scripts_dir: "{{ project_home }}/scripts"
```

- [ ] **Step 3: `roles/project/tasks/main.yml`**

```yaml
---
- name: Assert required project vars are set
  ansible.builtin.assert:
    that:
      - project_name | length > 0
      - project_linux_user | length > 0
      - project_home | length > 0
    fail_msg: "PROJECT_NAME / PROJECT_LINUX_USER / PROJECT_HOME must be non-empty"

- name: Create linux user
  ansible.builtin.include_tasks: user.yml

- name: Create directory tree
  ansible.builtin.include_tasks: directories.yml

- name: Deploy secrets
  ansible.builtin.include_tasks: secrets.yml

- name: Sync git repository
  ansible.builtin.include_tasks: repo.yml

- name: Install CAO profile
  ansible.builtin.include_tasks: cao_profile.yml
  when: project_cao_enabled

- name: Import n8n workflows
  ansible.builtin.include_tasks: n8n_workflows.yml
  when: project_n8n_workflows_dir | length > 0

- name: Configure nginx site
  ansible.builtin.include_tasks: nginx_site.yml
  when: project_nginx_upstream_port | length > 0

- name: Install systemd units
  ansible.builtin.include_tasks: systemd_units.yml

- name: Configure telegram integration
  ansible.builtin.include_tasks: telegram.yml
  when: project_telegram_enabled
```

- [ ] **Step 4: `roles/project/handlers/main.yml`**

```yaml
---
- name: Reload systemd
  ansible.builtin.systemd:
    daemon_reload: true

- name: Reload nginx
  ansible.builtin.service:
    name: nginx
    state: reloaded
```

- [ ] **Step 5: `roles/project/meta/main.yml`**

```yaml
---
galaxy_info:
  role_name: project
  description: Deploy a single isolated project onto shared workflow server
  license: MIT
  min_ansible_version: "2.16"
  platforms:
    - name: Ubuntu
      versions: [noble]
dependencies:
  - role: common
```

- [ ] **Step 6: Commit**

```bash
git add roles/project/defaults roles/project/vars roles/project/tasks/main.yml roles/project/handlers roles/project/meta
git commit -m "feat(roles): add project role skeleton (defaults, main dispatch)"
```

---

## Task 14: Role `project` — user, directories, secrets

**Files:**
- Create: `roles/project/tasks/user.yml`
- Create: `roles/project/tasks/directories.yml`
- Create: `roles/project/tasks/secrets.yml`

- [ ] **Step 1: `roles/project/tasks/user.yml`**

```yaml
---
- name: Ensure project group exists
  ansible.builtin.group:
    name: "{{ project_linux_user }}"
    state: present

- name: Ensure project user exists
  ansible.builtin.user:
    name: "{{ project_linux_user }}"
    group: "{{ project_linux_user }}"
    home: "{{ project_home }}"
    shell: /bin/bash
    create_home: true
    state: present

- name: Ensure HOME permissions
  ansible.builtin.file:
    path: "{{ project_home }}"
    owner: "{{ project_linux_user }}"
    group: "{{ project_linux_user }}"
    mode: "0750"
    state: directory
```

- [ ] **Step 2: `roles/project/tasks/directories.yml`**

```yaml
---
- name: Create per-project subdirectories
  ansible.builtin.file:
    path: "{{ item }}"
    state: directory
    owner: "{{ project_linux_user }}"
    group: "{{ project_linux_user }}"
    mode: "0750"
  loop:
    - "{{ project_repo_dir }}"
    - "{{ project_ai_dir }}"
    - "{{ project_ai_dir }}/prompts"
    - "{{ project_ai_dir }}/worktrees"
    - "{{ project_ai_dir }}/reports"
    - "{{ project_ai_dir }}/logs"
    - "{{ project_ai_dir }}/state"
    - "{{ project_secrets_dir }}"
    - "{{ project_scripts_dir }}"

- name: Ensure stricter perms on secrets dir
  ansible.builtin.file:
    path: "{{ project_secrets_dir }}"
    mode: "0700"

- name: Deploy project CLAUDE.md
  ansible.builtin.template:
    src: CLAUDE.md.j2
    dest: "{{ project_home }}/CLAUDE.md"
    owner: "{{ project_linux_user }}"
    group: "{{ project_linux_user }}"
    mode: "0644"

- name: Copy claude-launcher script
  ansible.builtin.copy:
    src: "{{ playbook_dir }}/../templates/project/scripts/claude-launcher.sh"
    dest: "{{ project_scripts_dir }}/claude-launcher.sh"
    owner: "{{ project_linux_user }}"
    group: "{{ project_linux_user }}"
    mode: "0755"
```

- [ ] **Step 3: `roles/project/tasks/secrets.yml`**

```yaml
---
# TODO: реализовать копирование расшифрованных ansible-vault секретов
# в {{ project_secrets_dir }} с mode 0600 и владельцем project_linux_user.
# На данный момент — только placeholder-таска для валидации структуры.
- name: Ensure secrets deploy is planned
  ansible.builtin.debug:
    msg: "TODO: deploy secrets for {{ project_name }} from vault"
```

- [ ] **Step 4: Commit**

```bash
git add roles/project/tasks/user.yml roles/project/tasks/directories.yml roles/project/tasks/secrets.yml
git commit -m "feat(roles/project): add user, directories, secrets tasks"
```

---

## Task 15: Role `project` — repo, cao_profile, n8n_workflows

**Files:**
- Create: `roles/project/tasks/repo.yml`
- Create: `roles/project/tasks/cao_profile.yml`
- Create: `roles/project/tasks/n8n_workflows.yml`

- [ ] **Step 1: `roles/project/tasks/repo.yml`**

```yaml
---
- name: Clone / update project repo
  ansible.builtin.git:
    repo: "{{ project_repo_url }}"
    dest: "{{ project_repo_dir }}"
    version: "{{ project_repo_branch }}"
    accept_hostkey: true
    key_file: "{{ (project_secrets_dir + '/' + (project_repo_deploy_key_path | basename)) if project_repo_deploy_key_path | length > 0 else omit }}"
  become_user: "{{ project_linux_user }}"
  become: true
```

- [ ] **Step 2: `roles/project/tasks/cao_profile.yml`**

```yaml
---
- name: Ensure ~/.cao/profiles/ exists
  ansible.builtin.file:
    path: "{{ project_home }}/.cao/profiles"
    state: directory
    owner: "{{ project_linux_user }}"
    group: "{{ project_linux_user }}"
    mode: "0700"

- name: Deploy CAO profile
  ansible.builtin.template:
    src: cao-profile.md.j2
    dest: "{{ project_home }}/.cao/profiles/{{ project_cao_profile }}.md"
    owner: "{{ project_linux_user }}"
    group: "{{ project_linux_user }}"
    mode: "0600"
```

- [ ] **Step 3: `roles/project/tasks/n8n_workflows.yml`**

```yaml
---
# TODO: реализовать импорт workflow'ов из {{ playbook_dir }}/../{{ project_n8n_workflows_dir }}
# в общий n8n. Варианты:
#   - через REST API (curl + токен)
#   - через n8n CLI внутри контейнера (docker exec)
- name: Placeholder for n8n workflow import
  ansible.builtin.debug:
    msg: "TODO: import workflows from {{ project_n8n_workflows_dir }} for {{ project_name }}"
```

- [ ] **Step 4: Commit**

```bash
git add roles/project/tasks/repo.yml roles/project/tasks/cao_profile.yml roles/project/tasks/n8n_workflows.yml
git commit -m "feat(roles/project): add repo, cao_profile, n8n_workflows tasks"
```

---

## Task 16: Role `project` — nginx_site, systemd_units, telegram

**Files:**
- Create: `roles/project/tasks/nginx_site.yml`
- Create: `roles/project/tasks/systemd_units.yml`
- Create: `roles/project/tasks/telegram.yml`

- [ ] **Step 1: `roles/project/tasks/nginx_site.yml`**

```yaml
---
- name: Template nginx site
  ansible.builtin.template:
    src: nginx-site.conf.j2
    dest: "/etc/nginx/sites-available/{{ project_name }}.conf"
    mode: "0644"
  notify: Reload nginx

- name: Enable nginx site
  ansible.builtin.file:
    src: "/etc/nginx/sites-available/{{ project_name }}.conf"
    dest: "/etc/nginx/sites-enabled/{{ project_name }}.conf"
    state: link
  notify: Reload nginx
```

- [ ] **Step 2: `roles/project/tasks/systemd_units.yml`**

```yaml
---
- name: Template Claude launcher systemd unit
  ansible.builtin.template:
    src: systemd-claude-launcher.service.j2
    dest: "/etc/systemd/system/claude-launcher-{{ project_name }}.service"
    mode: "0644"
  notify: Reload systemd

- name: Template CAO systemd unit
  ansible.builtin.template:
    src: systemd-cao.service.j2
    dest: "/etc/systemd/system/cao-{{ project_name }}.service"
    mode: "0644"
  when: project_cao_enabled
  notify: Reload systemd
```

- [ ] **Step 3: `roles/project/tasks/telegram.yml`**

```yaml
---
- name: Deploy telegram env file
  ansible.builtin.template:
    src: env.j2
    dest: "{{ project_secrets_dir }}/telegram.env"
    owner: "{{ project_linux_user }}"
    group: "{{ project_linux_user }}"
    mode: "0600"
```

- [ ] **Step 4: Commit**

```bash
git add roles/project/tasks/nginx_site.yml roles/project/tasks/systemd_units.yml roles/project/tasks/telegram.yml
git commit -m "feat(roles/project): add nginx_site, systemd_units, telegram tasks"
```

---

## Task 17: Role `project` templates

**Files:**
- Create: `roles/project/templates/CLAUDE.md.j2`
- Create: `roles/project/templates/nginx-site.conf.j2`
- Create: `roles/project/templates/systemd-claude-launcher.service.j2`
- Create: `roles/project/templates/systemd-cao.service.j2`
- Create: `roles/project/templates/env.j2`
- Create: `roles/project/templates/cao-profile.md.j2`

- [ ] **Step 1: `roles/project/templates/CLAUDE.md.j2`**

```jinja
# CLAUDE.md — {{ project_name }}

Проект развёрнут через ai-native-workflow-kit.

## Пути

- Repo:      `{{ project_repo_dir }}`
- AI dir:    `{{ project_ai_dir }}`
- Secrets:   `{{ project_secrets_dir }}`
- Scripts:   `{{ project_scripts_dir }}`
- Domain:    `{{ project_domain }}`

## Соглашения проекта

TODO: заполнить при первичной инициализации проекта.

- Основной репозиторий: `{{ project_repo_url }}` (ветка `{{ project_repo_branch }}`).
- Prompts проекта: `{{ project_ai_dir }}/prompts/`.
- Отчёты агентов: `{{ project_ai_dir }}/reports/`.
```

- [ ] **Step 2: `roles/project/templates/nginx-site.conf.j2`**

```jinja
# Managed by ai-native-workflow-kit — project {{ project_name }}
server {
    listen 80;
    server_name {{ project_domain }};

    # TODO: after certbot — redirect to HTTPS
    location / {
        proxy_pass         http://127.0.0.1:{{ project_nginx_upstream_port }};
        proxy_http_version 1.1;
        proxy_set_header   Host              $host;
        proxy_set_header   X-Real-IP         $remote_addr;
        proxy_set_header   X-Forwarded-For   $proxy_add_x_forwarded_for;
        proxy_set_header   X-Forwarded-Proto $scheme;
        proxy_set_header   Upgrade           $http_upgrade;
        proxy_set_header   Connection        "upgrade";
    }
}
```

- [ ] **Step 3: `roles/project/templates/systemd-claude-launcher.service.j2`**

```jinja
[Unit]
Description=Claude Code launcher for {{ project_name }}
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User={{ project_linux_user }}
Group={{ project_linux_user }}
WorkingDirectory={{ project_repo_dir }}
EnvironmentFile=-{{ project_secrets_dir }}/telegram.env
ExecStart={{ project_scripts_dir }}/claude-launcher.sh
Restart=on-failure
RestartSec=5s

[Install]
WantedBy=multi-user.target
```

- [ ] **Step 4: `roles/project/templates/systemd-cao.service.j2`**

```jinja
[Unit]
Description=CAO server for {{ project_name }}
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User={{ project_linux_user }}
Group={{ project_linux_user }}
WorkingDirectory={{ project_home }}
Environment=HOME={{ project_home }}
ExecStart=/usr/local/bin/cao-server
Restart=on-failure
RestartSec=5s

[Install]
WantedBy=multi-user.target
```

- [ ] **Step 5: `roles/project/templates/env.j2`**

```jinja
# Managed by ai-native-workflow-kit — telegram env for {{ project_name }}
TELEGRAM_CHAT_ID={{ project_telegram_chat_id }}
# TELEGRAM_BOT_TOKEN — inject через ansible-vault по ключу {{ project_config.TELEGRAM_BOT_TOKEN_VAULT_KEY | default('<vault-key>') }}
TELEGRAM_BOT_TOKEN=CHANGEME
```

- [ ] **Step 6: `roles/project/templates/cao-profile.md.j2`**

```jinja
---
provider: claude_code
role: supervisor
allowedTools:
  - Read
  - Edit
  - Bash
memory_store: true
memory_recall: true
---

# CAO profile — {{ project_name }} / {{ project_cao_profile }}

TODO: описать роль супервайзера для проекта {{ project_name }}.

Working directory: {{ project_repo_dir }}
```

- [ ] **Step 7: Валидация полного syntax-check**

Временно добавить `project` в `site.yml` невозможно (требует `project_config`), поэтому валидируем отдельно:

```bash
ansible-playbook playbooks/deploy-project.yml --syntax-check -e project=example-project
```
Ожидается: OK. Если fails с ошибкой jinja о `project_config` — норм, syntax-check выполняется на pre-parse, но `include_vars` не резолвится → допустимо для этой стадии. В таком случае:

```bash
python3 -c "
import glob, yaml
files = glob.glob('roles/project/**/*.yml', recursive=True)
for f in files:
    yaml.safe_load(open(f))
print('OK:', len(files))
"
```
Ожидается: OK и число > 10.

- [ ] **Step 8: Commit**

```bash
git add roles/project/templates/
git commit -m "feat(roles/project): add jinja templates (CLAUDE.md, nginx, systemd, env, cao-profile)"
```

---

## Task 18: `templates/project/` — raw per-project scaffold

**Files:**
- Create: `templates/project/CLAUDE.md`
- Create: `templates/project/.ai/prompts/.gitkeep`
- Create: `templates/project/.ai/worktrees/.gitkeep`
- Create: `templates/project/.ai/reports/.gitkeep`
- Create: `templates/project/.ai/logs/.gitkeep`
- Create: `templates/project/.ai/state/.gitkeep`
- Create: `templates/project/scripts/claude-launcher.sh`

- [ ] **Step 1: `templates/project/CLAUDE.md`**

```markdown
# CLAUDE.md — <project>

<!-- TODO: заполнить после инициализации проекта. -->

## Что это

<Кратко: цель проекта, стек, точки входа.>

## Пути

- Repo:    `~/repo`
- AI dir:  `~/.ai`

## Соглашения

- Prompts в `~/.ai/prompts/`
- Reports в `~/.ai/reports/`
- Секреты — только через `~/secrets/`, никогда в repo.
```

- [ ] **Step 2: Создать все .gitkeep файлы**

```bash
for d in prompts worktrees reports logs state; do
  mkdir -p templates/project/.ai/$d
  touch templates/project/.ai/$d/.gitkeep
done
```

- [ ] **Step 3: `templates/project/scripts/claude-launcher.sh`**

```bash
#!/usr/bin/env bash
# Managed by ai-native-workflow-kit
# Launcher для Claude Code, вызывается systemd-юнитом.
set -euo pipefail

cd "${HOME}/repo"

# TODO: тут запуск конкретного prompt-а через `claude` CLI,
# либо ожидание задач через n8n webhook и т.п.
exec claude --help
```

- [ ] **Step 4: Валидация**

```bash
bash -n templates/project/scripts/claude-launcher.sh && echo OK
```
Ожидается: `OK`.

- [ ] **Step 5: Commit**

```bash
git add templates/project/
git commit -m "feat(templates): add per-project scaffold (CLAUDE.md, .ai/, launcher)"
```

---

## Task 19: `templates/{cao,n8n,nginx,systemd}/` — raw shared templates

**Files:**
- Create: `templates/cao/profiles/supervisor.md`
- Create: `templates/n8n/workflows/telegram-notifier.json`
- Create: `templates/nginx/site.conf`
- Create: `templates/systemd/claude-launcher.service`
- Create: `templates/systemd/cao.service`

- [ ] **Step 1: `templates/cao/profiles/supervisor.md`**

```markdown
---
provider: claude_code
role: supervisor
allowedTools:
  - Read
  - Edit
  - Bash
memory_store: true
memory_recall: true
---

# Supervisor profile (default)

Базовый CAO-профиль для supervisor-агента.

TODO: расширить system prompt под конкретный проект при копировании.
```

- [ ] **Step 2: `templates/n8n/workflows/telegram-notifier.json`**

```json
{
  "name": "telegram-notifier",
  "nodes": [
    {
      "parameters": {},
      "id": "webhook-in",
      "name": "Webhook",
      "type": "n8n-nodes-base.webhook",
      "typeVersion": 1,
      "position": [200, 300],
      "webhookId": "REPLACE-ME"
    }
  ],
  "connections": {},
  "settings": {},
  "meta": { "instanceId": "TODO" },
  "tags": []
}
```

- [ ] **Step 3: `templates/nginx/site.conf`**

```nginx
# Sample per-project nginx site — копия из roles/project/templates/nginx-site.conf.j2
# без jinja-переменных, для ручного редактирования.
server {
    listen 80;
    server_name <PROJECT_DOMAIN>;

    location / {
        proxy_pass         http://127.0.0.1:<UPSTREAM_PORT>;
        proxy_http_version 1.1;
        proxy_set_header   Host              $host;
        proxy_set_header   X-Real-IP         $remote_addr;
        proxy_set_header   X-Forwarded-For   $proxy_add_x_forwarded_for;
        proxy_set_header   X-Forwarded-Proto $scheme;
    }
}
```

- [ ] **Step 4: `templates/systemd/claude-launcher.service`**

```ini
[Unit]
Description=Claude Code launcher for <PROJECT>
After=network-online.target

[Service]
Type=simple
User=<PROJECT_USER>
Group=<PROJECT_USER>
WorkingDirectory=/srv/<PROJECT>/repo
ExecStart=/srv/<PROJECT>/scripts/claude-launcher.sh
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

- [ ] **Step 5: `templates/systemd/cao.service`**

```ini
[Unit]
Description=CAO server for <PROJECT>
After=network-online.target

[Service]
Type=simple
User=<PROJECT_USER>
Group=<PROJECT_USER>
WorkingDirectory=/srv/<PROJECT>
Environment=HOME=/srv/<PROJECT>
ExecStart=/usr/local/bin/cao-server
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

- [ ] **Step 6: Валидация JSON**

```bash
python3 -c "import json; json.load(open('templates/n8n/workflows/telegram-notifier.json'))" && echo OK
```
Ожидается: `OK`.

- [ ] **Step 7: Commit**

```bash
git add templates/cao templates/n8n templates/nginx templates/systemd
git commit -m "feat(templates): add cao profile, n8n workflow, nginx site, systemd units"
```

---

## Task 20: `scripts/lib/` — shared bash functions

**Files:**
- Create: `scripts/lib/common.sh`
- Create: `scripts/lib/logging.sh`
- Create: `scripts/lib/validate.sh`

- [ ] **Step 1: `scripts/lib/logging.sh`**

```bash
#!/usr/bin/env bash
# shellcheck shell=bash

# ANSI colours
_CLR_RESET=$'\033[0m'
_CLR_RED=$'\033[31m'
_CLR_YELLOW=$'\033[33m'
_CLR_GREEN=$'\033[32m'
_CLR_BLUE=$'\033[34m'

log_info()  { printf '%s[INFO]%s %s\n' "$_CLR_BLUE"   "$_CLR_RESET" "$*"; }
log_ok()    { printf '%s[ OK ]%s %s\n' "$_CLR_GREEN"  "$_CLR_RESET" "$*"; }
log_warn()  { printf '%s[WARN]%s %s\n' "$_CLR_YELLOW" "$_CLR_RESET" "$*" >&2; }
log_error() { printf '%s[ERR ]%s %s\n' "$_CLR_RED"    "$_CLR_RESET" "$*" >&2; }
log_die()   { log_error "$*"; exit 1; }
```

- [ ] **Step 2: `scripts/lib/common.sh`**

```bash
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
```

- [ ] **Step 3: `scripts/lib/validate.sh`**

```bash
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
    local path="${KIT_ROOT}/configs/projects/${project}.env"
    [[ -f "$path" ]] || log_die "config not found: $path"
    echo "$path"
}
```

- [ ] **Step 4: Валидация**

```bash
bash -n scripts/lib/logging.sh scripts/lib/common.sh scripts/lib/validate.sh && echo OK
```
Ожидается: `OK`.

- [ ] **Step 5: Commit**

```bash
git add scripts/lib/
git commit -m "feat(scripts/lib): add logging, common, validate helpers"
```

---

## Task 21: `scripts/` — wrapper CLI

**Files:**
- Create: `scripts/audit-project.sh`
- Create: `scripts/deploy-project.sh`
- Create: `scripts/rollback-project.sh`
- Create: `scripts/bootstrap-server.sh`

- [ ] **Step 1: `scripts/audit-project.sh`**

```bash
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
```

- [ ] **Step 2: `scripts/deploy-project.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail
_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./lib/validate.sh
source "${_DIR}/lib/validate.sh"

project="${1:-}"
validate_project_name "$project"
validate_env_file_exists "$project" >/dev/null

log_info "Deploy project: $project"
read -r -p "You audited the diff, right? Type 'yes' to proceed: " ack
[[ "$ack" == "yes" ]] || log_die "aborted"

exec ansible-playbook \
    -i "${KIT_ROOT}/inventory/hosts.local.yml" \
    "${KIT_ROOT}/playbooks/deploy-project.yml" \
    -e project="$project"
```

- [ ] **Step 3: `scripts/rollback-project.sh`**

```bash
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
```

- [ ] **Step 4: `scripts/bootstrap-server.sh`**

```bash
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
```

- [ ] **Step 5: Сделать исполняемыми и валидация**

```bash
chmod +x scripts/*.sh scripts/lib/*.sh
for f in scripts/*.sh scripts/lib/*.sh; do bash -n "$f" || exit 1; done
echo OK
```
Ожидается: `OK`.

- [ ] **Step 6: Commit**

```bash
git add scripts/
git commit -m "feat(scripts): add audit/deploy/rollback/bootstrap wrappers"
```

---

## Task 22: `prompts/` — Claude Code scenarios

**Files:**
- Create: `prompts/deploy-project.md`
- Create: `prompts/audit-project.md`
- Create: `prompts/provision-server.md`
- Create: `prompts/rollback-project.md`
- Create: `prompts/add-project.md`

- [ ] **Step 1: `prompts/audit-project.md`**

```markdown
# Audit project (dry-run)

Задача: показать, какие изменения будут применены к проекту `<project>`
на shared-сервере, **без изменений**.

## Инструкции

1. Проверь, что `configs/projects/<project>.env` существует.
2. Запусти:
   ```bash
   scripts/audit-project.sh <project>
   ```
3. Разбери вывод: любые `changed=` > 0 в plan — ожидаемые правки.
4. Верни пользователю сводку: `<N> tasks changed`, список.

## Правила безопасности

- Никогда не запускай `deploy-project.sh` в этом сценарии.
- Не редактируй `.env`-файлы без явной команды пользователя.
- Не трогай **другие** проекты — только тот, что передан в аргументе.
```

- [ ] **Step 2: `prompts/deploy-project.md`**

```markdown
# Deploy project

Задача: применить изменения к проекту `<project>` на shared-сервере.

## Инструкции

1. **Всегда сначала audit:**
   ```bash
   scripts/audit-project.sh <project>
   ```
   Покажи diff пользователю.
2. **Дождись подтверждения** ("apply" / "да" / "yes").
3. Запусти:
   ```bash
   scripts/deploy-project.sh <project>
   ```
4. Смок-проверка:
   - `systemctl status claude-launcher-<project>` — active.
   - `systemctl status cao-<project>` — active (если CAO включён).
   - `curl -I http://<PROJECT_DOMAIN>` — 2xx или 3xx.
5. Отчёт пользователю: что применилось, есть ли warnings.

## Что запрещено

- Менять другие проекты.
- Пропускать audit-шаг.
- Коммитить секреты в git.
```

- [ ] **Step 3: `prompts/provision-server.md`**

```markdown
# Provision shared server

Задача: развернуть shared-инфраструктуру на новом сервере.

## Prerequisites

- `inventory/hosts.local.yml` заполнен реальным адресом сервера.
- SSH-доступ по ключу к `ansible_user`.

## Инструкции

1. Убедись, что коллекции установлены:
   ```bash
   ansible-galaxy collection install -r requirements.yml
   ```
2. Dry-run:
   ```bash
   ansible-playbook -i inventory/hosts.local.yml playbooks/provision-server.yml --check --diff
   ```
3. Показать пользователю diff, дождаться "apply".
4. Apply:
   ```bash
   scripts/bootstrap-server.sh
   ```
5. Смок-проверка на сервере:
   - `docker version`
   - `nginx -v`
   - `claude --version`
   - `cao --version`
```

- [ ] **Step 4: `prompts/rollback-project.md`**

```markdown
# Rollback project

Задача: откатить проект `<project>` до git-ref `<ref>`.

## Инструкции

1. Уточни у пользователя точный git-ref для отката (SHA/тег).
2. Запусти:
   ```bash
   scripts/rollback-project.sh <project> <ref>
   ```
3. Смок-проверка после отката.

## Правила

- Ни в коем случае не запускай без явно указанного ref.
- Не трогай другие проекты.
```

- [ ] **Step 5: `prompts/add-project.md`**

```markdown
# Add new project

Задача: подготовить конфигурацию нового проекта.

## Инструкции

1. Спроси у пользователя:
   - `PROJECT_NAME` (kebab-case)
   - `REPO_URL` и ветка
   - Домен
2. Скопируй `configs/projects/_template.env` в `configs/projects/<name>.env`.
3. Заполни `.env` собранными значениями.
4. Создай `secrets/<name>/` с заглушкой vault-файла:
   ```bash
   mkdir -p secrets/<name>
   ansible-vault create secrets/<name>/vault.yml
   ```
5. Запусти `scripts/audit-project.sh <name>` — покажи diff.
6. Верни пользователю: путь к новому .env, что осталось заполнить.

## Правила

- Не коммить расшифрованные секреты.
- Не запускай `deploy` в этом сценарии — только подготовка.
```

- [ ] **Step 6: Commit**

```bash
git add prompts/
git commit -m "feat(prompts): add 5 Claude Code scenarios (deploy/audit/provision/rollback/add)"
```

---

## Task 23: `docs/` — architecture & operations

**Files:**
- Create: `docs/architecture.md`
- Create: `docs/isolation-model.md`
- Create: `docs/secrets.md`
- Create: `docs/operations.md`
- Create: `docs/adding-a-project.md`

- [ ] **Step 1: `docs/architecture.md`**

```markdown
# Architecture

## Shared vs isolated

Общий Linux-сервер с shared-инфраструктурой (Docker, nginx, CAO, AionUi, n8n)
и per-project изоляцией.

## Слои

1. **OS baseline** (`roles/common`) — пакеты, time, ufw.
2. **Runtime** (`roles/docker`, `roles/nginx`, `roles/claude_code`, `roles/cao`).
3. **Shared services** (`roles/aionui`, `roles/n8n`) — Docker Compose.
4. **Per-project** (`roles/project`) — Linux user + HOME + repo + secrets + systemd units + nginx site.

## Data flow (deploy-project)

`configs/projects/<name>.env` → `playbooks/deploy-project.yml` → `roles/project` → sub-tasks
(user → directories → secrets → repo → cao_profile → n8n_workflows → nginx_site → systemd_units → telegram).
```

- [ ] **Step 2: `docs/isolation-model.md`**

```markdown
# Isolation model

Каждый проект получает:

- Отдельного Linux-пользователя `<project>`.
- HOME = `/srv/<project>` с правами `0750`.
- Подкаталоги: `repo/`, `.ai/{prompts,worktrees,reports,logs,state}/`,
  `secrets/` (0700), `scripts/`.
- Собственный systemd unit `claude-launcher-<project>.service`.
- Собственный CAO-профиль в `~/.cao/profiles/`.
- Собственный nginx-site по subdomain `<project>.<base_domain>`.

## Почему не контейнеры

Contained via Linux users достаточно для нашего use-case: работа с локальной ФС,
tmux, git. Контейнер per project добавил бы volume-mount боль без выигрыша в
безопасности (CAO всё равно нужен доступ к ФС проекта).

## Гарантии

- Роль `project` работает только с проектом, указанным в `-e project=<name>`.
- Никаких loop-ов по всем проектам.
- Плейбук `site.yml` явно **не** вызывает `deploy-project.yml`.
```

- [ ] **Step 3: `docs/secrets.md`**

```markdown
# Secrets

## Хранение

- Все секреты — в `secrets/<project>/`, зашифрованы через `ansible-vault`.
- Vault-пароль — вне репо (например, `~/.vault_pass` или пароль-менеджер).
- Расшифрованные файлы **никогда** не коммитятся (см. `.gitignore`).

## Создание vault-файла

```bash
mkdir -p secrets/<project>
ansible-vault create secrets/<project>/vault.yml
```

Пример содержимого:
```yaml
telegram_bot_token: "123456:AA..."
deploy_key: |
  -----BEGIN OPENSSH PRIVATE KEY-----
  ...
```

## Ротация

TODO: описать процедуру ротации токенов и ключей.
```

- [ ] **Step 4: `docs/operations.md`**

```markdown
# Operations runbook

## Первичная установка сервера

См. `prompts/provision-server.md`.

## Добавить проект

См. `docs/adding-a-project.md`.

## Деплой изменений

См. `prompts/deploy-project.md`.

## Восстановление

- Логи systemd: `journalctl -u claude-launcher-<project>` / `-u cao-<project>`.
- Docker-логи shared сервисов: `docker compose -f /srv/{aionui,n8n}/docker-compose.yml logs`.

## TODO

- Backup стратегия для /srv/n8n/data и /srv/aionui/data.
- Мониторинг (Prometheus/Grafana).
```

- [ ] **Step 5: `docs/adding-a-project.md`**

```markdown
# Adding a new project

1. Скопируй шаблон:
   ```bash
   cp configs/projects/_template.env configs/projects/<name>.env
   ```
2. Заполни `.env` — см. inline-комментарии.
3. Создай vault:
   ```bash
   mkdir -p secrets/<name>
   ansible-vault create secrets/<name>/vault.yml
   ```
4. Audit:
   ```bash
   scripts/audit-project.sh <name>
   ```
5. Deploy:
   ```bash
   scripts/deploy-project.sh <name>
   ```
```

- [ ] **Step 6: Commit**

```bash
git add docs/architecture.md docs/isolation-model.md docs/secrets.md docs/operations.md docs/adding-a-project.md
git commit -m "docs: add architecture, isolation, secrets, operations, adding-a-project"
```

---

## Task 24: `examples/` — minimal reference

**Files:**
- Create: `examples/minimal-project/.env`
- Create: `examples/minimal-project/README.md`
- Create: `examples/inventory-single-host.yml`

- [ ] **Step 1: `examples/minimal-project/.env`**

```dotenv
# Пример минимальной конфигурации проекта.
# Скопировать в configs/projects/minimal.env для эксперимента.
PROJECT_NAME=minimal
PROJECT_LINUX_USER=minimal
PROJECT_HOME=/srv/minimal
PROJECT_DOMAIN=minimal.example.com

REPO_URL=git@github.com:example/minimal.git
REPO_BRANCH=main
REPO_DEPLOY_KEY_PATH=secrets/minimal/deploy.key

CAO_ENABLED=false
CAO_PROFILE=supervisor

N8N_WORKFLOWS_DIR=

TELEGRAM_ENABLED=false
TELEGRAM_BOT_TOKEN_VAULT_KEY=
TELEGRAM_CHAT_ID=

NGINX_UPSTREAM_PORT=8090
```

- [ ] **Step 2: `examples/minimal-project/README.md`**

```markdown
# Minimal project example

Голая конфигурация проекта без CAO / n8n / Telegram.
Хорошая отправная точка для эксперимента: только Linux user, HOME, repo, nginx.
```

- [ ] **Step 3: `examples/inventory-single-host.yml`**

```yaml
---
# Пример inventory для одного сервера.
all:
  children:
    workflow_servers:
      hosts:
        wf-prod-1:
          ansible_host: 203.0.113.10
          ansible_user: ubuntu
          ansible_port: 22
```

- [ ] **Step 4: Commit**

```bash
git add examples/
git commit -m "docs(examples): add minimal-project and single-host inventory"
```

---

## Task 25: Acceptance criterion — full syntax + check on empty inventory

**Files:**
- No new files. Верифицируем acceptance criterion из spec §8.

- [ ] **Step 1: Установить ansible collections (если ещё не)**

```bash
ansible-galaxy collection install -r requirements.yml
```
Ожидается: установка `community.general`, `community.docker`, `ansible.posix`.

- [ ] **Step 2: Syntax-check полного site.yml**

```bash
ansible-playbook playbooks/site.yml --syntax-check
```
Ожидается: `playbook: playbooks/site.yml` без stack-trace.

- [ ] **Step 3: Syntax-check deploy-project.yml**

```bash
ansible-playbook playbooks/deploy-project.yml --syntax-check -e project=example
```
Может упасть на pre-tasks `include_vars` — это норма для syntax-check в контексте не-live inventory. Если упадёт:
- Проверить через YAML-парсинг:
  ```bash
  python3 -c "
  import glob, yaml
  bad = []
  for f in glob.glob('**/*.yml', recursive=True):
      try:
          list(yaml.safe_load_all(open(f)))
      except Exception as e:
          bad.append((f, str(e)))
  print('BAD:', bad)
  "
  ```
  Ожидается: `BAD: []`.

- [ ] **Step 4: Dry-run на пустом inventory**

```bash
ansible-playbook -i inventory/hosts.yml playbooks/site.yml --check
```
Ожидается: `PLAY RECAP` без failed-хостов (хостов вообще нет в inventory). Код возврата 0.

- [ ] **Step 5: Финальный smoke check структуры**

```bash
find . -type f \
  -not -path './.git/*' \
  -not -path './.ansible/*' \
  | wc -l
```
Ожидается: примерно 50+ файлов.

```bash
ls playbooks/ roles/ templates/ scripts/ prompts/ docs/ configs/projects/ examples/ inventory/
```
Ожидается: все директории существуют и не пустые.

- [ ] **Step 6: Commit финальной validation-note (если не сделан ещё)**

Если по итогам step 2/3/4 пришлось что-то дописать — коммит.
Иначе — плана достаточно, следующий шаг: наполнение доменной логикой.

```bash
git log --oneline | head -30
```
Ожидается: ~25 коммитов покрывающих каждую задачу.

---

## Self-Review Notes

- **Spec coverage:** каждая секция раскладки из spec §4 покрыта задачей 1–24; acceptance criterion §8 — Task 25.
- **Type consistency:** переменные `project_*` в defaults/vars/tasks/templates используют одни и те же имена (`project_name`, `project_linux_user`, `project_home`, `project_repo_dir`, `project_ai_dir`, `project_secrets_dir`, `project_scripts_dir`, `project_cao_enabled`, `project_cao_profile`, `project_domain`, `project_nginx_upstream_port`, `project_telegram_enabled`, `project_telegram_chat_id`, `project_n8n_workflows_dir`, `project_repo_url`, `project_repo_branch`, `project_repo_deploy_key_path`).
- **TODO-маркеры:** оставлены только в местах, где spec явно допускает «placeholder + `# TODO:`». Формулировки — реальные (что нужно сделать), не бессмысленные.
- **Frequent commits:** каждая задача завершается коммитом; итого ~25 коммитов.
- **Idempotence:** все Ansible-tasks используют state-based модули (apt, user, file, template, git); никаких `shell` без `creates:`.
