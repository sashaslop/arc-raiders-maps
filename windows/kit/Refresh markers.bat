@echo off
title Refresh ARC Raiders map markers
cd /d "%~dp0app" || (echo Could not open the "app" folder. & pause & exit /b 1)

rem Find Python ("py" launcher first, then "python")
set "PY="
py -3 --version >nul 2>&1 && set "PY=py -3"
if not defined PY python --version >nul 2>&1 && set "PY=python"
if not defined PY goto :nopython

%PY% -c "import requests" >nul 2>&1
if errorlevel 1 (
  echo Installing the "requests" package for Python (one time only^)...
  %PY% -m pip install --user requests
  if errorlevel 1 goto :pipfail
)

echo.
echo Downloading the latest markers from MetaForge... (about a minute)
echo.
%PY% build.py %*
if errorlevel 1 goto :failed
echo.
echo Done! Close any open map windows and open them again to see the new markers.
echo.
pause
exit /b 0

:nopython
echo.
echo Python was not found.
echo  1. Install it from https://www.python.org/downloads/
echo  2. In the installer, tick "Add python.exe to PATH".
echo  3. Run this file again.
echo See "TROUBLESHOOTING" in README.txt if it still says this.
echo.
pause
exit /b 1

:pipfail
echo.
echo Could not install the "requests" package. Check your internet connection,
echo then see "TROUBLESHOOTING" in README.txt.
echo.
pause
exit /b 1

:failed
echo.
echo The refresh stopped with an error (shown above). Your existing maps still work.
echo Check your internet connection and try again later; see README.txt.
echo.
pause
exit /b 1
