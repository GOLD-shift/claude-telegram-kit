# Instalare dintr-o singura linie: descarca kit-ul si porneste instalarea.
# Cheia botului nu e in repo: vine in $env:COD (linia primita in privat).
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
$utf8 = New-Object System.Text.UTF8Encoding($false)

if (-not $env:COD) { $env:COD = Read-Host 'Lipeste codul primit' }
$d = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($env:COD.Trim())) | ConvertFrom-Json
$env:COD = $null

$r = "$env:USERPROFILE\claude-grup"
Write-Host "Descarc kit-ul in $r. Nimic nu se instaleaza pana nu spui da."
$tmp = Join-Path $env:TEMP "claude-kit-$([guid]::NewGuid().ToString('N'))"
New-Item -ItemType Directory -Force $tmp, $r | Out-Null
try {
    Invoke-WebRequest 'https://github.com/GOLD-shift/claude-telegram-kit/archive/refs/heads/main.zip' -OutFile "$tmp\kit.zip" -UseBasicParsing -TimeoutSec 60
    Expand-Archive "$tmp\kit.zip" "$tmp\x"
    $src = (Get-ChildItem "$tmp\x" -Directory | Select-Object -First 1).FullName
    Get-ChildItem $src -Force | Copy-Item -Destination $r -Recurse -Force
} finally {
    Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

New-Item -ItemType Directory -Force "$r\state", "$r\comun" | Out-Null
[IO.File]::WriteAllText("$r\state\.env", "TELEGRAM_BOT_TOKEN=$($d.cheie)`n", $utf8)
[IO.File]::WriteAllText("$r\nume.txt", "$($d.nume)`n", $utf8)
[IO.File]::WriteAllText("$r\grup.txt", "$($d.grup)`n", $utf8)
[IO.File]::WriteAllText("$r\invitatie.txt", "$($d.invitatie)`n", $utf8)
[IO.File]::WriteAllText("$r\comun\membri.md", $d.membri, $utf8)

powershell -NoProfile -ExecutionPolicy Bypass -File "$r\instaleaza.ps1"
