@echo off
setlocal
cd /d "%~dp0"
call TEST-ALL.bat
if errorlevel 1 exit /b 1
call BUILD-APK.bat
if errorlevel 1 exit /b 1
call BUILD-WINDOWS-INSTALLER.bat
if errorlevel 1 exit /b 1
echo === COMPLETE ===
echo Android APK: android\app\build\outputs\apk\debug\app-debug.apk
echo Windows installer: dist\Smart-Phoenix-0.10.2-win-x64-setup.exe
pause
