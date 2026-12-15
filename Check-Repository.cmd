@echo off
setlocal
rem Controleer gevolgde bestandspaden. Wijzigt de Git-index niet.
where py.exe >nul 2>nul
if errorlevel 1 goto pythonfallback
py -3 -c "import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)" >nul 2>nul
if errorlevel 1 goto pythonfallback
py -3 "%~dp0tools\check_repository.py" %*
set "CHECK_EXIT=%ERRORLEVEL%"
goto finish
:pythonfallback
where python.exe >nul 2>nul
if errorlevel 1 goto missing
python -c "import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)" >nul 2>nul
if errorlevel 1 goto missing
python "%~dp0tools\check_repository.py" %*
set "CHECK_EXIT=%ERRORLEVEL%"
goto finish
:missing
echo Python 3.10 of nieuwer is niet beschikbaar. Download: https://www.python.org/downloads/
echo Je kunt de Git-status ook handmatig nakijken.
set "CHECK_EXIT=2"
:finish
echo.
pause
exit /b %CHECK_EXIT%
