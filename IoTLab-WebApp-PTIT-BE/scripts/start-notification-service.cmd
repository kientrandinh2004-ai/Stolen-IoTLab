@echo off
call "%~dp0set-local-env.cmd"
cd /d "%~dp0..\notification-service"
call mvnw.cmd spring-boot:run
