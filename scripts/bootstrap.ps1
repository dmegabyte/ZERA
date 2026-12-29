# Создаёт локальные файлы из шаблонов, не меняя существующие.
$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Split-Path -Parent $PSScriptRoot)).Path
$cfg = $root -replace '\\', '/'
if (-not (Test-Path "$root\opencode.jsonc")) {
  $text = (Get-Content "$root\templates\opencode.windows.jsonc" -Raw).Replace('{{CONFIG_DIR}}', $cfg).Replace('{{HOME_WIN}}', $env:USERPROFILE)
  [IO.File]::WriteAllText("$root\opencode.jsonc", $text, [Text.UTF8Encoding]::new($false))
  Write-Host "created: opencode.jsonc"
} else { Write-Host "skip: opencode.jsonc already exists" }
if (-not (Test-Path "$root\AGENTS.local.md")) {
  $local = (Get-Content "$root\templates\AGENTS.local.windows.md" -Raw).Replace('<user>', $env:USERNAME)
  [IO.File]::WriteAllText("$root\AGENTS.local.md", $local, [Text.UTF8Encoding]::new($false))
  Write-Host "created: AGENTS.local.md"
} else { Write-Host "skip: AGENTS.local.md already exists" }
Write-Host "Выберите модель в opencode.jsonc или в OpenCode через /model."
