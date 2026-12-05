<#
.SYNOPSIS
  Removes Smart-Phoenix from this computer (and optionally from the phone).
.EXAMPLE
  .\scripts\uninstall.ps1               # remove the agent, keep settings
  .\scripts\uninstall.ps1 -Purge -Apk   # also delete settings and remove the phone app
#>
param([switch]$Purge, [switch]$Apk)

Get-Process SmartPhoenixAgent -ErrorAction SilentlyContinue | Stop-Process -Force
Remove-Item (Join-Path ([Environment]::GetFolderPath('Startup')) 'Smart-Phoenix.lnk') -ErrorAction SilentlyContinue
Remove-Item (Join-Path ([Environment]::GetFolderPath('Programs')) 'Smart-Phoenix.lnk') -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 500
$installKey = 'HKCU:\Software\Smart-Phoenix'
$installDir = (Get-ItemProperty -Path $installKey -Name InstallDir -ErrorAction SilentlyContinue).InstallDir
if (-not $installDir) { $installDir = Join-Path $env:LOCALAPPDATA 'Smart-Phoenix\app' }
if ([IO.Path]::IsPathFullyQualified($installDir)) {
    Remove-Item -LiteralPath $installDir -Recurse -Force -ErrorAction SilentlyContinue
}
Remove-Item -Path $installKey -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Smart-Phoenix.lnk') -ErrorAction SilentlyContinue
Write-Host 'Agent removed.'

if ($Purge) {
    Remove-Item (Join-Path $env:APPDATA 'Smart-Phoenix') -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host 'Settings removed.'
}
if ($Apk) {
    $adb = (Get-Command adb -ErrorAction SilentlyContinue).Source
    if ($adb) { & $adb uninstall com.smartphoenix.panel } else { Write-Warning 'adb not found; remove the Smart-Phoenix app on the phone manually.' }
}
