@echo off
setlocal
cd /d "%~dp0"
echo === Building Smart-Phoenix APK ===
call android\gradlew.bat -p android clean assembleDebug assembleRelease
if errorlevel 1 goto failed
if not exist android\app\build\outputs\apk\debug\app-debug.apk goto failed
echo APK output:
echo   android\app\build\outputs\apk\debug\app-debug.apk
echo   android\app\build\outputs\apk\release\app-release.apk
pause
exit /b 0
:failed
echo APK build failed. Check Gradle output and Java/Android SDK setup.
pause
exit /b 1
exit /b 1
