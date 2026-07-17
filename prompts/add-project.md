# Add new project

Задача: подготовить конфигурацию нового проекта.

## Инструкции

1. Спроси у пользователя:
   - `PROJECT_NAME` (kebab-case)
   - `REPO_URL` и ветка
   - Домен
2. Скопируй `configs/projects/_template.yml` в `configs/projects/<name>.yml`.
3. Заполни `.yml` собранными значениями.
4. Создай `secrets/<name>/` с заглушкой vault-файла:
   ```bash
   mkdir -p secrets/<name>
   ansible-vault create secrets/<name>/vault.yml
   ```
5. Запусти `scripts/audit-project.sh <name>` — покажи diff.
6. Верни пользователю: путь к новому .yml, что осталось заполнить.

## Правила

- Не коммить расшифрованные секреты.
- Не запускай `deploy` в этом сценарии — только подготовка.
