<#
.SYNOPSIS
  Builds Smart-Phoenix-<version>-win-x64-setup.exe from a published SmartPhoenixAgent.exe with Inno Setup (packaging\windows\Smart-Phoenix.iss).
.EXAMPLE
  dotnet publish agent/SmartPhoenix.Agent -c Release -f net10.0-windows10.0.19041.0 -r win-x64 --self-contained true -p:PublishSingleFile=true -o out
  .\tools\make-windows-installer.ps1 -Exe out\SmartPhoenixAgent.exe -Version 0.9.28 -OutDir dist
.NOTES
  Needs Inno Setup 6.3 or later: winget install JRSoftware.InnoSetup (or choco install innosetup).
  THIRD-PARTY-NOTICES.txt is taken from the folder of the exe, where dotnet publish puts it.
#>
param(
    [Parameter(Mandatory)][string]$Exe,
    [Parameter(Mandatory)][string]$Version,
    [string]$OutDir = 'dist'
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot

$iscc = (Get-Command ISCC.exe -ErrorAction SilentlyContinue).Source
if (-not $iscc) {
    $iscc = @("${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe", "$env:ProgramFiles\Inno Setup 6\ISCC.exe", "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe") |
        Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
}
if (-not $iscc) { throw 'Inno Setup 6 was not found: winget install JRSoftware.InnoSetup (or choco install innosetup).' }

$exePath = (Resolve-Path -LiteralPath $Exe).Path
$notices = Join-Path (Split-Path $exePath) 'THIRD-PARTY-NOTICES.txt'
if (-not (Test-Path -LiteralPath $notices)) { throw "THIRD-PARTY-NOTICES.txt is missing next to $exePath" }
# WebView2Loader.dll is required by the WinForms WebView2 control and must be installed beside the executable.
$webView2Loader = Join-Path (Split-Path $exePath) 'WebView2Loader.dll'
if (-not (Test-Path -LiteralPath $webView2Loader)) { throw "WebView2Loader.dll is missing next to $exePath." }
# The ASP.NET Core IIS module is unused by this Kestrel-hosted agent; WebView2Loader.dll is explicitly packaged below.
$loose = Get-ChildItem -LiteralPath (Split-Path $exePath) -Filter *.dll -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -notin @('aspnetcorev2_inprocess.dll', 'WebView2Loader.dll') }
if ($loose) { throw "Unexpected native libraries next to $exePath ($($loose.Name -join ', ')); review packaging\windows\Smart-Phoenix.iss." }
New-Item -ItemType Directory -Force $OutDir | Out-Null
$out = (Resolve-Path -LiteralPath $OutDir).Path

& $iscc "/DAppVersion=$Version" "/DSourceExe=$exePath" "/DSourceNotices=$notices" "/DSourceWebView2Loader=$webView2Loader" "/DOutDir=$out" /Qp (Join-Path $root 'packaging\windows\Smart-Phoenix.iss')
if ($LASTEXITCODE) { throw "Inno Setup failed ($LASTEXITCODE)" }

$setup = Join-Path $out "Smart-Phoenix-$Version-win-x64-setup.exe"
if (-not (Test-Path -LiteralPath $setup)) { throw "$setup was not written" }
Write-Host $setup
