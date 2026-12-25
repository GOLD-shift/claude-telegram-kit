$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$r = $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)

Write-Host @"
Ce urmeaza sa fac pe acest PC, daca esti de acord:
 1. Instalez ce lipseste: Claude Code (de la claude.ai) si Bun (cam 40 MB, de la github.com/oven-sh).
 2. Instalez pluginul oficial de Telegram, doar pentru folderul acesta.
 3. Pastrez in folderul acesta cheia botului tau si pun paza pe Claude-ul din grup.
 4. Deschid invitatia in grupul de Telegram (apesi tu Join).
 5. Pun pe Desktop scurtatura 'Claude in grup' si pornesc fereastra.
Fereastra se vede si in aplicatia Claude de pe contul tau (Remote Control), unde poti urmari grupul.
La fiecare pornire trimit in grup un mesaj ca esti online, cu proiectele tale.

Claude-ul din grup raspunde cu text (fara sa te mai intrebe) si citeste doar din folderul comun.
Merge pe Haiku; la intrebari grele cheama singur un ajutor pe Sonnet, care consuma mai mult.
Nu ruleaza comenzi, nu scrie fisiere, nu are Gmail sau Drive. Nu exista limita de raspunsuri.
Oricine e in grup ii poate scrie, iar raspunsurile consuma din limita ta de Claude.
"@
if ((Read-Host 'Continui cu instalarea? (da/nu)').Trim().ToLower() -ne 'da') { Write-Host 'Nu am schimbat nimic.'; exit }

# 1. Claude Code, logare, Bun
$bin = "$env:USERPROFILE\.local\bin"
New-Item -ItemType Directory -Force $bin | Out-Null
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if ($userPath -notlike "*$bin*") { [Environment]::SetEnvironmentVariable('Path', "$userPath;$bin", 'User') }
if ($env:Path -notlike "*$bin*") { $env:Path += ";$bin" }

if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    Write-Host 'Instalez Claude Code...'
    powershell -NoProfile -ExecutionPolicy Bypass -Command 'irm https://claude.ai/install.ps1 | iex'
    if (-not (Get-Command claude -ErrorAction SilentlyContinue)) { throw 'Claude Code nu s-a instalat. Trimite o poza lui Stelian.' }
}
if ((& claude auth status | Out-String) -notmatch '"loggedIn":\s*true') {
    Write-Host 'Se deschide browserul: logheaza-te cu contul tau Claude.'
    & claude auth login
    if ($LASTEXITCODE -ne 0) { throw 'Logarea nu a reusit. Ruleaza din nou INSTALEAZA.bat.' }
}

if (-not (Get-Command bun -ErrorAction SilentlyContinue)) {
    Write-Host 'Descarc Bun...'
    $tmp = "$r\bun\dl"
    New-Item -ItemType Directory -Force $tmp | Out-Null
    Invoke-WebRequest 'https://github.com/oven-sh/bun/releases/latest/download/bun-windows-x64.zip' -OutFile "$tmp\bun.zip" -UseBasicParsing
    Expand-Archive "$tmp\bun.zip" $tmp -Force
    Move-Item "$tmp\bun-windows-x64\bun.exe" "$r\bun\bun.exe" -Force
    Remove-Item $tmp -Recurse -Force
    [IO.File]::WriteAllText("$bin\bun.cmd", "@rem claude-telegram-kit`r`n@`"$r\bun\bun.exe`" %*`r`n", [Text.Encoding]::Default)
}
$bunExe = (& bun -e 'console.log(process.execPath)').Trim()

# 2. Cheia botului (vine in pachet; altfel o cere)
New-Item -ItemType Directory -Force "$r\state" | Out-Null
if (-not (Test-Path "$r\state\.env")) {
    $token = (Read-Host 'Lipeste cheia botului tau de la BotFather').Trim()
    [IO.File]::WriteAllText("$r\state\.env", "TELEGRAM_BOT_TOKEN=$token`n", $utf8)
}

# 3. Pluginul oficial de Telegram, doar pentru folderul acesta
Set-Location $r
try { claude plugin marketplace add anthropics/claude-plugins-official | Out-Null } catch {}
claude plugin install telegram@claude-plugins-official --scope local
if ($LASTEXITCODE -ne 0) { throw 'Instalarea pluginului a esuat.' }

# Paza: hook plus reguli de refuz, doar in folderul acesta
$file = "$r\.claude\settings.local.json"
$cfg = Get-Content $file -Raw | ConvertFrom-Json
$hook = @{ type = 'command'; command = $bunExe.Replace('\', '/'); args = @("$r\paza.js".Replace('\', '/')) }
$cfg | Add-Member -Force -NotePropertyName hooks -NotePropertyValue @{ PreToolUse = @(@{ matcher = '*'; hooks = @($hook) }) }
$tg = 'mcp__plugin_telegram_telegram__'
$allow = "${tg}reply", "${tg}react", 'Agent'
$deny = 'Bash', 'PowerShell', 'Write', 'Edit', 'NotebookEdit', 'WebFetch', 'WebSearch', 'Skill', 'Monitor', 'Read(./state/**)'
$cfg | Add-Member -Force -NotePropertyName permissions -NotePropertyValue @{ allow = $allow; deny = $deny }
[IO.File]::WriteAllText($file, ($cfg | ConvertTo-Json -Depth 8), $utf8)

# 4. Grupul, scurtatura si pornire
if (Test-Path "$r\invitatie.txt") {
    Start-Process (Get-Content "$r\invitatie.txt" -TotalCount 1).Trim()
    Read-Host 'Intra in grup din Telegram (Join), apoi apasa Enter' | Out-Null
}
$lnk = (New-Object -ComObject WScript.Shell).CreateShortcut("$([Environment]::GetFolderPath('Desktop'))\Claude in grup.lnk")
$lnk.TargetPath = "$r\PORNESTE.bat"
$lnk.WorkingDirectory = $r
$lnk.Save()
Write-Host 'Instalat. Pornesc. Daca intreaba daca ai incredere in folder, raspunde da.'
& "$r\porneste.ps1"
