@echo off
REM Load environment variables for local CMD sessions.
REM Usage: call "%~dp0set-local-env.cmd"
REM Requires: JAVA_HOME set before running Maven (e.g. set JAVA_HOME=C:\Program Files\Java\jdk-17)

set "EUREKA_URI=http://localhost:8761/eureka/"
set "VALID_TOKEN_URL=http://localhost:8081/user/auth/valid-token"

set "SPRING_DATASOURCE_URL=jdbc:postgresql://localhost:5432/iotlab"
set "SPRING_DATASOURCE_USERNAME=postgres"
set "SPRING_DATASOURCE_PASSWORD=13032004"
set "DB_CONNECTION_TIMEOUT=20000"
set "DB_MAX_POOL_SIZE=10"
set "DB_MAX_LIFETIME=1200000"

set "RABBITMQ_HOST=localhost"
set "RABBITMQ_PORT=5672"
set "RABBITMQ_USERNAME=guest"
set "RABBITMQ_PASSWORD=guest"

set "ENVIRONMENT=local"
set "DEBUG=false"
set "ASYNC_CORE_POOL_SIZE=2"

REM HS256 keys: Base64 encoding of 32-byte secrets (see user-service JwtService)
REM Both must be Base64 of at least 32 bytes (HS256). Same value is OK for local dev.
set "JWT_KEY=MTIzNDU2Nzg5MDEyMzQ1Njc4OTAxMjM0NTY3ODkwMTI="
set "REFRESH_TOKEN_KEY=MTIzNDU2Nzg5MDEyMzQ1Njc4OTAxMjM0NTY3ODkwMTI="

set "TELEGRAM_CHAT_ID=0"
set "TELEGRAM_API_TOKEN=dummy"

set "BREVO_API_KEY=dummy"
set "BREVO_SENDER_EMAIL=noreply@example.com"
set "BREVO_SENDER_NAME=IoTLab"

REM user-service calls storage directly for some uploads (server-side)
set "STORAGE_SERVICE=http://localhost:8086"

set "STORAGE_LOCATION=%~dp0..\local-storage-uploads"
if not exist "%STORAGE_LOCATION%" mkdir "%STORAGE_LOCATION%"

REM Optional: only needed if you run mqtt-service
set "MQTT_BROKER_URL=tcp://localhost:1883"
set "MQTT_CLIENT_ID=iotlab-local"
set "MQTT_TOPIC=iotlab/test"
set "MQTT_USERNAME=guest"
set "MQTT_PASSWORD=guest"

echo [set-local-env] STORAGE_LOCATION=%STORAGE_LOCATION%
