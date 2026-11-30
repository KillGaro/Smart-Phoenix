$ErrorActionPreference = 'Stop'
$setup = Join-Path $PSScriptRoot '../setup.ps1'
$installer = Join-Path $PSScriptRoot '../scripts/install.ps1'
foreach ($file in $setup, $installer) {
    $tokens = $null
    $errors = $null
    [System.Management.Automation.Language.Parser]::ParseFile((Resolve-Path $file), [ref]$tokens, [ref]$errors) | Out-Null
    if ($errors.Count) { throw ($errors | Out-String) }
}
$text = Get-Content -Raw $setup
if ($text -notmatch 'scripts\\install\.ps1') { throw 'setup.ps1 must call the local install script.' }
if ($text -match 'raw\.githubusercontent\.com|PhoneBox/releases') { throw 'setup.ps1 must not download upstream PhoneBox releases.' }
Write-Output 'PASS: Windows setup wrapper parses and invokes local installer'
