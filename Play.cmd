@echo off
cd /d "%~dp0"
if exist ".local\godot.exe" (
  start "" ".local\godot.exe" --path .
) else (
  godot --path .
  if errorlevel 1 pause
)
