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
