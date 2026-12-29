#!/usr/bin/env sh
# Установка ZERA для OpenCode. Существующий конфиг не перезаписывается.
set -eu

REPO="https://github.com/dmegabyte/ZERA.git"
TARGET="${CONFIG_DIR:-$HOME/.config/opencode}"
MODEL=""
usage() {
  cat <<'HELP'
Установка ZERA для OpenCode.
  --dir PATH     каталог установки (по умолчанию ~/.config/opencode)
  --model NAME   модель в формате provider/model
  --zera         включён по умолчанию
  -h, --help     справка
HELP
}
while [ $# -gt 0 ]; do
  case "$1" in
    --zera) shift ;;
    --dir|--model)
      [ $# -ge 2 ] || { echo "Для $1 требуется значение." >&2; exit 2; }
      if [ "$1" = --dir ]; then TARGET="$2"; else MODEL="$2"; fi
      shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Неизвестный параметр: $1" >&2; exit 2 ;;
  esac
done
if [ -n "$MODEL" ] && ! printf '%s\n' "$MODEL" | grep -Eq '^[A-Za-z0-9._/-]+$'; then
  echo "Недопустимое имя модели." >&2; exit 2
fi
command -v git >/dev/null 2>&1 || { echo "Нужен git." >&2; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "Нужен python3." >&2; exit 1; }
if [ -f "$TARGET" ]; then
  echo "$TARGET — файл, а не каталог." >&2; exit 1
fi
if [ -e "$TARGET/.git" ]; then
  url="$(git -C "$TARGET" remote get-url origin 2>/dev/null || true)"
  case "$url" in
    https://github.com/dmegabyte/ZERA|https://github.com/dmegabyte/ZERA.git|git@github.com:dmegabyte/ZERA.git|https://github.com/dmegabyte/chati-zera|https://github.com/dmegabyte/chati-zera.git|git@github.com:dmegabyte/chati-zera.git)
      if [ ! -f "$TARGET/opencode.jsonc" ] || [ ! -f "$TARGET/AGENTS.local.md" ]; then
        echo "Установка в $TARGET не завершена. Проверьте файлы и запустите bootstrap вручную." >&2
        exit 1
      fi
      echo "Установка уже существует: $TARGET. Файлы не изменены; обновление выполните вручную."
      exit 0 ;;
    *) echo "В $TARGET находится другой git-репозиторий. Укажите --dir PATH." >&2; exit 1 ;;
  esac
elif [ -e "$TARGET" ] && [ -n "$(ls -A "$TARGET" 2>/dev/null || true)" ]; then
  echo "Каталог $TARGET не пуст. Укажите --dir PATH." >&2; exit 1
fi
mkdir -p "$(dirname "$TARGET")"
git clone "$REPO" "$TARGET"
bash "$TARGET/scripts/bootstrap.sh"
if [ -n "$MODEL" ]; then
  sed -i "s|^[[:space:]]*// \"model\": \"<provider>/<model>\",|  \"model\": \"$MODEL\",|" "$TARGET/opencode.jsonc"
fi
echo "Готово: $TARGET. Настройте модель и вход через opencode auth login."
