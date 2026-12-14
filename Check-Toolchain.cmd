@echo off
setlocal
rem Checks the generic toolchain; does not run Setup.cmd or touch a ROM.
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\check-toolchain.ps1" %*
set "CHECK_EXIT=%ERRORLEVEL%"
echo.
pause
exit /b %CHECK_EXIT%
