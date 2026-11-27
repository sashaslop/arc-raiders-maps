@echo off
rem ---------------------------------------------------------------------------
rem  Opens one ARC Raiders map page in its own app window (Edge or Chrome),
rem  or in the default browser if neither is found.
rem  Usage:  open-map.bat <page>      e.g.  open-map.bat open-dam.html
rem  To force a specific browser, put its full path in browser.txt (this folder).
rem ---------------------------------------------------------------------------
setlocal
set "PAGE=%~1"
if "%PAGE%"=="" set "PAGE=index.html"
for %%I in ("%~dp0..") do set "APPDIR=%%~fI"
set "FILE=%APPDIR%\%PAGE%"
if not exist "%FILE%" goto :missing

rem Turn the file path into a proper file:/// address (handles spaces and accents)
set "URL="
for /f "usebackq delims=" %%U in (`powershell -NoProfile -ExecutionPolicy Bypass -Command "[System.Uri]::new($env:FILE).AbsoluteUri" 2^>nul`) do set "URL=%%U"
if not defined URL goto :plain

set "BROWSER="
if exist "%~dp0browser.txt" set /p BROWSER=<"%~dp0browser.txt"
if defined BROWSER set "BROWSER=%BROWSER:"=%"
if defined BROWSER if not exist "%BROWSER%" set "BROWSER="
if not defined BROWSER for %%B in (
  "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
  "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"
  "%LocalAppData%\Microsoft\Edge\Application\msedge.exe"
  "%ProgramFiles%\Google\Chrome\Application\chrome.exe"
  "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
  "%LocalAppData%\Google\Chrome\Application\chrome.exe"
) do if not defined BROWSER if exist "%%~B" set "BROWSER=%%~B"
if not defined BROWSER goto :plain

start "" "%BROWSER%" --app="%URL%" --window-size=1400,900
exit /b 0

:plain
rem No Edge/Chrome found (or PowerShell unavailable): open in the default browser
start "" "%FILE%"
exit /b 0

:missing
echo.
echo   Could not find: "%FILE%"
echo.
echo   Keep the launchers inside the "ARC Raiders Maps" folder, next to the "app" folder,
echo   and make sure you extracted the zip first (don't run it from inside the zip).
echo.
pause
exit /b 1
