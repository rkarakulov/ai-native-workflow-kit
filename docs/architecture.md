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
