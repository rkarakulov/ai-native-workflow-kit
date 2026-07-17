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
