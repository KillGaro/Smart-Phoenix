@echo off
setlocal
cd /d "%~dp0"
echo ===== Smart-Phoenix build environment =====
where dotnet >nul 2>&1
if errorlevel 1 echo [MISSING] .NET SDK 10
if not errorlevel 1 dotnet --list-sdks
where java >nul 2>&1
if errorlevel 1 echo [MISSING] Java 17+
if not errorlevel 1 java -version
where adb >nul 2>&1
if errorlevel 1 echo [OPTIONAL] ADB not installed
if not errorlevel 1 adb version
where node >nul 2>&1
if errorlevel 1 echo [MISSING] Node.js (required for UI syntax/tests)
if not errorlevel 1 node --version
where python >nul 2>&1
if errorlevel 1 echo [MISSING] Python 3 (required for repository checks)
if not errorlevel 1 python --version
REM Detect Inno Setup Compiler without parenthesized IF blocks
set "ISCC_PATH="
if exist "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" set "ISCC_PATH=C:\Program Files (x86)\Inno Setup 6\ISCC.exe"
if not defined ISCC_PATH if exist "C:\Program Files\Inno Setup 6\ISCC.exe" set "ISCC_PATH=C:\Program Files\Inno Setup 6\ISCC.exe"
if not defined ISCC_PATH if exist "%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe" set "ISCC_PATH=%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe"
if not defined ISCC_PATH for /f "delims=" %%I in ('where ISCC.exe 2^>nul') do set "ISCC_PATH=%%I"
if defined ISCC_PATH echo [OK] Inno Setup found: "%ISCC_PATH%"
if not defined ISCC_PATH echo [MISSING] Inno Setup 6 - needed for installer
if exist android\gradlew.bat echo [OK] Android Gradle wrapper present
if defined ANDROID_SDK_ROOT echo [OK] ANDROID_SDK_ROOT=%ANDROID_SDK_ROOT%
if defined ANDROID_HOME echo [OK] ANDROID_HOME=%ANDROID_HOME%
if not defined ANDROID_SDK_ROOT if not defined ANDROID_HOME echo [MISSING] Android SDK environment variable ANDROID_SDK_ROOT or ANDROID_HOME
if exist agent\SmartPhoenix.Agent\SmartPhoenix.Agent.csproj echo [OK] Desktop agent project present
if exist agent\SmartPhoenix.Agent.Tests\SmartPhoenix.Agent.Tests.csproj echo [OK] Agent test project present
echo.
echo Check finished. Review messages above.
pause
