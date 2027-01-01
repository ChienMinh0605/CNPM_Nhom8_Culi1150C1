# Kiến trúc Hệ thống – DCSV Digital CMS

Tài liệu này mô tả kiến trúc phần mềm hoàn chỉnh của **Bảo tàng Dòng chảy Sử Việt (DCSV Digital CMS)** theo **Mô hình 4+1 Góc nhìn của Kruchten** (Ian Sommerville, *Software Engineering*, Chương 6), kết hợp đối chiếu mô hình MVC và các quyết định kỹ thuật thực tế trong mã nguồn.

- Sơ đồ tổng quan hệ thống mức cao (Hình 1): [HighLevel_SystemOverview_DCSV.png](HighLevel_SystemOverview_DCSV.png)
- Sơ đồ thực thể – liên kết vật lý (Hình 14): [ERD_DCSV.png](ERD_DCSV.png) ([erd.md](erd.md))
- Đặc tả REST API chính thức: [api.md](api.md)

---

## Tổng quan kiến trúc tổng thể

```
Trình duyệt (Flutter Web)  ──HTTP/JSON (REST)──▶  Backend (C++20 + Drogon :8080)  ──▶  PostgreSQL 17 (:5432)
  · Cổng công khai (E04)                            · /api/v1/... + /api/health*          · 12 bảng, unaccent, gist
  · Trang quản trị (E01–E03, E05–E06)               · AuthFilters (JWT + RBAC)            · SELECT ... FOR UPDATE
  · Màn hình soát vé QR (E05)                       · ExpiredOrderJob (mỗi 60s)
                                                           │
                                                           ├──▶ VNPay Sandbox (PaymentGateway / VnpayGateway)
                                                           ├──▶ SMTP: Gmail (Mailer)
                                                           ├──▶ Dịch vụ AI: Gemini, DeepSeek… (ChatModel / OpenAiChatModel)
                                                           └──▶ Kho ảnh: volume media_data /data/media (MediaStorage)
```

Frontend và Backend tách rời hoàn toàn, giao tiếp qua REST API (`NFR12`). Trên mỗi tầng, hệ thống áp dụng phong cách **Kiến trúc Phân lớp (Layered Architecture)** kết hợp **MVC + Service + Repository**:
- **View:** Giao diện Flutter Web (`frontend/lib/features/*`).
- **Controller:** Các lớp `*Controller` trên Drogon (`backend/src/controllers/*`).
- **Model & Business Layer:** Thực thể/DTO (`backend/src/models/*`), dịch vụ nghiệp vụ (`backend/src/services/*`) và truy vấn CSDL (`backend/src/repositories/*`).

---

## 1. Logical View (Góc nhìn Logic)

Góc nhìn Logic tổ chức hệ thống theo **6 phân hệ chức năng (`E01`–`E06`)** và mô hình hướng đối tượng trong [CD01_MoHinhKhaiNiem.png](uml/Class/CD01_MoHinhKhaiNiem.png) (Hình 10) & [CD02_ThietKe_BanVe_E05.png](uml/Class/CD02_ThietKe_BanVe_E05.png) (Hình 11).

### 1.1. Phân chia 6 Epic & Lớp nghiệp vụ

