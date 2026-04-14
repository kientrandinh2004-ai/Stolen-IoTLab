@echo off
setlocal
set "SCRIPTS_DIR=%~dp0"

call "%SCRIPTS_DIR%start-all-backend.cmd"
timeout /t 5 /nobreak >nul
start "frontend" cmd /k call "%SCRIPTS_DIR%start-frontend.cmd"

echo Opened backend + frontend terminals.
endlocal
