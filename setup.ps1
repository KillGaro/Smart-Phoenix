<#
.SYNOPSIS
  Local Smart-Phoenix setup wrapper (no upstream release download).
.DESCRIPTION
  Runs scripts/install.ps1 from this checkout. Requires .NET 10 SDK; optional APK install uses adb.
.EXAMPLE
  .\setup.ps1
  .\setup.ps1 -Apk -Autostart
#>
param(
    [switch]$Apk,
    [switch]$BuildApk,
    [switch]$Autostart,
    [string]$Serial
)
$ErrorActionPreference = 'Stop'
$installer = Join-Path $PSScriptRoot 'scripts\install.ps1'
if (-not (Test-Path -LiteralPath $installer)) { throw 'Smart-Phoenix local installer is missing from scripts/install.ps1.' }
& $installer @PSBoundParameters
if (-not $?) { throw 'Smart-Phoenix local installation failed.' }
