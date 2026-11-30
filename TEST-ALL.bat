@echo off
setlocal
cd /d "%~dp0"
echo === Smart-Phoenix: automated checks ===
where dotnet >nul 2>&1 || (echo ERROR: .NET SDK is required. Install .NET 10 SDK.& pause & exit /b 1)
echo --- .NET tests ---
dotnet test agent\SmartPhoenix.Agent.Tests\SmartPhoenix.Agent.Tests.csproj --configuration Release --nologo
if errorlevel 1 goto failed
echo --- Android unit tests and lint ---
set "ANDROID_SDK_CHECK=%ANDROID_SDK_ROOT%"
if not defined ANDROID_SDK_CHECK set "ANDROID_SDK_CHECK=%ANDROID_HOME%"
if not defined ANDROID_SDK_CHECK if exist "%LOCALAPPDATA%\Android\Sdk" set "ANDROID_SDK_CHECK=%LOCALAPPDATA%\Android\Sdk"
if defined ANDROID_SDK_CHECK (
    call android\gradlew.bat -p android test lint
    if errorlevel 1 goto failed
) else (
    echo [SKIP] Android tests and lint: SDK not installed. Windows checks continue.
)
echo --- Repository static and Python tests ---
python tools\check-release.py
if errorlevel 1 goto failed
python tools\test-unix-autostart.py
if errorlevel 1 goto failed
python tools\test-unix-setup-phone.py
if errorlevel 1 goto failed
python tools\test-unix-installer.py
if errorlevel 1 goto failed
python tools\test-unix-uninstall.py
if errorlevel 1 goto failed
python tools\test-winget-manifests.py
if errorlevel 1 goto failed
python tools\test-bridge-checks.py
if errorlevel 1 goto failed
python tools\test-agent-stream.py
if errorlevel 1 goto failed
echo --- Python syntax validation for tools ---
python -c "import pathlib,ast,sys; files=list(pathlib.Path('tools').glob('*.py'))+list(pathlib.Path('packaging').rglob('*.py')); [ast.parse(p.read_text(encoding='utf-8'),filename=str(p)) for p in files]; print('Parsed',len(files),'Python tool scripts')"
if errorlevel 1 goto failed
echo --- JavaScript syntax validation ---
where node >nul 2>&1 || (echo ERROR: Node.js is required for UI source checks.& goto failed)
node tools\check-js-syntax.js
if errorlevel 1 goto failed
echo --- Heuristic security scan ---
python tools\smart-phoenix-security-scan.py
if errorlevel 1 goto failed
echo === All configured tests passed ===
pause
exit /b 0
:failed
echo === CHECKS FAILED. Scroll up for the failing command. ===
pause
exit /b 1
