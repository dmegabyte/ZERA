#!/usr/bin/env bash
# Создаёт локальные файлы из шаблонов; существующие файлы не меняет.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [ ! -f "$root/opencode.jsonc" ]; then
  ROOT="$root" python3 -c 'import json, os, pathlib; root=pathlib.Path(os.environ["ROOT"]); text=(root / "templates/opencode.wsl.jsonc").read_text(encoding="utf-8"); esc=lambda s: json.dumps(s, ensure_ascii=False)[1:-1]; (root / "opencode.jsonc").write_text(text.replace("{{CONFIG_DIR}}", esc(root.as_posix())).replace("{{HOME}}", esc(os.path.expanduser("~"))), encoding="utf-8")'
  echo "created: opencode.jsonc"
else
  echo "skip: opencode.jsonc already exists"
fi
if [ ! -f "$root/AGENTS.local.md" ]; then
  cp "$root/templates/AGENTS.local.wsl.md" "$root/AGENTS.local.md"
  echo "created: AGENTS.local.md"
else
  echo "skip: AGENTS.local.md already exists"
fi
echo 'Выберите модель в opencode.jsonc или в OpenCode через /model.'
