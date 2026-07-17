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
