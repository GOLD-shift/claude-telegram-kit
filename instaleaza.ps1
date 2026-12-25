$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$r = $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)

if (-not (Get-Command claude -ErrorAction SilentlyContinue)) { throw 'Instaleaza intai Claude Code si logheaza-te.' }

# 1. Bun (programul care ruleaza pluginul de Telegram)
if (-not (Get-Command bun -ErrorAction SilentlyContinue)) {
    Write-Host 'Descarc Bun (cam 40 MB)...'
    $tmp = "$r\bun\dl"
    New-Item -ItemType Directory -Force $tmp | Out-Null
    Invoke-WebRequest 'https://github.com/oven-sh/bun/releases/latest/download/bun-windows-x64.zip' -OutFile "$tmp\bun.zip" -UseBasicParsing
    Expand-Archive "$tmp\bun.zip" $tmp -Force
    Move-Item "$tmp\bun-windows-x64\bun.exe" "$r\bun\bun.exe" -Force
    Remove-Item $tmp -Recurse -Force
    $bin = "$env:USERPROFILE\.local\bin"
    New-Item -ItemType Directory -Force $bin | Out-Null
    [IO.File]::WriteAllText("$bin\bun.cmd", "@rem claude-telegram-kit`r`n@`"$r\bun\bun.exe`" %*`r`n", [Text.Encoding]::Default)
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    if ($userPath -notlike "*$bin*") { [Environment]::SetEnvironmentVariable('Path', "$userPath;$bin", 'User') }
    if ($env:Path -notlike "*$bin*") { $env:Path += ";$bin" }
}
$bunExe = (& bun -e 'console.log(process.execPath)').Trim()

# 2. Cheia botului si grupul
New-Item -ItemType Directory -Force "$r\state" | Out-Null
if (-not (Test-Path "$r\state\.env")) {
    $token = (Read-Host 'Lipeste cheia botului tau de la BotFather').Trim()
    $me = Invoke-RestMethod "https://api.telegram.org/bot$token/getMe"
    Write-Host "Bot: @$($me.result.username)"
    [IO.File]::WriteAllText("$r\state\.env", "TELEGRAM_BOT_TOKEN=$token`n", $utf8)
}
$group = (Get-Content "$r\grup.txt" -TotalCount 1).Trim()
# "allowlist" cu lista goala: nimeni nu poate scrie in privat. "disabled" ar bloca si grupul.
$access = @{ dmPolicy = 'allowlist'; allowFrom = @(); pending = @{}; groups = @{ $group = @{ requireMention = $true; allowFrom = @() } } }
[IO.File]::WriteAllText("$r\state\access.json", ($access | ConvertTo-Json -Depth 5), $utf8)

# 3. Pluginul oficial de Telegram, doar pentru folderul acesta
Set-Location $r
try { claude plugin marketplace add anthropics/claude-plugins-official | Out-Null } catch {}
claude plugin install telegram@claude-plugins-official --scope local
if ($LASTEXITCODE -ne 0) { throw 'Instalarea pluginului a esuat.' }

# 4. Paza: hook plus reguli de refuz, doar in folderul acesta
$file = "$r\.claude\settings.local.json"
$cfg = Get-Content $file -Raw | ConvertFrom-Json
$hook = @{ type = 'command'; command = $bunExe.Replace('\', '/'); args = @("$r\paza.js".Replace('\', '/')) }
$cfg | Add-Member -Force -NotePropertyName hooks -NotePropertyValue @{ PreToolUse = @(@{ matcher = '*'; hooks = @($hook) }) }
$deny = 'Bash', 'PowerShell', 'Write', 'Edit', 'NotebookEdit', 'WebFetch', 'WebSearch', 'Agent', 'Skill', 'Monitor'
$cfg | Add-Member -Force -NotePropertyName permissions -NotePropertyValue @{ deny = $deny }
[IO.File]::WriteAllText($file, ($cfg | ConvertTo-Json -Depth 8), $utf8)

Write-Host 'Gata. Porneste cu PORNESTE.bat'
