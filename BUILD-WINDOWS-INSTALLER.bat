@echo off
setlocal
cd /d "%~dp0"
set VERSION=0.10.2
echo === Publish Smart-Phoenix Windows x64 agent ===
where dotnet >nul 2>&1 || (echo .NET SDK 10 missing.& pause & exit /b 1)
dotnet publish agent\SmartPhoenix.Agent\SmartPhoenix.Agent.csproj -c Release -f net10.0-windows10.0.19041.0 -r win-x64 --self-contained true -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -o dist\agent-win-x64
if errorlevel 1 goto failed
powershell -NoProfile -ExecutionPolicy Bypass -File tools\make-windows-installer.ps1 -Exe dist\agent-win-x64\SmartPhoenixAgent.exe -Version %VERSION% -OutDir dist
if errorlevel 1 goto failed
echo Installer built in dist\
pause
exit /b 0
:failed
echo Windows installer build failed. Ensure Windows targeting packs and Inno Setup 6 are installed.
pause
exit /b 1
exit /b 1
