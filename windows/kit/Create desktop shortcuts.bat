@echo off
title Create ARC Raiders Maps shortcuts
echo Creating shortcuts with map icons...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0app\windows\make-shortcuts.ps1"
if errorlevel 1 (
  echo.
  echo Something went wrong. See "TROUBLESHOOTING" in README.txt.
)
pause
