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
