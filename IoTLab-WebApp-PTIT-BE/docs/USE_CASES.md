# USE_CASES.md

Tổng quan ngắn: tài liệu này liệt kê các use case chính của dự án IoTLab-WebApp, mapping tới service/endpoint tương ứng và đề xuất phân công cho nhóm 4 thành viên. Mục tiêu: đáp ứng yêu cầu bài tập (4 thành viên × 3 use case = 12 use case).

---

## Danh sách use case (12 use case)

1. Authentication - Đăng ký / Đăng nhập / Refresh / Forgot
   - Mô tả: Người dùng đăng ký, đăng nhập, lấy token, refresh token, quên mật khẩu.
   - Service chính: `user-service` (AuthController)
   - Endpoint tiêu biểu: `/auth/sign-up`, `/auth/sign-in`, `/auth/refresh-token`, `/auth/forgot-password`
   - Giao diện demo: API REST (Postman) hoặc frontend
   - Gợi ý phân công: Member A

2. Quản lý người dùng (User CRUD / tìm kiếm / upload ảnh)
   - Mô tả: Tạo, sửa, xóa, xem danh sách người dùng, search, upload avatar
   - Service: `user-service` (UserController)
   - Endpoint: `/users`, `/users/{id}`, `/users/search`
   - Gợi ý phân công: Member A

3. Quản lý thiết bị (Device CRUD + upload hình)
   - Mô tả: Thêm/sửa/xóa/tra cứu thiết bị, upload hình/metadata
   - Service: `device-service` (DeviceController)
   - Endpoint: `/devices`, `/devices/{id}`, `/devices/code`
   - Gợi ý phân công: Member B

4. Mượn / Trả thiết bị (BorrowRecord)
   - Mô tả: Ghi nhận mượn trả thiết bị, xem lịch sử
   - Service: `device-service` (BorrowRecordController)
   - Endpoint: `/borrow-records/borrow`, `/borrow-records/return`, `/borrow-records/history-of-user`
   - Gợi ý phân công: Member B

5. Lưu sensor data (ghi nhận dữ liệu cảm biến vào DB)
   - Mô tả: Nhận payload MQTT, parse và lưu vào bảng `sensor_data`
   - Service: `mqtt-service` (MqttService & SensorDataService)
   - Topic MQTT: `iot/data`
   - Gợi ý phân công: Member C

6. Realtime streaming sensor data (WebSocket)
   - Mô tả: Đẩy dữ liệu realtime qua STOMP/WebSocket tới client
   - Service: `mqtt-service` (WebSocketController) + `notification-service` (SimpMessagingTemplate)
   - Topic WebSocket: `/topic/sensorData/{deviceId}`
   - Gợi ý phân công: Member C

7. Gửi lệnh tới thiết bị & nhận phản hồi
   - Mô tả: Publish command (via WebSocket) và xử lý command-response từ MQTT
   - Service: `mqtt-service` (WebSocketController + MqttService)
   - Topic publish: `/publish/command/{deviceId}` (WebSocket) ; device topic: `iot/command/{deviceId}`
   - Gợi ý phân công: Member C

8. Quản lý bài thực hành (Practice CRUD + file/video/guide)
   - Mô tả: Tạo/sửa/xóa bài tập, upload tài liệu, video, hướng dẫn
   - Service: `practice-service` (PracticeController)
   - Endpoint: `/practices`, `/practices/{id}/videos`, `/practices/{id}/files`
   - Gợi ý phân công: Member D

9. Quản lý câu hỏi & đề thi (Question / Exam CRUD)
   - Mô tả: Tạo câu hỏi nhiều lựa chọn/essay, tạo đề thi, duyệt xóa
   - Service: `practice-service` (QuestionController, ExamController)
   - Endpoint: `/questions`, `/exams`
   - Gợi ý phân công: Member D

10. Nộp báo cáo / Quản lý report
    - Mô tả: Sinh viên nộp báo cáo, giảng viên duyệt/điểm, thay đổi trạng thái
    - Service: `practice-service` (ReportController)
    - Endpoint: `/reports`, `/reports/{id}/status`, `/reports/upload`
    - Gợi ý phân công: Member D

11. Notification hệ thống (lưu thông báo, API, publish qua RabbitMQ)
    - Mô tả: Tạo/đọc/xóa thông báo; publish notification qua RabbitMQ để gửi email & realtime
    - Service: `notification-service`, `user-service` (listener)
    - Endpoint: `/notifications/{userId}`, publisher: `NotificationPublisher` (RabbitMQ)
    - Gợi ý phân công: Member B

12. Storage / Upload & Download files
    - Mô tả: Lưu file (images, videos, docs) và trả URL cho các service khác
    - Service: `storage-service`
    - Endpoint: (xem `storage-service` controllers)
    - Gợi ý phân công: Member A (hoặc D, tùy phân công nhóm)

---

## Demo nhanh (MQTT payload + WebSocket)

1. Ví dụ payload MQTT gửi tới topic `iot/data`:

```json
{
  "id": "device-001",
  "name": "node-1",
  "w": "wifi-ssid",
  "i": "192.168.1.10",
  "b": "broker-1",
  "t": "device/topic",
  "sensors": {
    "temperature": 29.5,
    "humidity": 60.0,
    "light": 120.0,
    "gas": 1.2
  },
  "status": { "led": 1, "fan": 0, "alert_led": 0, "buzzer": 0, "servo": 0 }
}
```

2. Để demo realtime:
   - Publish JSON ở trên tới broker (topic `iot/data`).
   - Subscribe WebSocket/STOMP tới `/topic/sensorData/{deviceId}` (thay deviceId bằng ID numeric DB hoặc mapping) — frontend React đã có UI realtime.

3. Tắt/mở lệnh: publish command qua WebSocket endpoint `/publish/command/{deviceId}`.

---

## Ghi chú / cải thiện đề xuất
- Cảnh báo khi vượt ngưỡng: hiện tại `MqttService` ghi dữ liệu và gửi realtime, nhưng chưa thấy logic so sánh ngưỡng để tạo alert tự động. Khuyến nghị: thêm cấu hình ngưỡng (application.yml hoặc DB) và khi giá trị > ngưỡng thì gọi `NotificationPublisher.publishNotification(...)` để lưu alert và gửi realtime/email.
- Java console client: nếu giảng viên yêu cầu giao diện Java console tối thiểu, nên thêm module nhỏ `tools/console-client` cung cấp một CLI gọi REST API để minh hoạ một vài use case.
- Tài liệu phân công: cần file `docs/TEAM.md` nêu tên 4 thành viên + mapping use case + bằng chứng (commit/PR) để chấm điểm cá nhân.

---

## Hướng dẫn ngắn để thuyết trình (tuần 12-15)
- Slide 1: Mô tả tổng quan hệ thống (microservices, DB, MQTT, RabbitMQ, WebSocket)
- Slide 2: Liệt kê use case (tương tự file này) và phân công thành viên
- Slide 3: Demo live: publish MQTT sample -> frontend realtime; tạo notification -> show email/DB
- Slide 4: Kết luận + công nghệ sử dụng

---

Nếu bạn muốn, tôi có thể:
- Sinh file `docs/TEAM.md` với template phân công; hoặc
- Thêm đoạn mã mẫu trong `mqtt-service` để phát cảnh báo khi vượt ngưỡng; hoặc
- Tạo `tools/console-client` Java nhỏ.

Chọn hành động muốn tôi thực hiện tiếp.
