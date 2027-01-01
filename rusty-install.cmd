@echo off
setlocal
set "SCRIPT_DIR=%~dp0"
if not exist "%SCRIPT_DIR%rusty-install.ps1" (
  echo rusty-install.ps1 must be beside this Command Prompt entry point. 1>&2
  exit /b 1
)
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT_DIR%rusty-install.ps1" %*
exit /b %ERRORLEVEL%
