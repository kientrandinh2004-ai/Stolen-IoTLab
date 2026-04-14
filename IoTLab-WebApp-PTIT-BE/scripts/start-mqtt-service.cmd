@echo off
call "%~dp0set-local-env.cmd"
cd /d "%~dp0..\mqtt-service"
call mvnw.cmd spring-boot:run
