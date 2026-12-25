$ErrorActionPreference = 'Stop'
$r = $PSScriptRoot
if (-not (Test-Path "$r\.claude\settings.local.json")) { throw 'Ruleaza intai INSTALEAZA.bat' }
$env:TELEGRAM_STATE_DIR = "$r\state"
$env:BUN_INSTALL_CACHE_DIR = "$r\cache"
# Fara Gmail, Drive si ceilalti conectori in sesiunea de grup
$env:ENABLE_CLAUDEAI_MCP_SERVERS = 'false'
Set-Location $r
# --setting-sources: nu incarca setarile si instructiunile tale personale
$a = @('--channels', 'plugin:telegram@claude-plugins-official', '--permission-mode', 'default',
    '--setting-sources', 'project,local', '-n', 'Telegram: grup Claude')
$snow = "$env:USERPROFILE\.claude\skills\ninsoare"
if (Test-Path $snow) { $a += @('--plugin-dir', $snow) }
& claude @a @args
