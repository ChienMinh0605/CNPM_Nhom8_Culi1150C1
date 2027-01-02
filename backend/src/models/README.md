# models

Tầng **Model** của kiến trúc MVC + Layered (xem [docs/thiet-ke/kien-truc.md](../../../docs/thiet-ke/kien-truc.md)): chứa các thực thể miền bám sát [CD01](../../../docs/thiet-ke/uml/Class/CD01_MoHinhKhaiNiem.png), [CD02](../../../docs/thiet-ke/uml/Class/CD02_ThietKe_BanVe_E05.png) và các DTO vào/ra cho REST API.

## Quy ước cho mỗi lớp

- Chỉ chứa dữ liệu và quy tắc nghiệp vụ thuần của chính thực thể/DTO, không gọi CSDL, không phụ thuộc Drogon (chỉ phụ thuộc `dcsv_core` và `jsoncpp` trong target `dcsv_models`), nên kiểm thử đơn vị độc lập trong `backend/tests/`.
- `toJson()` (cùng `toDetailJson()`, `toPublicJson()`, `toPublicDetailJson()`): chuyển đổi sang JSON trả cho giao diện theo đúng tên trường tại [docs/thiet-ke/api.md](../../../docs/thiet-ke/api.md) và lọc bỏ trường nội bộ khi xuất ra cổng công khai (`NFR04`).
- `static fromJson(body, ...)` / `static fromParams(params, ...)`: đọc và kiểm tra dữ liệu vào ở biên hệ thống, trả `std::nullopt` khi sai.
- Repository ánh xạ dòng CSDL thành Model; Service nhận và trả Model; Controller chỉ gọi `fromJson`/`fromParams` và `toJson`.

## Thiết kế OOP & Danh sách Model theo phân hệ

### Kế thừa & Đa hình (E03 – Biên tập và duyệt)
- **`Content`** (`Content.h` / `Content.cc`): **lớp trừu tượng** mô hình hóa vòng đời nội dung `SM01` (`submitForReview`, `approve`, `reject`, `unpublish`, `edit`, `toContentItem`, `checkRequiredReviewFields`) với các phương thức trừu tượng `contentType()`, `displayTitle()`, `displayCode()`, `assignedEditorId()`, `readyForReview()`.
- **`Artifact : public Content`** (`Artifact.h` / `Artifact.cc`): kế thừa `Content`; sở hữu theo quan hệ **Composition** tập `std::vector<MediaAsset> media`; ẩn `conservationStatus`, `storageLocation` khi xuất `toDetailJson()` cho Biên tập viên và xuất bản thể công khai qua `toPublicJson()` / `toPublicDetailJson()`.
- **`Exhibition : public Content`** (`Exhibition.h` / `Exhibition.cc`): kế thừa `Content`; sở hữu theo quan hệ **Composition** tập `std::vector<ExhibitionItem> items`; thêm kiểm tra ảnh bìa và ít nhất 1 hiện vật trong `readyForReview()`.
- DTO dùng chung trong `Content.h`: `ContentItem`, `ContentState`, `ContentQuery`, `PublicDescriptionRequest`, `RejectRequest`.
- **Lưu ý:** `Content` và các phương thức vòng đời của nó là **mô hình miền minh họa OOP**, chỉ được gọi trong `backend/tests/OopDesignTest.cc`. Luồng thật không nạp `Content` để đổi trạng thái: `ContentService` gọi `ContentRepository`, và trạng thái được enforce bằng câu `UPDATE` có điều kiện trong `ContentRepository`, `ArtifactRepository` (`status <> 'PENDING'`, trả `CONTENT_LOCKED`) và `TicketOrderRepository`, để không ghi đè nhau khi nhiều người thao tác cùng lúc (xem [kien-truc.md](../../../docs/thiet-ke/kien-truc.md) mục 1.3). `ContentItem` cho hàng chờ duyệt do `ContentRepository` dựng thẳng từ truy vấn `UNION ALL`.

### Theo từng Epic (E01–E07)
- **E01 – Người dùng (`Account.h`, `PasswordReset.h`):**
  `Account` (ẩn hoàn toàn `passwordHash`, `sessionVersion` khỏi `toJson()`), `Role`, `LoginRequest`, `RegisterRequest`, `StaffAccountRequest`, `AuthSession`, `ForgotPasswordRequest`, `ResetPasswordRequest`, `passwordResetMail()`.
- **E02 – Hiện vật & Tài nguyên số (`Zone.h`, `Artifact.h`, `MediaAsset.h`):**
  `Zone`, `ZoneRequest`, `Artifact`, `ArtifactPage`, `ArtifactQuery`, `ArtifactRequest`, `MediaAsset`, `MediaUpdateRequest`, `VideoRequest`, `MediaOrderRequest`.
- **E04 – Cổng công khai (`Portal.h`):**
  `PublicHome`, `PublicExhibitionList`, `VisitInfo`.
- **E05 – Bán vé & Soát vé (`TicketType.h`, `TimeSlot.h`, `TicketOrder.h`, `CheckInResult.h`, `PaymentResult.h`):**
  `TicketType`, `TimeSlot`, `ClosedDay`, `SlotAvailability`, `DayStatus`, `DayAvailability`, `TicketOrder` (sở hữu **Composition** `std::vector<OrderItem> items` lưu `unitPrice` theo `NFR08`), `OrderStatus`, `OrderLine`, `CreateOrderRequest`, `CreatedOrder`, `MyOrders`, `ticketMail()`, `CheckInResult`, `PaymentResult`, `IpnReply`.
- **E06 – Báo cáo (`Report.h`):**
  `RevenueQuery`, `RevenueRow`, `RevenueReport`.
- **E07 – Tiện ích cho khách (`Assistant.h`):**
  câu hỏi và câu trả lời của trợ lý AI; khoảng năm của dòng thời gian nằm trong `Artifact`, bản thuyết minh nằm trong `MediaAsset`.
- **Tiện ích dùng chung:** `JsonFields.h`.

Kiểm thử đơn vị cho các lớp trên nằm tại `ModelsTest.cc`, `ArtifactModelsTest.cc`, `ContentModelsTest.cc`, `ExhibitionModelsTest.cc`, `EmailReportTest.cc` và `OopDesignTest.cc`.
