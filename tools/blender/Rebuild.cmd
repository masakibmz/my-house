@echo off
setlocal
cd /d "%~dp0\..\.."
if not defined BLENDER set "BLENDER=E:\blender\blender.exe"
if not exist "%BLENDER%" (
  echo Set BLENDER to the path to blender.exe first.
  exit /b 1
)
"%BLENDER%" --background --factory-startup --python-exit-code 1 --python tools/blender/build.py -- %*
exit /b %ERRORLEVEL%
