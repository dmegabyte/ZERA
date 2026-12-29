#!/usr/bin/env python3
"""Проверка локальных ссылок, скиллов и шаблонов конфигурации ZERA."""
import json
import re
import sys
from pathlib import Path

root = Path(__file__).resolve().parent.parent
errors = []
for path in root.rglob('*.md'):
    if '.git' in path.parts:
        continue
    text = path.read_text(encoding='utf-8')
    for match in re.finditer(r'\[[^\]]*\]\(([^)]+)\)', text):
        target = match.group(1).split('#')[0]
        if target and not target.startswith(('http://', 'https://', 'mailto:')) and not (path.parent / target).exists():
            errors.append(f'{path.relative_to(root)}: ссылка не найдена: {target}')
for name in ('ZERA.md', 'core-rules.md', 'skills/zera-cleanup/SKILL.md'):
    if not (root / name).is_file():
        errors.append(f'нет обязательного файла: {name}')
for path in (root / 'skills').rglob('SKILL.md'):
    text = path.read_text(encoding='utf-8')
    if not text.startswith('---\n') or 'description:' not in text.split('---', 2)[1]:
        errors.append(f'{path.relative_to(root)}: нет frontmatter с description')
for path in (root / 'templates').glob('*.jsonc'):
    text = re.sub(r'^\s*//.*$', '', path.read_text(encoding='utf-8'), flags=re.M)
    text = re.sub(r',(\s*[}\]])', r'\1', text)
    try:
        config = json.loads(text)
    except ValueError as exc:
        errors.append(f'{path.relative_to(root)}: невалидный JSON: {exc}')
        continue
    expected = ['{{CONFIG_DIR}}/core-rules.md', '{{CONFIG_DIR}}/ZERA.md', '{{CONFIG_DIR}}/AGENTS.local.md']
    if config.get('instructions') != expected or 'default_agent' in config:
        errors.append(f'{path.relative_to(root)}: неверный состав инструкций ZERA')
if errors:
    print('\n'.join(errors))
    sys.exit(1)
print('ok: ссылки, скилл, шаблоны ZERA')
