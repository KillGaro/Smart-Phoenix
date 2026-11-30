@echo off
setlocal
cd /d "%~dp0"
echo === Smart-Phoenix heuristic security scan ===
python tools\smart-phoenix-security-scan.py
set RESULT=%ERRORLEVEL%
if %RESULT% NEQ 0 echo === Findings detected or scanner failed. Review output. ===
pause
exit /b %RESULT%