| Epic | Tên phân hệ | Controller (`src/controllers`) | Service (`src/services`) | Repository (`src/repositories`) | Model / DTO (`src/models`) |
|---|---|---|---|---|---|
| **E01** | Người dùng & Phân quyền | `AuthController`, `AccountController`, `PasswordResetController` | `AuthService`, `AccountService`, `PasswordResetService` | `AccountRepository`, `PasswordResetRepository` | `Account`, `Role`, `LoginRequest`, `RegisterRequest`, `StaffAccountRequest`, `AuthSession`, `ForgotPasswordRequest`, `ResetPasswordRequest` |
| **E02** | Hiện vật & Tài nguyên số | `ArtifactController`, `MediaController`, `ZoneController` | `ArtifactService`, `MediaService`, `ZoneService` | `ArtifactRepository`, `MediaAssetRepository`, `ZoneRepository` | `Artifact`, `MediaAsset`, `Zone`, `ArtifactPage`, `ArtifactQuery`, `ArtifactRequest`, `MediaUpdateRequest`, `VideoRequest`, `MediaOrderRequest`, `ZoneRequest` |
| **E03** | Biên tập & Duyệt nội dung | `ContentController`, `ExhibitionController` | `ContentService`, `ExhibitionService` | `ContentRepository`, `ExhibitionRepository` | `Content`, `ContentItem`, `ContentState`, `ContentQuery`, `PublicDescriptionRequest`, `RejectRequest`, `Exhibition`, `ExhibitionItem`, `ExhibitionRequest` |
| **E04** | Cổng công khai | `PublicController`, `ZoneController::cover` | `PublicService` | `PublicRepository` (dùng lại `ExhibitionRepository`, `MediaAssetRepository`, `TicketTypeRepository`, `TimeSlotRepository`) | `Portal` (`PublicHome`, `PublicExhibitionList`, `VisitInfo`), `Artifact::toPublic*`, `Exhibition::toPublic*` |
| **E05** | Bán vé & Soát vé | `TicketTypeController`, `TimeSlotController`, `TicketOrderController`, `CheckInController` | `TicketTypeService`, `TimeSlotService`, `TicketOrderService`, `CheckInService` | `TicketTypeRepository`, `TimeSlotRepository`, `TicketOrderRepository` | `TicketType`, `TimeSlot`, `ClosedDay`, `SlotAvailability`, `DayAvailability`, `TicketOrder`, `OrderItem`, `OrderStatus`, `CreateOrderRequest`, `CreatedOrder`, `PaymentResult`, `IpnReply`, `CheckInResult` |
| **E06** | Thống kê & Báo cáo | `ReportController` | `ReportService` | `ReportRepository` | `RevenueQuery`, `RevenueRow`, `RevenueReport` |

### 1.2. Áp dụng Thiết kế Hướng đối tượng (OOP) trong mã nguồn thực tế

Các nguyên lý OOP trong `CD01` và `CD02` được hiện thực trực tiếp bằng C++20 và kiểm chứng tự động qua [OopDesignTest.cc](../../backend/tests/OopDesignTest.cc):

1. **Kế thừa & Đa hình (`Content → Artifact, Exhibition`):**
   - Lớp trừu tượng `dcsv::Content` ([Content.h](../../backend/src/models/Content.h)) đóng gói trạng thái và hành vi vòng đời `SM01` (`submitForReview`, `approve`, `reject`, `unpublish`, `edit`, `toContentItem`) và khai báo các phương thức thuần ảo `contentType()`, `displayTitle()`, `displayCode()`, `assignedEditorId()`, `readyForReview()`.
   - `Artifact` ([Artifact.h](../../backend/src/models/Artifact.h)) và `Exhibition` ([Exhibition.h](../../backend/src/models/Exhibition.h)) kế thừa `Content`, ghi đè điều kiện sẵn sàng duyệt riêng (`Artifact` đòi hỏi `summary` + `publicDescription`; `Exhibition` đòi hỏi thêm `hasCover` + ít nhất 1 `ExhibitionItem`); `OopDesignTest.cc` duyệt một `std::vector<std::unique_ptr<Content>>` gồm cả hai loại để kiểm đa hình.
   - `ContentService` **không** gọi các phương thức của `Content`: nó nhận chuỗi `type` (`artifact`/`exhibition`, kiểm bằng `isContentType`) và gọi `ContentRepository`, nơi `tableOf(type)` chọn bảng và một truy vấn `UNION ALL` trên `artifacts` + `exhibitions` dựng thẳng `ContentItem` cho hàng chờ duyệt và *Nội dung của tôi* (`FR27`). Điều kiện đủ để gửi duyệt cũng nằm trong mệnh đề `WHERE` của câu `UPDATE` (`completeCondition`), không nằm ở `readyForReview()`.
2. **Composition (Hợp thành ◆):**
   - Trong mô hình C++ và CSDL (`ON DELETE CASCADE`): `Artifact` sở hữu trực tiếp `std::vector<MediaAsset> media` (quản lý tài nguyên nội bộ/công khai gắn với hiện vật); `Exhibition` sở hữu `std::vector<ExhibitionItem> items`; `TicketOrder` sở hữu `std::vector<OrderItem> items` (lưu snapshot `unit_price` theo `NFR08`). Khi đối tượng cha bị sao chép hoặc hủy, bộ sưu tập con đi kèm trọn vòng đời.
