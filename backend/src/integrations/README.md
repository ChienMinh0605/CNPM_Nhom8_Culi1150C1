# integrations

Tầng kết nối dịch vụ và hạ tầng bên ngoài theo mô hình **Dependency Injection / Aggregation** trong [CD02](../../../docs/thiet-ke/uml/Class/CD02_ThietKe_BanVe_E05.png). Mỗi loại dịch vụ được tách thành một **interface thuần ảo** (nằm ngoài Drogon để tầng nghiệp vụ và unit test có thể tiêm mock độc lập) và một **lớp cài đặt cụ thể**:

| Interface thuần ảo | Lớp cài đặt thực tế | Vai trò & Cấu hình |
|---|---|---|
| **`PaymentGateway`** (`PaymentGateway.h`) | **`VnpayGateway`** (`VnpayGateway.h` / `.cc`) | Tạo URL thanh toán và xác minh chữ ký HMAC-SHA512 của VNPay Sandbox (`VNPAY_TMN_CODE`, `VNPAY_HASH_SECRET`, `VNPAY_PAYMENT_URL`, `VNPAY_RETURN_URL`). |
| **`EmailSender`** (`EmailSender.h`) | **`Mailer`** / alias `SmtpEmailSender` (`Mailer.h` / `.cc`) | Gửi email qua SMTP bằng `libcurl` trên luồng nền riêng `mailLoop()` (`SMTP_URL`, `SMTP_USER`, `SMTP_PASSWORD`, `MAIL_FROM_ADDRESS`, `MAIL_FROM_NAME`): gửi qua Gmail SMTP (STARTTLS); để trống `SMTP_URL` thì không gửi thư, chỉ ghi lỗi vào log. |
| **`ImageStorage`** (`ImageStorage.h`) | **`MediaStorage`** / alias `LocalMediaStorage` (`MediaStorage.h` / `.cc`) | Lưu và xóa tệp ảnh nhị phân theo khóa ngẫu nhiên 128-bit hex trong thư mục `MEDIA_DIR` (mặc định `/data/media`, volume `media_data` của Docker); CSDL chỉ giữ khóa tệp và `content_type`. `MediaService` nhận `const ImageStorage&` qua constructor nên không phải sửa khi đổi kho; còn `ZoneService` lấy thẳng `MediaStorage::defaultInstance()`, `ArtifactService`/`ExhibitionService` gọi `MediaStorage::save`/`remove` và các controller trả file qua `MediaStorage::response`, nên đổi sang dịch vụ đám mây thì cách ít sửa nhất là viết lại phần thân `MediaStorage` (`NFR12`). |
| **`ChatModel`** (`ChatModel.h`) | **`OpenAiChatModel`** (`OpenAiChatModel.h` / `.cc`) | Gọi mô hình hội thoại theo chuẩn Chat Completions của OpenAI bằng `HttpClient` của Drogon (`AI_BASE_URL`, `AI_API_KEY`, `AI_MODEL`, `AI_REASONING_EFFORT`, `AI_REASONING_EFFORT_HARD`). `AI_MODEL` ghi được nhiều model, model trước bận thì dùng model sau, nên đổi giữa Gemini, DeepSeek hay mô hình tự chạy chỉ cần sửa `.env`. Interface này dùng `drogon::Task` vì câu trả lời mất vài giây, không được chặn luồng xử lý. |

## Thành phần điều phối & Kiểm thử Aggregation

- **`OrderPaymentNotifier`** (`PaymentGateway.h`): lớp **minh họa** quan hệ **Aggregation** (giữ **tham chiếu hằng** `const PaymentGateway&`, `const EmailSender&`, không sở hữu vòng đời), chỉ được gọi trong `backend/tests/OopDesignTest.cc`. Luồng thanh toán thật nằm ở `TicketOrderService` (`createOrder`, `confirmPayment`), đổi trạng thái đơn bằng câu `UPDATE` có điều kiện `TicketOrderRepository::markPaid`.
- `TicketOrderService` (`TicketOrderService.h`) nhận tiêm `const PaymentGateway&` và `const EmailSender&`; `MediaService` (`MediaService.h`) nhận tiêm `const ImageStorage&`.
- `VnpayGateway::createUrl` đặt `vnp_ExpireDate` sớm hơn hạn giữ chỗ `IPN_MARGIN_MINUTES = 2` phút để IPN của lần trả sát giờ vẫn về trước khi đơn bị hủy.
- Kiểm thử tiêm phụ thuộc bằng các lớp giả (`FakePaymentGateway`, `SpyEmailSender`, `InMemoryImageStorage`) được cài đặt và xác minh tại `backend/tests/OopDesignTest.cc`.
