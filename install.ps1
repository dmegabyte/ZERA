# Установка ZERA для OpenCode; существующий конфиг не перезаписывается.
param(
  [string]$Dir = "$env:USERPROFILE\.config\opencode",
  [string]$Model,
  [switch]$Zera
)
$ErrorActionPreference = "Stop"
$Repo = "https://github.com/dmegabyte/ZERA.git"
if ($Model -and $Model -notmatch '^[A-Za-z0-9._/-]+$') { throw "Недопустимое имя модели." }
if (Test-Path $Dir -PathType Leaf) { throw "$Dir — файл, а не каталог." }
if (Test-Path "$Dir\.git") {
  $url = git -C $Dir remote get-url origin
  if ($url -notin @('https://github.com/dmegabyte/ZERA', 'https://github.com/dmegabyte/ZERA.git', 'git@github.com:dmegabyte/ZERA.git', 'https://github.com/dmegabyte/chati-zera', 'https://github.com/dmegabyte/chati-zera.git', 'git@github.com:dmegabyte/chati-zera.git')) {
    throw "В $Dir находится другой git-репозиторий. Укажите -Dir PATH."
  }
  if (-not (Test-Path "$Dir\opencode.jsonc") -or -not (Test-Path "$Dir\AGENTS.local.md")) { throw "Установка в $Dir не завершена. Проверьте файлы и запустите bootstrap вручную." }
  Write-Host "Установка уже существует: $Dir. Файлы не изменены; обновление выполните вручную."
  return
}
if ((Test-Path $Dir) -and ((Get-ChildItem $Dir -Force | Measure-Object).Count -gt 0)) { throw "Каталог $Dir не пуст. Укажите -Dir PATH." }
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Dir) | Out-Null
git clone $Repo $Dir
if ($LASTEXITCODE -ne 0) { throw "Не удалось клонировать ZERA." }
& "$Dir\scripts\bootstrap.ps1"
if ($Model) {
  $path = "$Dir\opencode.jsonc"
  $text = Get-Content $path -Raw
  $new = $text -replace '(?m)^\s*// "model": "<provider>/<model>",', "  `"model`": `"$Model`","
  [IO.File]::WriteAllText($path, $new, [Text.UTF8Encoding]::new($false))
}
Write-Host "Готово: $Dir. Настройте модель и вход через opencode auth login."