3. **Aggregation (Tập hợp ◇) & Dependency Injection (Tiêm phụ thuộc):**
   - Ở miền dữ liệu (`CD01`), `ExhibitionZone ◇ Artifact` biểu diễn quan hệ lỏng (hiện vật có thể đổi khu; xóa khu còn hiện vật bị CSDL chặn qua `ON DELETE RESTRICT`).
   - Ở miền thiết kế (`CD02`), các interface thuần ảo `PaymentGateway`, `EmailSender`, `ImageStorage` tách rời nghiệp vụ khỏi hạ tầng bên ngoài. `TicketOrderService` (giữ `const PaymentGateway&`, `const EmailSender&`) và `MediaService` (giữ `const ImageStorage&`) là quan hệ **Aggregation**: chỉ giữ **tham chiếu hằng** tới interface được tiêm từ ngoài, không sở hữu vòng đời, nên thay được dịch vụ thật (`VnpayGateway`, `Mailer`, `MediaStorage`) bằng lớp giả (`FakePaymentGateway`, `SpyEmailSender`, `InMemoryImageStorage`) trong kiểm thử đơn vị. `OrderPaymentNotifier` cũng giữ hai tham chiếu như vậy nhưng chỉ là lớp minh họa (xem mục 1.3).
   - Các phần khác dùng kho ảnh trực tiếp chứ không qua tiêm: `ZoneService` lấy `MediaStorage::defaultInstance()`, `ArtifactService`/`ExhibitionService` gọi hàm static `MediaStorage::save`/`remove`, và 4 controller (`Media`, `Zone`, `Exhibition`, `Public`) trả file bằng `MediaStorage::response`.


### 1.3. Mô hình miền minh họa và luồng chạy thật

- Lớp `Content` (`submitForReview`, `approve`, `reject`, `unpublish`, `edit`) và `OrderPaymentNotifier` ([PaymentGateway.h](../../backend/src/integrations/PaymentGateway.h)) là **mô hình miền minh họa OOP** cho `CD01`/`CD02`: chúng chỉ được gọi trong [OopDesignTest.cc](../../backend/tests/OopDesignTest.cc), không có service hay controller nào dùng.
- Luồng thật enforce trạng thái bằng **câu `UPDATE` có điều kiện trạng thái nguồn** trong `ContentRepository` (`submit`, `approve`, `reject`, `unpublish`), `ArtifactRepository` (`update`, `markEdited`, `savePublicDescription`) và `TicketOrderRepository` (`markPaid`, `markUsed`, `cancelExpired`); service chỉ xem `affectedRows()` rồi đọc lại trạng thái để báo đúng mã lỗi (`NOT_FOUND`, `NOT_OWNER`, `INVALID_STATE`, `CONTENT_LOCKED`).
- **Lý do:** nếu nạp đối tượng `Content` lên, gọi `approve()` rồi ghi lại thì hai người thao tác cùng lúc đều thấy trạng thái cũ và cùng ghi đè (lost update), trừ khi phải khóa hàng. Một câu `UPDATE ... WHERE status = ...` được PostgreSQL thực hiện nguyên tử: chỉ một yêu cầu đổi được trạng thái, yêu cầu còn lại nhận `0` dòng và trả `409`. Cách này không cần giao dịch dài hay khóa hàng, và quy tắc chỉ nằm ở một chỗ.

---

## 2. Process View (Góc nhìn Tiến trình & Đồng thời)

Góc nhìn Tiến trình mô tả cách hệ thống xử lý bất đồng bộ, đồng thời và đồng bộ hóa dữ liệu dưới tải nhiều người dùng (`NFR01`, `NFR06`, `NFR07`):

1. **Kiến trúc Event Loop & Coroutine C++20 (Drogon):**
   - Toàn bộ request HTTP chạy bất đồng bộ bằng `drogon::Task<drogon::HttpResponsePtr>` trên `BACKEND_THREADS = 2` event loop và pool `DB_CONNECTIONS = 4` kết nối PostgreSQL (`main.cc`).
   - Mọi route được bảo vệ bởi bộ lọc coroutine `AuthFilters` (`LoggedIn`, `AdminOnly`, `ManagerOnly`, `CuratorOnly`, `EditorOnly`, `ContentStaff`, `ReviewStaff`, `TicketStaffOnly`, `MemberOnly`). Mỗi request có JWT đều đối chiếu lại `locked` và `session_version` trong CSDL nên khóa tài khoản hay đăng xuất có hiệu lực tức thời (`FR02`, `FR03`).
