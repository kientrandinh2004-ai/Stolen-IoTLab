@echo off
setlocal

if "%JAVA_HOME%"=="" (
  echo [WARN] JAVA_HOME is not set in this terminal.
  echo        Example: set "JAVA_HOME=C:\Program Files\Java\jdk-17"
)

set "SCRIPTS_DIR=%~dp0"

start "eureka-service" cmd /k call "%SCRIPTS_DIR%start-eureka.cmd"
timeout /t 6 /nobreak >nul

start "user-service" cmd /k call "%SCRIPTS_DIR%start-user-service.cmd"
start "storage-service" cmd /k call "%SCRIPTS_DIR%start-storage-service.cmd"
start "device-service" cmd /k call "%SCRIPTS_DIR%start-device-service.cmd"
start "practice-service" cmd /k call "%SCRIPTS_DIR%start-practice-service.cmd"
start "notification-service" cmd /k call "%SCRIPTS_DIR%start-notification-service.cmd"
start "mqtt-service" cmd /k call "%SCRIPTS_DIR%start-mqtt-service.cmd"

timeout /t 8 /nobreak >nul
start "api-gateway" cmd /k call "%SCRIPTS_DIR%start-api-gateway.cmd"

echo Opened all backend service terminals.
echo Wait until all services show "Started" before testing frontend.
endlocal
