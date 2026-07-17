# Adding a new project

1. Скопируй шаблон:
   ```bash
   cp configs/projects/_template.yml configs/projects/<name>.yml
   ```
2. Заполни `.yml` — см. inline-комментарии.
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