2. **Tách luồng CPU-bound và Network I/O chặn:**
   - **Băm/xác minh mật khẩu (`AuthService.cc`):** `bcryptLoop()` dùng `trantor::EventLoopThreadPool(2, "bcrypt")` kết hợp `co_await drogon::switchThreadCoro(bcryptLoop())` để xử lý `bcrypt` (~0,2 giây CPU) ở luồng riêng, không làm nghẽn luồng phục vụ các yêu cầu công khai khác (`NFR01`). Ngoài ra khi đăng nhập sai email, hệ thống vẫn chạy so khớp với `dummy` hash để tránh lộ email qua thời gian phản hồi.
   - **Gửi email SMTP (`Mailer.cc`):** `mailLoop()` dùng `trantor::EventLoopThread("mail")` đẩy tác vụ `libcurl` SMTP vào hàng đợi nền. Nhờ vậy luồng IPN VNPay (`FR40`) và quên mật khẩu (`FR04`) phản hồi ngay lập tức; lỗi gửi thư chỉ ghi log, không làm hỏng giao dịch đã commit.
3. **Giao dịch nguyên tử & Khóa bi quan (Pessimistic Locking):**
   - **Cấp mã hiện vật (`ArtifactService::create`):** Mở transaction duy nhất gọi `ZoneRepository::takeSequence` (`UPDATE zones SET next_seq = next_seq + 1 ... RETURNING code, next_seq`) khóa hàng khu, bảo đảm 2 chuyên viên tạo hiện vật cùng lúc không bao giờ trùng mã (`FR10`).
   - **Đặt vé giữ chỗ chống bán quá sức chứa (`TicketOrderService::createOrder` – `NFR07`):** Trong 1 transaction duy nhất, `TicketOrderRepository::lockSlotAndCountRemaining` thực hiện `SELECT s.capacity FROM time_slots s WHERE s.id = $2 ... FOR UPDATE` để tuần tự hóa các giao dịch tranh chấp cùng khung giờ, sau đó đếm tổng vé đang giữ (`HELD_SEATS`: `PAID` + `USED` + `PENDING` chưa quá `expires_at`), khóa giá vé (`FOR SHARE OF t`) rồi mới chèn `ticket_orders` + `order_items`.
   - **Cập nhật trạng thái có điều kiện nguyên tử:** Các thao tác chuyển trạng thái trong `ContentRepository` (`submit`, `approve`, `reject`, `unpublish`), `ArtifactRepository::update`/`markEdited` (`WHERE ... status <> 'PENDING'`), `TicketOrderRepository::markPaid` (`WHERE status = 'PENDING' AND expires_at > now()`) và `TicketOrderRepository::markUsed` (`WHERE status = 'PAID' AND visit_date = VN_NOW::date`) đều thực thi bằng một câu `UPDATE` có điều kiện trạng thái nguồn nên miễn nhiễm với double-click hay quét QR đồng thời tại 2 cổng (`SD01`, `SD02`).
4. **Tác vụ định kỳ nền (`ExpiredOrderJob`):**
   - `dcsv::startExpiredOrderJob()` ([ExpiredOrderJob.cc](../../backend/src/jobs/ExpiredOrderJob.cc)) đăng ký `drogon::app().getLoop()->runEvery(60.0, ...)` dọn các đơn `PENDING` quá hạn `HOLD_MINUTES = 15` phút sang `CANCELLED` (`FR41`, `SM02`). Việc trả chỗ thực tế có hiệu lực tức thời ngay tại thời điểm `expires_at <= now()` nhờ truy vấn `HELD_SEATS`.

---

## 3. Development View (Góc nhìn Phát triển & Tổ chức Mã nguồn)

### 3.1. Phân tầng một chiều chặt chẽ ở Backend

Toàn bộ Backend tuân thủ quy tắc phụ thuộc một chiều:

`Controller → Service → Repository → Model / Integration / Utils`

