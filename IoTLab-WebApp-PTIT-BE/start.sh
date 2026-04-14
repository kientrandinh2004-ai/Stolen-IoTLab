#!/bin/bash

# Tạo thư mục logs nếu chưa có
mkdir -p logs

# Định nghĩa danh sách các service cần chạy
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

# Duyệt qua từng service và khởi động
for service in "${services[@]}"; do
    echo "Starting $service..."

    # Kiểm tra xem thư mục service có tồn tại không trước khi chạy
    if [ -d "$service" ]; then
        (cd "$service" && mvn spring-boot:run > "../logs/$service.log" 2>&1 &)
        sleep 5  # Đợi một chút để tránh xung đột cổng
    else
        echo "❌ Lỗi: Không tìm thấy thư mục $service, bỏ qua!"
    fi
done

echo "🎉 Tất cả service đã được khởi động!"
