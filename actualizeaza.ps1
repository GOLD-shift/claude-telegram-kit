# Verifica pe GitHub daca exista o versiune noua. Intoarce $true daca a instalat-o.
param(
    [string]$r = $PSScriptRoot,
    [string]$VersiuneUrl = 'https://raw.githubusercontent.com/GOLD-shift/claude-telegram-kit/main/VERSIUNE',
    [string]$ArhivaUrl = 'https://github.com/GOLD-shift/claude-telegram-kit/archive/refs/heads/main.zip'
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
# Folderul cu .git e sursa: acolo nu suprascriu nimic
if (Test-Path "$r\.git") { return $false }
$tmp = Join-Path $env:TEMP "claude-kit-$([guid]::NewGuid().ToString('N'))"
try {
    $local = 0
    if (Test-Path "$r\VERSIUNE") { $local = [int](Get-Content "$r\VERSIUNE" -TotalCount 1) }
    $c = (Invoke-WebRequest $VersiuneUrl -UseBasicParsing -TimeoutSec 10).Content
    if ($c -is [byte[]]) { $c = [Text.Encoding]::UTF8.GetString($c) }
    $remote = $c -split "`r?`n"
    if ([int]$remote[0] -le $local) { return $false }
    Write-Host "`nExista o versiune noua ($($remote[0])):"
    $remote | Select-Object -Skip 1 | ForEach-Object { Write-Host "  $_" }
    if ((Read-Host 'O instalez acum? (da/nu)').Trim().ToLower() -ne 'da') { Write-Host 'Raman pe versiunea veche.'; return $false }
    New-Item -ItemType Directory -Force $tmp | Out-Null
    Invoke-WebRequest $ArhivaUrl -OutFile "$tmp\kit.zip" -UseBasicParsing -TimeoutSec 60
    Expand-Archive "$tmp\kit.zip" "$tmp\x"
    $src = (Get-ChildItem "$tmp\x" -Directory | Select-Object -First 1).FullName
    if (-not (Test-Path "$src\paza.js")) { throw 'arhiva e incompleta' }
    # VERSIUNE la urma: daca se intrerupe copierea, intreb din nou data viitoare
    Get-ChildItem $src -Force | Where-Object { $_.Name -ne 'VERSIUNE' } | Copy-Item -Destination $r -Recurse -Force
    Copy-Item "$src\VERSIUNE" $r -Force
    return $true
} catch {
    Write-Host "Nu am putut verifica sau instala versiunea noua: $($_.Exception.Message)"
    return $false
} finally {
    Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