- **Không Controller nào được gọi thẳng Repository hay bắt lỗi SQL (`DbError`)**: sau quá trình chuẩn hóa kiến trúc, toàn bộ 15 Controller đều ủy quyền qua tầng Service tương ứng (kể cả `ReportController → ReportService → ReportRepository`, `TicketTypeController → TicketTypeService`, `TimeSlotController → TimeSlotService`, `ZoneController → ZoneService`).
- Mũi tên `Controller → Service → Repository` là quan hệ **phụ thuộc (dependency)**, không phải aggregation: controller gọi hàm `static` của service, service gọi hàm `static` của repository, không lớp nào giữ đối tượng của lớp kia. Aggregation chỉ có ở chỗ service giữ tham chiếu `const PaymentGateway&`, `const EmailSender&`, `const ImageStorage&` (mục 1.2).
- **Tách 3 target build + 1 target kiểm thử trong [CMakeLists.txt](../../backend/CMakeLists.txt):**
  1. `dcsv_core` *(static lib, thuần C++20, không phụ thuộc Drogon)*: `AccountRules`, `ArtifactCode`, `ContentRules`, `DateTime`, `Jwt`, `Mail`, `MediaRules`, `Password`, `QrPng`, `VnpaySignature`. Liên kết `OpenSSL::Crypto`, `crypt` (`libxcrypt`), `libqrencode`, `ZLIB::ZLIB`.
  2. `dcsv_models` *(static lib, không phụ thuộc Drogon)*: toàn bộ thực thể và DTO trong `src/models/*.cc`; chỉ phụ thuộc `dcsv_core` và `JsonCpp::JsonCpp`.
  3. `dcsv_server` *(executable REST server)*: `main.cc`, `controllers`, `services`, `repositories`, `filters`, `integrations`, `jobs`; liên kết `dcsv_models`, `Drogon::Drogon`, `CURL::libcurl`.
  4. `dcsv_tests` *(GoogleTest v1.15.2)*: 12 tệp test trong `backend/tests/*.cc`; build nhanh bằng cờ `-DBUILD_SERVER=OFF -DBUILD_TESTS=ON` mà không cần cài Drogon.

### 3.2. Tổ chức Frontend Flutter Web & Observer Pattern (Sommerville Ch.07)

Giao diện Flutter Web (`frontend/`) được tổ chức theo `lib/core/` và `lib/features/`, sử dụng **Observer Pattern** chuẩn của Flutter SDK (không cần kéo thêm thư viện quản lý trạng thái bên thứ ba):

- **Subject (Observable):** Lớp `Session extends ChangeNotifier` ([session.dart](../../frontend/lib/core/session.dart), thể hiện dùng chung `defaultSession`) quản lý JWT token, đối tượng `Account`, vai trò hiện tại và đồng bộ lưu trữ cục bộ qua `SharedPreferences`. Mỗi khi trạng thái phiên thay đổi (`signIn`, `update`, `clear`), `Session` gọi `notifyListeners()`.
- **Observers:**
  1. **`GoRouter` (`refreshListenable: defaultSession`):** Trong [router.dart](../../frontend/lib/core/router.dart), `appRouter` đăng ký lắng nghe `defaultSession`. Khi đăng nhập, đăng xuất hoặc khi `ApiClient` nhận HTTP `401` và gọi `_session.clear()`, `GoRouter` tự động kích hoạt lại hàm `guard(state.uri, defaultSession.role)` để chuyển hướng về trang chủ vai trò (`homeFor(role)`) hoặc `/dang-nhap?tiep=...`.
  2. **`ListenableBuilder`:** Các widget giao diện phụ thuộc phiên đăng nhập (như `_AccountActions` và `_MenuDrawer` trong [portal_shell.dart](../../frontend/lib/features/portal/portal_shell.dart)) dùng `ListenableBuilder(listenable: defaultSession, ...)` để tự động cập nhật thanh điều hướng ngay khi người dùng đăng nhập/đăng xuất mà không cần reload trang.

Cấu trúc thư mục `frontend/lib/`:

| Thư mục / Tệp | Nội dung thực tế |
|---|---|
| `lib/main.dart`, `lib/app.dart` | Khởi tạo `defaultSession.restore()`, đồng bộ `/api/v1/auth/me`, cấu hình `MaterialApp.router` tiếng Việt |
| `lib/core/` | `config.dart` (`API_BASE_URL`), `api_client.dart` (tự gắn Bearer JWT & xử lý `401`), `session.dart` (`Session`), `router.dart` (`pageRoles`, `guard()`, `appRouter`), `theme.dart`, `formatters.dart` (`NFR10`), `pick_files*.dart` |
| `lib/features/portal/` | Cổng công khai & Thành viên: `/`, `/tham-quan`, `/khu-trung-bay`, `/khu-trung-bay/:id`, `/tim-kiem`, `/hien-vat/:code`, `/trien-lam`, `/trien-lam/:id`, `/mua-ve`, `/ket-qua-thanh-toan`, `/ve-cua-toi` |
| `lib/features/auth/` | `/dang-nhap`, `/dang-ky`, `/quen-mat-khau`, `/dat-lai-mat-khau` |
| `lib/features/admin/` | Trang quản trị (`/quan-tri`, `/quan-tri/hien-vat*`, `/quan-tri/noi-dung`, `/quan-tri/duyet*`, `/quan-tri/trien-lam*`, `/quan-tri/khu-trung-bay`, `/quan-tri/ve`, `/quan-tri/bao-cao`, `/quan-tri/tai-khoan`) |
| `lib/features/checkin/` | Màn hình soát vé QR `/soat-ve` cho Nhân viên quầy vé (`mobile_scanner` + nhập tay) |

