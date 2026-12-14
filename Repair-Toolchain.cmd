@echo off
setlocal
rem Offers to install missing standard prerequisites, with confirmation.
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\check-toolchain.ps1" -Repair %*
set "CHECK_EXIT=%ERRORLEVEL%"
echo.
pause
exit /b %CHECK_EXIT%
