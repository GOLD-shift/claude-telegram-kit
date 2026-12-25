$ErrorActionPreference = 'Stop'
$r = $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$bin = "$env:USERPROFILE\.local\bin"
if ($env:Path -notlike "*$bin*") { $env:Path += ";$bin" }
if (-not (Test-Path "$r\.claude\settings.local.json")) { throw 'Ruleaza intai INSTALEAZA.bat' }

# Versiune noua pe GitHub? Te intreb inainte sa o instalez.
if (& "$r\actualizeaza.ps1" $r) { & "$r\paza-setari.ps1" $r; & "$r\porneste.ps1" @args; return }

# Raspunsurile sunt aprobate automat, deci paza trebuie sa mearga inainte de pornire
$hook = (Get-Content "$r\.claude\settings.local.json" -Raw | ConvertFrom-Json).hooks.PreToolUse[0].hooks[0]
$probe = '{"tool_name":"Bash","tool_input":{}}' | & $hook.command $hook.args[0]
if ("$probe" -notmatch '"deny"') { throw 'Paza nu merge. Ruleaza din nou INSTALEAZA.bat' }

# Proiectele tale (le schimbi in comun\proiecte.txt)
$projFile = "$r\comun\proiecte.txt"
if (-not (Test-Path $projFile)) {
    $in = Read-Host 'La ce proiecte lucrezi impreuna cu ceilalti? (separate prin virgula; Enter daca niciunul)'
    [IO.File]::WriteAllText($projFile, $in, $utf8)
}
# Notitele botului stau in comun\memorie; cu acordul tau, o copie ajunge si in Obsidian
$obsFile = "$r\comun\obsidian.txt"
if (-not (Test-Path $obsFile)) {
    $dest = ''
    $cfgObs = "$env:APPDATA\obsidian\obsidian.json"
    if (Test-Path $cfgObs) {
        $vaults = (Get-Content $cfgObs -Raw -Encoding UTF8 | ConvertFrom-Json).vaults.PSObject.Properties.Value
        $vault = @($vaults | Sort-Object @{e = { [bool]$_.open } }, ts -Descending | Where-Object { Test-Path $_.path })[0]
        if ($vault) {
            $q = "Botul tine notite despre ce discutati in grup (jurnal si roadmap). Pun o copie si in Obsidian, in '$($vault.path)\Claude grup'? (da/nu)"
            if ((Read-Host $q).Trim().ToLower() -eq 'da') { $dest = "$($vault.path)\Claude grup" }
        }
    }
    [IO.File]::WriteAllText($obsFile, $dest, $utf8)
}

$projects = @("$(Get-Content $projFile -Raw)" -split '[,\r\n]+' |
    ForEach-Object { ($_.Trim().ToLower() -replace '[^a-z0-9_]+', '_').Trim('_') } |
    Where-Object { $_ -and $_ -ne 'ai' } | Select-Object -Unique)

# Cine te trezeste: @botul_tau, raspuns la mesajul tau, #ai, #proiectul_tau
# "allowlist" cu lista goala: nimeni nu poate scrie in privat. "disabled" ar bloca si grupul.
$group = (Get-Content "$r\grup.txt" -TotalCount 1).Trim()
$pattern = '(^|\s)#(' + ((@('ai') + $projects) -join '|') + ')(?!\w)'
$access = @{ dmPolicy = 'allowlist'; allowFrom = @(); pending = @{}; mentionPatterns = @($pattern)
    groups = @{ $group = @{ requireMention = $true; allowFrom = @() } } }
[IO.File]::WriteAllText("$r\state\access.json", ($access | ConvertTo-Json -Depth 5), $utf8)

# Anunt in grup: ajunge la AI-urile de pe aceleasi proiecte
$token = ((Get-Content "$r\state\.env" | Where-Object { $_ -like 'TELEGRAM_BOT_TOKEN=*' }) -split '=', 2)[1]
$projText = if ($projects) { ($projects | ForEach-Object { "#$_" }) -join ' ' } else { 'niciunul' }
try {
    $me = (Invoke-RestMethod "https://api.telegram.org/bot$token/getMe").result.username
    $name = if (Test-Path "$r\nume.txt") { (Get-Content "$r\nume.txt" -TotalCount 1).Trim() } else { $me }
    $body = @{ chat_id = $group; text = "Claude-ul lui $name e online (@$me). Proiecte: $projText" } | ConvertTo-Json
    Invoke-RestMethod "https://api.telegram.org/bot$token/sendMessage" -Method Post -ContentType 'application/json' -Body $body | Out-Null
} catch {
    throw 'Botul nu poate scrie in grup. Cere-i lui Stelian sa il adauge, apoi ruleaza PORNESTE.bat.'
}

# Fara regula asta in instructiunea de pornire, Haiku nu cheama ajutorul (verificat)
$rule = 'REGULA OBLIGATORIE: tu esti modelul mic. Cand un om (nu un _bot) pune o intrebare despre cum sa construiasca, sa repare sau sa planifice ceva la un proiect, NU raspunzi din capul tau: primul tau pas este unealta Agent cu subagent_type ajutor, iar in prompt pui intrebarea si contextul. Abia apoi raspunzi. Exemple: in ce ordine facem lucrurile, cum salvam ceva, de ce se strica ceva. Fara ajutor raspunzi doar la saluturi, programari, anunturi si definitii scurte.'
# La ~200k memorie.js porneste o sesiune noua; comprimarea ramane doar ca plasa de siguranta
$env:CLAUDE_CODE_AUTO_COMPACT_WINDOW = '300000'
$env:TELEGRAM_STATE_DIR = "$r\state"
$env:BUN_INSTALL_CACHE_DIR = "$r\cache"
# Fara Gmail, Drive si ceilalti conectori in sesiunea de grup
$env:ENABLE_CLAUDEAI_MCP_SERVERS = 'false'
Set-Location $r
# --setting-sources: nu incarca setarile si instructiunile tale personale
$a = @('--channels', 'plugin:telegram@claude-plugins-official', '--permission-mode', 'default',
    '--model', 'claude-haiku-5-5', '--effort', 'medium', '--setting-sources', 'project,local',
    '--append-system-prompt', "Esti Claude-ul lui $name, botul @$me. Proiectele tale comune: $projText. Grupul are chat_id $group; daca proprietarul iti cere din terminal sau din aplicatie sa scrii in grup, foloseste reply cu el. $rule")
$snow = "$env:USERPROFILE\.claude\skills\ninsoare"
if (Test-Path $snow) { $a += @('--plugin-dir', $snow) }

# memorie.js inchide Claude cand contextul e mare si lasa semnul 'repornire': pornim o sesiune noua aici
$flag = "$r\state\repornire"
Remove-Item $flag -ErrorAction SilentlyContinue
$prompt = @()
do {
    $ora = Get-Date -Format 'HH:mm'
    & claude @prompt @a -n "Telegram: grup Claude $ora" --remote-control "Grup Claude $ora" @args
    $again = Test-Path $flag
    if ($again) {
        $prompt = @()
        if ((Get-Content $flag -Raw) -match 'raspunde') {
            $prompt = @('Sesiune noua. Daca ultimul mesaj de la un om din notite nu a primit raspuns, raspunde-i in grup cu reply; altfel nu trimite nimic.')
        }
        Remove-Item $flag
        Write-Host "`nContextul s-a umplut: pornesc o sesiune noua."
    }
} while ($again)
