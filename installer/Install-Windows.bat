@echo off
setlocal
powershell.exe -NoLogo -NoProfile -File "%~dp0Install-Windows.ps1"
set "RC=%ERRORLEVEL%"
echo.
if not "%RC%"=="0" echo Setup did not complete. Review the message and run again.
pause
exit /b %RC%
