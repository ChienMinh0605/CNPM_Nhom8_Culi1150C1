# integrations

Tầng kết nối dịch vụ và hạ tầng bên ngoài theo mô hình **Dependency Injection / Aggregation** trong [CD02](../../../docs/thiet-ke/uml/Class/CD02_ThietKe_BanVe_E05.png). Mỗi loại dịch vụ được tách thành một **interface thuần ảo** (nằm ngoài Drogon để tầng nghiệp vụ và unit test có thể tiêm mock độc lập) và một **lớp cài đặt cụ thể**:

| Interface thuần ảo | Lớp cài đặt thực tế | Vai trò & Cấu hình |
|---|---|---|
| **`PaymentGateway`** (`PaymentGateway.h`) | **`VnpayGateway`** (`VnpayGateway.h` / `.cc`) | Tạo URL thanh toán và xác minh chữ ký HMAC-SHA512 của VNPay Sandbox (`VNPAY_TMN_CODE`, `VNPAY_HASH_SECRET`, `VNPAY_PAYMENT_URL`, `VNPAY_RETURN_URL`). |
| **`EmailSender`** (`EmailSender.h`) | **`Mailer`** / alias `SmtpEmailSender` (`Mailer.h` / `.cc`) | Gửi email qua SMTP bằng `libcurl` trên luồng nền riêng `mailLoop()` (`SMTP_URL`, `SMTP_USER`, `SMTP_PASSWORD`, `MAIL_FROM_ADDRESS`, `MAIL_FROM_NAME`): mặc định dùng **Mailpit** (`smtp://mailpit:1025`, xem tại `:8025`) khi phát triển, và SMTP TLS (như Brevo) khi triển khai thật. |
| **`ImageStorage`** (`ImageStorage.h`) | **`MediaStorage`** / alias `LocalMediaStorage` (`MediaStorage.h` / `.cc`) | Lưu và xóa tệp ảnh nhị phân theo khóa ngẫu nhiên 128-bit hex trong thư mục `MEDIA_DIR` (mặc định `/data/media`, volume `media_data` của Docker); CSDL chỉ giữ khóa tệp và `content_type`. Đổi sang dịch vụ đám mây (ví dụ `CloudinaryStorage`) chỉ cần thêm lớp cài đặt mới cho `ImageStorage` mà không phải sửa `MediaService` hay `ZoneService` (`NFR12`). |

## Thành phần điều phối & Kiểm thử Aggregation

- **`OrderPaymentNotifier`** (`PaymentGateway.h`): điều phối tạo liên kết thanh toán và xác thực kết quả kèm gửi email vé thông qua **tham chiếu hằng (`const PaymentGateway&`, `const EmailSender&`)**, minh họa rõ quan hệ **Aggregation** (không sở hữu vòng đời phụ thuộc).
- `TicketOrderService` (`TicketOrderService.h`) nhận tiêm `const PaymentGateway&` và `const EmailSender&`; `MediaService` (`MediaService.h`) nhận tiêm `const ImageStorage&`.
- Kiểm thử tiêm phụ thuộc bằng các lớp giả (`FakePaymentGateway`, `SpyEmailSender`, `InMemoryImageStorage`) được cài đặt và xác minh tại `backend/tests/OopDesignTest.cc`.
