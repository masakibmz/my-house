@echo off
cd /d "%~dp0"
if exist ".local\godot.exe" (
  start "" ".local\godot.exe" --editor --path .
) else (
  godot --editor --path .
  if errorlevel 1 pause
)
