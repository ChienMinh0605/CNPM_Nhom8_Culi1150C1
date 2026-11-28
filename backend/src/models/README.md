# models

Tầng **Model** của MVC (xem `docs/thiet-ke/kien-truc.md`, mục Đối chiếu với mô hình MVC): lớp
thực thể theo Hình 10 và các DTO trả về cho API.

Quy ước cho mỗi lớp:

- Chỉ chứa dữ liệu và quy tắc của chính nó, không gọi CSDL, không phụ thuộc Drogon (chỉ cần
  jsoncpp), nên unit test được (`backend/tests/ModelsTest.cc`).
- `toJson()`: đổi ra JSON trả cho giao diện. Tên trường ở đây chính là tên trường của API.
- `static fromJson(body)`: đọc và kiểm tra dữ liệu vào từ body yêu cầu, trả `std::nullopt` nếu sai.
- Repository đổi dòng CSDL thành Model; Service nhận và trả Model; Controller chỉ gọi
  `fromJson` và `toJson`.

Đã có (E05 – Bán vé và soát vé): `TicketType`, `TimeSlot` (cùng `ClosedDay`, `SlotAvailability`,
`DayStatus`, `DayAvailability`), `TicketOrder` (cùng `OrderStatus`, `OrderItem`, `OrderLine`,
`CreateOrderRequest`, `CreatedOrder`), `CheckInResult`, `PaymentResult` (cùng `IpnReply`).

Đã có (E01 – Người dùng): `Account` (cùng `Role`, `LoginRequest`, `RegisterRequest`,
`StaffAccountRequest`, `AuthSession`).

Đã có (E02 – Hiện vật và tài nguyên số): `Zone` (cùng `ZoneRequest`), `Artifact` (cùng
`ArtifactPage`, `ArtifactQuery`, `ArtifactRequest`), `MediaAsset` (cùng `MediaUpdateRequest`,
`VideoRequest`, `MediaOrderRequest`). `JsonFields.h`: hàm đọc trường chuỗi dùng chung.

Đã có (E03 – Biên tập và duyệt): `Content` (cùng `ContentItem`, `ContentState`, `ContentQuery`,
`PublicDescriptionRequest`, `RejectRequest`); `Artifact` có thêm tóm tắt, bài giới thiệu và các
trường duyệt. Quy tắc đếm ký tự và tìm ảnh chèn trong Markdown ở `utils/ContentRules`.

Đã có (E03 – Triển lãm): `Exhibition` (cùng `ExhibitionItem`, `ExhibitionRequest`,
`ExhibitionPhaseQuery`). Triển lãm dùng chung `ContentItem`, `ContentState`, `ContentQuery` của
quy trình duyệt.

Đã có (E04 – Cổng công khai): `Portal` (`PublicHome`, `PublicExhibitionList`, `VisitInfo`);
`Artifact::toPublicJson`, `toPublicDetailJson` và `ArtifactPage::toPublicJson` chỉ có trường được
công khai (FR32, NFR04).
