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
