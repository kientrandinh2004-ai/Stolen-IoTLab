@echo off
call "%~dp0set-local-env.cmd"
cd /d "%~dp0..\device-service"
call mvnw.cmd spring-boot:run