### 3.3. Hai bộ giao diện: cổng công khai và quản trị

- **Cổng công khai** dùng giao diện sơn mài trong `core/portal_theme.dart`: `lacquerTheme` (nền nâu cánh gián để hiện vật nổi bật) cho trang chủ, khu, hiện vật, dòng thời gian, triển lãm; `paperTheme` (nền vỏ trứng) cho bài đọc dài, hiện vật hôm nay ở trang chủ, mua vé, tham quan và khung trợ lý. Đỏ son chỉ dùng cho việc mua vé và hỏi trợ lý. Tiêu đề dùng phông Trirong (SIL OFL).
- Ở lưới hiện vật và dòng thời gian, ảnh cắt cùng khổ và qua `lacquerTone` để cùng tông; trang hiện vật mới hiện trọn ảnh gốc.
- `PortalShell` tự đặt theme, nên trang công khai muốn lấy màu theo theme thì dùng `context` nằm **trong** `PortalShell`, không dùng `context` của trang.
- **Quản trị và soát vé** giữ `buildTheme()` trong `core/theme.dart`. `ArtifactPublicView` và `ExhibitionPublicView` dùng chung cho cả hai bên (bản xem trước), vì vậy chỉ lấy màu từ `Theme.of(context)`.

---

## 4. Physical View (Góc nhìn Vật lý & Triển khai)

Theo [docker-compose.yml](../../docker-compose.yml), hệ thống backend & hạ tầng dữ liệu triển khai gồm **3 Docker containers** giao tiếp qua mạng nội bộ Docker, phục vụ ứng dụng Flutter Web:

| Thành phần / Container | Image / Nền tảng | Cổng | Volume & Kết nối |
|---|---|---|---|
| **`db`** | `postgres:17-alpine` | `5432` | `db_data:/var/lib/postgresql/data`; `./database/init:/docker-entrypoint-initdb.d:ro`; healthcheck `pg_isready` |
| **`backend`** | Build từ `./backend` (C++20 + Drogon) | `8080` | **`media_data:/data/media`** (`MEDIA_DIR` lưu ảnh hiện vật & ảnh bìa khu/triển lãm); `depends_on` `db` (`service_healthy`); nhận biến môi trường từ `.env` |
| **Flutter Web (`frontend/`)** | Flutter SDK `>= 3.47.0` / Dart `^3.13.0` | `5180` *(dev)* / Web static | Kết nối `backend` qua `--dart-define=API_BASE_URL=...`; CORS cấu hình qua `CORS_ALLOWED_ORIGIN` |

---

## 5. Scenarios (+1 View – Kịch bản Kiến trúc)

Góc nhìn Kịch bản (+1) liên kết 4 góc nhìn trên với các luồng sử dụng cốt lõi của 7 tác nhân (`UC01`–`UC03`) và được kiểm chứng đầu-cuối (E2E) tự động bởi [kiem-chung-he-thong-va-nfr.py](../kiem-thu/kiem-chung-he-thong-va-nfr.py):

1. **Kịch bản Biên tập & Xuất bản An toàn (`AD01`, `SM01`, `NFR04`, `NFR13`):**
   `CURATOR` tạo hồ sơ (`ArtifactService::create` khóa `zones.next_seq` cấp mã `DCSV-XX-0001`) và tải ảnh (`MediaService::checkImage` kiểm tra magic bytes, `MediaStorage::store` ghi file, mặc định `INTERNAL`) → chỉ ảnh đánh dấu `PUBLIC` kèm `source`/`license` mới hiển thị cho `EDITOR` và cổng công khai → `EDITOR` viết Markdown (`ContentRules` đếm code point) và `submit` → `MANAGER` xem trước và `approve` (`PUBLISHED`) → sửa nội dung đã xuất bản tự thu hồi về `DRAFT` và ẩn ngay khỏi `/api/v1/public/*`.
