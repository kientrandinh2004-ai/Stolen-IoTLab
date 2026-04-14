@echo off
cd /d "%~dp0..\..\IoTLab-WebApp-PTIT-FE"
if not exist "package.json" (
  echo ERROR: IoTLab-WebApp-PTIT-FE not found next to IoTLab-WebApp-PTIT-BE.
  exit /b 1
)
echo Starting Vite on http://localhost:4000  (API: http://localhost:8088/api/v1)
call npm run dev
