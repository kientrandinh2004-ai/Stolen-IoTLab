@echo off
call "%~dp0set-local-env.cmd"
cd /d "%~dp0..\practice-service"
call mvnw.cmd spring-boot:run
