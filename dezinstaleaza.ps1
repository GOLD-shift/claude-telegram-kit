$r = $PSScriptRoot
Write-Host 'Inchide intai fereastra pornita cu PORNESTE.bat.'
if ((Read-Host 'Dezinstalez si sterg cheia botului de pe acest PC? (da/nu)') -ne 'da') { exit }
Set-Location $r
claude plugin uninstall telegram@claude-plugins-official --scope local
$shim = "$env:USERPROFILE\.local\bin\bun.cmd"
if ((Test-Path $shim) -and ((Get-Content $shim -TotalCount 1) -eq '@rem claude-telegram-kit')) { Remove-Item $shim }
$lnk = "$([Environment]::GetFolderPath('Desktop'))\Claude in grup.lnk"
if (Test-Path $lnk) { Remove-Item $lnk }
foreach ($p in "$r\state", "$r\bun", "$r\cache", "$r\.claude\settings.local.json") {
    if (Test-Path $p) { Remove-Item $p -Recurse -Force }
}
Write-Host 'Gata. Folderul comun a ramas. Botul e facut de Stelian: cere-i sa il stearga.'