2. **Kịch bản Mua vé Online & Soát vé QR (`AD02`, `AD03`, `SM02`, `SD01`, `SD02`, `NFR06`, `NFR07`):**
   `MEMBER` đặt vé (`POST /orders` khóa `time_slots` bằng `FOR UPDATE`, tính tiền phía server, giữ chỗ 15 phút) → chuyển hướng VNPay Sandbox (`VnpayGateway`) → VNPay gọi `/api/v1/payment/ipn` (xác minh HMAC-SHA512 và số tiền) → chuyển `PAID` nguyên tử và gửi email vé kèm QR PNG qua `Mailer` → `TICKET_STAFF` quét QR tại `/api/v1/check-in` (`markUsed` nguyên tử đúng ngày VN, 1 lần duy nhất cho cả đoàn).

---

## 6. Quyết định kỹ thuật & Tiến hóa thiết kế

### 6.1. Lưu kho ảnh qua interface `ImageStorage` (`MediaStorage` trên volume Docker vs `CloudinaryStorage`)
- Hệ thống tách trừu tượng kho ảnh qua interface `ImageStorage` ([ImageStorage.h](../../backend/src/integrations/ImageStorage.h): `store()`, `erase()`).
- Hiện thực mặc định `MediaStorage` (alias `LocalMediaStorage`, [MediaStorage.h](../../backend/src/integrations/MediaStorage.h)) lưu tệp nhị phân vào thư mục `MEDIA_DIR` (`/data/media`, gắn volume Docker `media_data`) dưới khóa ngẫu nhiên 32 ký tự hex (128-bit `secureRandomBytes`), không dùng tên tệp gốc và chặn path traversal.
- **Lý do lựa chọn:** Bảo đảm kiểm soát quyền truy cập ảnh `INTERNAL` tuyệt đối ở máy chủ qua `MediaController::file` (`Cache-Control: private, no-store`, `X-Content-Type-Options: nosniff` cho `CURATOR`/`MANAGER`; trả `403` cho `EDITOR` và `404` ở `/public/media/{id}/file`) mà không phụ thuộc URL công khai bên ngoài hay chi phí/rate-limit dịch vụ đám mây khi chạy đồ án offline/Docker. Khi cần chuyển sang Cloudinary: CSDL không đổi (chỉ giữ khóa file) và `MediaService` không đổi vì nhận `ImageStorage&` qua constructor. Nhưng `ZoneService` lấy thẳng `MediaStorage::defaultInstance()`, `ArtifactService`/`ExhibitionService` gọi `MediaStorage::save`/`remove`, và các controller trả file qua `MediaStorage::response` (đọc file trên đĩa). Vì vậy cách ít sửa nhất là viết lại phần thân lớp `MediaStorage` (`store`, `erase`, `response`); muốn tách hẳn bằng lớp `CloudinaryStorage : public ImageStorage` thì phải sửa thêm `ZoneService`, `ArtifactService`, `ExhibitionService` và cách trả file ở controller.

### 6.2. Gửi thư qua SMTP
- `EmailSender` ([EmailSender.h](../../backend/src/integrations/EmailSender.h)) được hiện thực bởi `Mailer` (`SmtpEmailSender`, [Mailer.h](../../backend/src/integrations/Mailer.h)) dùng `libcurl` SMTP (bắt buộc `CURLUSESSL_ALL` khi có `SMTP_USER`).
- Cấu hình bằng `SMTP_URL`, `SMTP_USER`, `SMTP_PASSWORD` trong `.env` (nhóm dùng Gmail SMTP cổng `587`). `SMTP_URL` để trống (mặc định trong `.env.example`) thì `Mailer` không gửi gì, chỉ ghi lỗi vào log, nên tài khoản thử `@gmail.com` trong `03_seed.sql` không làm phát tán thư tới hộp thư của người lạ.

### 6.3. Tiến hóa thiết kế từ bài tập mô hình hóa cá nhân đến triển khai cuối (`CD01`, `CD02`, `02_schema.sql`)
Trong giai đoạn khởi đầu tìm hiểu UML (bài tập cá nhân *Aggregation và Composition trong UML*), mô hình thử nghiệm ban đầu từng đề xuất `Artifact ◇ DigitalAsset` (tài nguyên số sống độc lập trong kho và gắn nhiều-nhiều qua bảng trung gian `artifact_asset`) cùng `Artifact ◆ ArtifactMetadata` (tách riêng bảng siêu dữ liệu 1–1). Khi đi vào thiết kế chi tiết hệ thống (`CD01`, `CD02` và `02_schema.sql`), nhóm đã tinh chỉnh thiết kế qua 3 bước có chủ đích:

