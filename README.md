# ZERA для OpenCode

Zero Entropy Architecture (ZERA) помогает поддерживать инструкции и структуру
репозитория в порядке: постоянные правила остаются в инструкциях, процедуры
живут в скиллах, а структуру проверяют тесты.

## Установка

Понадобятся Git и [OpenCode](https://opencode.ai/docs/). Для Linux или WSL
также нужны Bash, Python 3 и curl, для Windows — PowerShell.

Linux / WSL

```sh
curl -fsSL https://raw.githubusercontent.com/dmegabyte/ZERA/main/install.sh | sh
```

Windows

```powershell
irm https://raw.githubusercontent.com/dmegabyte/ZERA/main/install.ps1 | iex
```

При чистой установке репозиторий клонируется в `~/.config/opencode`
(`%USERPROFILE%\.config\opencode` на Windows). Установщик создаёт
`opencode.jsonc` и `AGENTS.local.md` из шаблонов. В конфиге подключаются
`core-rules.md`, `ZERA.md` и `AGENTS.local.md`. Скилл `zera-cleanup`
доступен по требованию. OpenCode использует выбранного вами агента.

После установки войдите в провайдера моделей через `opencode auth login`,
выберите модель в OpenCode или задайте её в `opencode.jsonc`.
Проверьте запуск командой:

```sh
opencode run "Ответь одним словом OK"
```

## Из чего состоит ZERA

| Файл | Назначение |
|---|---|
| [ZERA.md](ZERA.md) | Пять инвариантов для правил и структуры репозитория |
| [core-rules.md](core-rules.md) | Требование опираться на документацию, MCP-поиск или веб и ссылаться на источник |
| [skills/zera-cleanup/SKILL.md](skills/zera-cleanup/SKILL.md) | Перенос скриптов, обновление путей и автоматическая проверка структуры |

## Существующая установка

Установщик сохраняет существующие файлы конфигурации. Если вы уже настроили
OpenCode, используйте [инструкцию для своего конфига](docs/customize.md#существующий-конфиг-opencode).

Обновляйте клон ZERA вручную из каталога, куда его установили. Если это старая
установка с переключёнными профилями, сначала верните её файлы прежней командой
`python3 scripts/profile.py --restore`, затем проверьте `git status` и сохраните
свои изменения и конфигурацию. Для стандартного пути на Linux / WSL:

```sh
git -C ~/.config/opencode pull --ff-only
```

`opencode.jsonc` и `AGENTS.local.md` хранятся локально. Изменения шаблонов
переносите в эти файлы вручную. После обновления старой установки удалите из
своего `opencode.jsonc` ссылки на удалённые `style.md` и старого агента, а также
путь к удалённому плагину, если он там есть. Удалите `default_agent` только если
в нём был старый агент этого проекта; остальные настройки и плагины сохраните.
Подключите `core-rules.md` и `ZERA.md`, как описано в инструкции по настройке.

## Документация

- [Инварианты ZERA с примерами](docs/zera.md)
- [Как OpenCode подключает ZERA](docs/architecture.md)
- [Настройка OpenCode](docs/customize.md)
- [Когда применять zera-cleanup](docs/skills.md)
- [Участие в проекте](CONTRIBUTING.md)
- [Лицензия MIT](LICENSE)
