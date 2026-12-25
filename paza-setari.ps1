# Paza: hook plus reguli de refuz, doar in folderul acesta
param([string]$r = $PSScriptRoot)
$ErrorActionPreference = 'Stop'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$bunExe = (& bun -e 'console.log(process.execPath)').Trim()
$file = "$r\.claude\settings.local.json"
$cfg = Get-Content $file -Raw | ConvertFrom-Json
$hook = @{ type = 'command'; command = $bunExe.Replace('\', '/'); args = @("$r\paza.js".Replace('\', '/')) }
$mem = @{ type = 'command'; command = $hook.command; args = @("$r\memorie.js".Replace('\', '/')) }
$cfg | Add-Member -Force -NotePropertyName hooks -NotePropertyValue @{ PreToolUse = @(@{ matcher = '*'; hooks = @($hook) })
    Stop = @(@{ hooks = @($mem) }); SessionStart = @(@{ hooks = @($mem) }) }
$tg = 'mcp__plugin_telegram_telegram__'
$allow = "${tg}reply", "${tg}react", 'Agent'
$deny = 'Bash', 'PowerShell', 'Write', 'Edit', 'NotebookEdit', 'WebFetch', 'WebSearch', 'Skill', 'Monitor', 'Read(./state/**)'
$cfg | Add-Member -Force -NotePropertyName permissions -NotePropertyValue @{ allow = $allow; deny = $deny }
# Instructiunile personale ale proprietarului nu intra in Claude-ul din grup (se incarcau daca kit-ul e sub folderul lui)
$acasa = $env:USERPROFILE.Replace('\', '/')
$excluse = foreach ($p in "$acasa/.claude/**", "$acasa/CLAUDE.md", "$acasa/CLAUDE.local.md") { $p; $p.Replace('/', '\') }
$cfg | Add-Member -Force -NotePropertyName claudeMdExcludes -NotePropertyValue @($excluse)
[IO.File]::WriteAllText($file, ($cfg | ConvertTo-Json -Depth 8), $utf8)
