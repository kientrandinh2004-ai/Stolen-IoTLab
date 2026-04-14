#!/bin/bash

# Định nghĩa danh sách các service cần dừng
services=(
    "api-gateway"
    "eureka-service"
    "device-service"
    "mqtt-service"
#    "notification-service"
    "practice-service"
    "storage-service"
    "user-service"
)

echo "🛑 Đang dừng tất cả các service..."

for service in "${services[@]}"; do
    # Tìm và dừng process của service dựa trên Maven Spring Boot
    pid=$(ps aux | grep "$service" | grep "spring-boot:run" | grep -v "grep" | awk '{print $2}')

    if [ -n "$pid" ]; then
        echo "Stopping $service (PID: $pid)..."
        kill "$pid"
    else
        echo "⚠️ Không tìm thấy tiến trình của $service, có thể đã dừng!"
    fi
done

echo "✅ Tất cả service đã được dừng!"

# Dừng AI service chạy bằng uvicorn
ai_pid=$(ps aux | grep "uvicorn" | grep "src.app" | grep -v "grep" | awk '{print $2}')
if [ -n "$ai_pid" ]; then
    echo "Stopping AI service (PID: $ai_pid)..."
    kill "$ai_pid"
else
    echo "⚠️ Không tìm thấy tiến trình AI service, có thể đã dừng!"
fi

echo "✅ Tất cả service đã được dừng!"