1. **Chuyển `Artifact ◇ DigitalAsset` thành Composition `Artifact ◆ MediaAsset` (`ON DELETE CASCADE`):**
   - Trong DCSV Digital CMS, mỗi ảnh/video tải lên gắn với một hiện vật cụ thể, mang cờ phân quyền riêng (`INTERNAL` vs `PUBLIC` theo `NFR04`), thứ tự hiển thị (`sort_order`), cờ đại diện (`is_cover`) và thông tin nguồn/giấy phép (`NFR13`). Nếu dùng chung một bản ghi ảnh giữa hiện vật `PUBLISHED` và hiện vật `DRAFT`, việc sửa hoặc ẩn ảnh có nguy cơ làm rò dữ liệu chưa công bố hoặc gây lỗi toàn vẹn hiển thị. Do đó `CD01` và bảng `media_assets` áp dụng **Composition (`ON DELETE CASCADE`)**: xóa hiện vật Nháp sẽ tự động dọn sạch bản ghi `media_assets` và tệp trong `MediaStorage`.
   - Đồng thời các thuộc tính mô tả cố định của hiện vật (`dating`, `material`, `dimensions`, ...) được hợp nhất trực tiếp thành cột của bảng `artifacts` thay vì tách bảng `artifact_metadata` 1–1 dư thừa.
2. **Định vị lại quan hệ Aggregation chuẩn ở `ExhibitionZone ◇ Artifact` (`ON DELETE RESTRICT`):**
   - Khu trưng bày đóng vai trò tập hợp các hiện vật theo dòng thời gian; hiện vật có thể đổi khu trưng bày mà không bị hủy, và CSDL dùng `ON DELETE RESTRICT` để ngăn xóa khu còn hiện vật (`409 ZONE_HAS_ARTIFACTS`).
3. **Mở rộng Aggregation / Dependency Injection sang tầng Service & Tích hợp (`CD02`):**
   - Áp dụng đúng nguyên tắc *"nhận đối tượng từ bên ngoài bằng tham chiếu, không sở hữu vòng đời"* vào kiến trúc phần mềm: `TicketOrderService` tiêm `const PaymentGateway&` và `const EmailSender&` (`OrderPaymentNotifier` minh họa cùng cách đó trong test); `MediaService` tiêm `const ImageStorage&` — vừa đạt lỏng liên kết ở tầng ứng dụng, vừa cho phép kiểm thử đơn vị độc lập trong `OopDesignTest.cc`.

---

## Quy tắc nghiệp vụ bất biến cần tuân thủ

- Mỗi tài khoản đúng 1 vai trò (`FR05`, `FR08`); tài khoản nhân viên không mua vé bằng tài khoản nhân viên (`MemberOnly`).
- Vòng đời nội dung (`SM01`): `DRAFT → PENDING → PUBLISHED → UNPUBLISHED`; sửa nội dung `PUBLISHED` hoặc `UNPUBLISHED` đưa về `DRAFT` và ẩn ngay khỏi cổng công khai (`FR11`, `FR20`).
- Biên tập viên chỉ sửa, gửi duyệt, xóa nội dung do mình tạo (`NOT_OWNER`); không xem được `conservationStatus`, `storageLocation` và ảnh `INTERNAL` (`NFR04`); Quản lý bảo tàng chỉ đọc hồ sơ nội bộ khi thẩm định.
- Hồ sơ hiện vật đang `PENDING` thì Chuyên viên sưu tập cũng không sửa được hồ sơ, ảnh, video: `ArtifactRepository::update`/`markEdited` có điều kiện `status <> 'PENDING'`, service trả `409 CONTENT_LOCKED`.
- Đơn vé (`SM02`): `PENDING → PAID → USED` (hoặc `CANCELLED` nếu quá 15 phút chưa thanh toán – `FR41`).
- Khóa hàng `time_slots` (`FOR UPDATE`) bảo đảm không bán vượt sức chứa (`NFR07`); `order_items.unit_price` giữ nguyên giá lúc mua (`NFR08`); chỉ IPN hợp lệ (`NFR06`) mới chuyển trạng thái đơn sang `PAID`.
- `VnpayGateway::createUrl` đặt `vnp_ExpireDate` sớm hơn hạn giữ chỗ `IPN_MARGIN_MINUTES = 2` phút (`VnpayGateway.cc`), để IPN của lần trả sát giờ vẫn về trước khi đơn quá `expires_at` và bị hủy.
- Soát vé QR (`FR44`, `FR45`): chỉ kiểm tra đúng ngày tham quan (không kiểm tra khung giờ), mỗi đơn 1 mã QR soát đúng 1 lần cho cả đoàn.
