# Kế hoạch Kiểm thử và Đảm bảo Chất lượng theo V-Model & V&V — DCSV Digital CMS

Tài liệu này mô tả chiến lược Đảm bảo Chất lượng (QA), Kiểm chứng & Thẩm định (**Verification & Validation – V&V**) và thiết kế ca kiểm thử cho hệ thống **Bảo tàng Dòng chảy Sử Việt (DCSV Digital CMS)**, bám sát lý thuyết Công nghệ phần mềm (Ian Sommerville, Chương 2 – V-Model và Chương 8 – Software Testing) và đối chiếu trực tiếp với các tạo tác thực tế trong mã nguồn và tài liệu dự án.

---

## 1. Tổng quan áp dụng V-Model trong DCSV Digital CMS

Quy trình V-Model liên kết trực tiếp từng pha phân tích/thiết kế ở nhánh trái (từ trừu tượng đến chi tiết) với một pha kiểm thử tương ứng ở nhánh phải (từ chi tiết lên tổng thể), lấy **hiện thực hóa và kiểm tra tĩnh** ở đáy chữ V làm điểm chuyển giao.

- Sơ đồ nguồn chỉnh sửa: [VModel_DCSV.drawio](VModel_DCSV.drawio)
- Ảnh minh họa độ phân giải cao: [VModel_DCSV.png](VModel_DCSV.png)

![Sơ đồ V-Model cho DCSV Digital CMS](VModel_DCSV.png)

### Bảng ánh xạ 4 cặp pha phát triển ↔ kiểm thử (cùng đáy chữ V)

| Tầng | Nhánh trái (Xây dựng & Chi tiết hóa) | Tạo tác thực tế nhánh trái | Nhánh phải (Kiểm chứng & Thẩm định – V&V) | Tạo tác / Công cụ kiểm thử thực tế |
|---|---|---|---|---|
| **1 ↔ 1'** | Phân tích yêu cầu người dùng (*User Requirements*) | 7 Epics (`E01`–`E07`), 25 User Stories (`US01`–`US23`, `US25`, `US26`), 7 tác nhân (`UC01`–`UC03`), [DacTaYeuCau_DCSV_DigitalCMS.docx](../yeu-cau/DacTaYeuCau_DCSV_DigitalCMS.docx) | **Kiểm thử chấp nhận (Acceptance Testing / UAT)** *(Validation)* | Kịch bản UAT theo 7 tác nhân trên dữ liệu thật: 60 hiện vật (`04_seed_hien_vat.sql`, `06_seed_hien_vat_bo_sung.sql`), 93 ảnh, 24 video (`nap_anh_video.py`), 4 triển lãm (`05_seed_trien_lam.sql`), 4 loại vé (`03_seed.sql`), vé QR qua email |
| **2 ↔ 2'** | Đặc tả yêu cầu phần mềm (*System / Software Specification*) | 55 FR (`FR01`–`FR55`), 13 NFR (`NFR01`–`NFR13`), [MaTranPhanQuyen_DCSV_DigitalCMS_v10.docx](../yeu-cau/MaTranPhanQuyen_DCSV_DigitalCMS_v10.docx), `AD01`–`AD03`, `SM01`–`SM02` | **Kiểm thử hệ thống & NFR (System Testing)** *(Validation)* | Script tự động [kiem-chung-he-thong-va-nfr.py](kiem-chung-he-thong-va-nfr.py) đo hiệu năng `NFR01`, kiểm chứng phân quyền `NFR03`, bảo mật dữ liệu nội bộ `NFR04`, VNPay IPN `NFR06`, thử 20 người đặt vé cùng lúc `NFR07` |
| **3 ↔ 3'** | Thiết kế kiến trúc hệ thống (*Architectural Design*) | Kiến trúc 4+1, MVC + Layered + Repository ([kien-truc.md](../thiet-ke/kien-truc.md)), ERD 13 bảng PostgreSQL 17 ([02_schema.sql](../../database/init/02_schema.sql)), [api.md](../thiet-ke/api.md), `SD01`–`SD03`, [docker-compose.yml](../../docker-compose.yml) | **Kiểm thử tích hợp & API (Sub-system / Integration Testing)** *(Verification)* | Kiểm thử giao dịch PostgreSQL (`SELECT ... FOR UPDATE`, `EXCLUDE USING gist`, `unaccent`), bộ lọc `AuthFilters` (401/403), VNPay HMAC-SHA512 IPN (`VnpayGateway`), `Mailer` (SMTP), `MediaStorage`, `ExpiredOrderJob` |
| **4 ↔ 4'** | Thiết kế chi tiết lớp & thành phần (*Detailed Component Design*) | `CD01` (lớp trừu tượng `Content`, Composition/Aggregation `Artifact`–`MediaAsset`, `Exhibition`–`ExhibitionItem`, `TicketOrder`–`OrderItem`), `CD02` (DI `PaymentGateway`, `EmailSender`, `ImageStorage`, `ChatModel`), thư viện `dcsv_core` & `dcsv_models`, `frontend/lib/core` | **Kiểm thử đơn vị (Unit Testing)** *(Verification)* | **13 file GoogleTest C++, 97 ca** (`AssistantTest.cc`, `AuthUtilsTest.cc`, `ArtifactCodeTest.cc`, `ArtifactModelsTest.cc`, `ContentModelsTest.cc`, `ContentRulesTest.cc`, `DateTimeTest.cc`, `EmailReportTest.cc`, `ExhibitionModelsTest.cc`, `MediaRulesTest.cc`, `ModelsTest.cc`, `VnpaySignatureTest.cc`, `OopDesignTest.cc`) và **16 file Flutter unit/widget test, 90 ca** (`frontend/test/*.dart`) |
| **5 (Đáy)** | Hiện thực hóa & Kiểm tra tĩnh (*Implementation & Static Checks*) | Mã nguồn Backend C++20 (Drogon), Frontend Flutter Web, PostgreSQL 17 (`01_extensions.sql`, `02_schema.sql`) | **Kiểm tra tĩnh & Thanh tra mã nguồn** *(Static Verification)* | Biên dịch nghiêm ngặt `-std=c++20` (`CMAKE_CXX_EXTENSIONS OFF`), `flutter analyze` (`flutter_lints`), GitHub Actions CI ([ci.yml](../../.github/workflows/ci.yml)), mẫu PR ([pull_request_template.md](../../.github/pull_request_template.md)), thanh tra SRS/UML/SQL |

---

## 2. Phân biệt Verification vs. Validation với minh chứng trong dự án

Theo Ian Sommerville (Chương 8):
- **Verification (*"Are we building the product right?"*)**: Kiểm tra xem phần mềm có tuân thủ đúng đặc tả kỹ thuật, kiến trúc, thiết kế chi tiết và quy chuẩn lập trình đã đề ra hay không.
- **Validation (*"Are we building the right product?"*)**: Thẩm định xem phần mềm hoàn chỉnh có đáp ứng đúng mong đợi nghiệp vụ thực tế của 7 tác nhân bảo tàng và 13 yêu cầu phi chức năng hay không.

### 2.1. Static Verification (Thanh tra phần mềm & Phân tích tĩnh)

Dự án áp dụng **kiểm tra tĩnh không cần chạy hệ thống** ở 4 lớp tạo tác:

1. **Thanh tra chéo SRS ↔ Ma trận phân quyền v1.0 ↔ UML**:
   - Tài liệu [MaTranPhanQuyen_DCSV_DigitalCMS_v10.docx](../yeu-cau/MaTranPhanQuyen_DCSV_DigitalCMS_v10.docx) (Mục 5 & Lịch sử thay đổi v0.2 → v0.3 → v1.0) đã đối chiếu chéo toàn bộ 22 US, 46 FR của phạm vi ban đầu, 3 sơ đồ Use Case (`UC01`–`UC03`), 3 sơ đồ Activity (`AD01`–`AD03`) và 2 sơ đồ State (`SM01`–`SM02`).
   - Kết quả thanh tra đã chốt các điểm dễ gây sai lệch: (i) Quản lý bảo tàng (`MANAGER`) được xem hồ sơ, ảnh nội bộ và tình trạng bảo quản ở dạng chỉ đọc để thẩm định nội dung; (ii) Biên tập viên (`EDITOR`) tra cứu danh sách hiện vật nội bộ chỉ đọc nhưng bị ẩn `conservationStatus`, `storageLocation`, ảnh nội bộ và chỉ được sửa/gửi duyệt nội dung của chính mình; (iii) sửa nội dung `PUBLISHED`/`UNPUBLISHED` đưa về `DRAFT` và ẩn khỏi cổng công khai; (iv) soát vé chỉ kiểm tra đúng ngày, không kiểm tra khung giờ (`FR44`); (v) tài khoản nhân viên không mua vé bằng tài khoản nhân viên.
2. **Rà soát nhất quán UML ↔ CSDL (`02_schema.sql`) & Mã nguồn**:
   - `SM01_VongDoiNoiDung.puml` (`DRAFT`, `PENDING`, `PUBLISHED`, `UNPUBLISHED`) khớp 1-1 với ràng buộc `CHECK (status IN ('DRAFT', 'PENDING', 'PUBLISHED', 'UNPUBLISHED'))` ở cả bảng `artifacts` và `exhibitions` trong [02_schema.sql](../../database/init/02_schema.sql).
   - `SM02_VongDoiDonVe.puml` (`PENDING`, `PAID`, `USED`, `CANCELLED`) khớp 1-1 với `CHECK (status IN ('PENDING', 'PAID', 'USED', 'CANCELLED'))` ở bảng `ticket_orders` và `enum class OrderStatus` trong [TicketOrder.h](../../backend/src/models/TicketOrder.h).
   - `CD01_MoHinhKhaiNiem.puml` và `CD02_ThietKe_BanVe_E05.puml` ánh xạ vào các cấu trúc model và tầng Controller → Service → Repository trong [kien-truc.md](../thiet-ke/kien-truc.md).
3. **Kiểm tra ràng buộc toàn vẹn trực tiếp tại tầng CSDL (`02_schema.sql`)**:
   - Khóa ngoại chống xóa nhầm: `artifacts.zone_id REFERENCES zones(id) ON DELETE RESTRICT` (chặn xóa khu còn hiện vật – `FR16`), `order_items.ticket_type_id REFERENCES ticket_types(id)` và `ticket_orders.time_slot_id REFERENCES time_slots(id)` không dùng `CASCADE` để chặn xóa loại vé/khung giờ đã có giao dịch (`FR35`).
   - Chống chồng lấn khung giờ ở mức CSDL: `EXCLUDE USING gist (timerange(start_time, end_time) WITH &&)` trên `time_slots` (`FR36`).
   - Chống lỗi dữ liệu nghiệp vụ: `CHECK (phone ~ '^0[0-9]{9}$')`, `CHECK (role <> 'MEMBER' OR phone IS NOT NULL)`, `CHECK (visibility = 'INTERNAL' OR (source <> '' AND license <> ''))` (`NFR13`), `CHECK (end_date > start_date)` (`FR25`), `CHECK (start_time < end_time)`, `CHECK (capacity > 0)`, `CHECK (price >= 0)`, `CHECK (quantity > 0)`, cùng `CREATE UNIQUE INDEX media_assets_one_cover ON media_assets (artifact_id) WHERE is_cover;` và `accounts_email ON accounts (lower(email))`.
4. **Trình biên dịch tĩnh, Linter & CI/CD**:
   - Backend khóa chuẩn `CMAKE_CXX_STANDARD 20`, `CMAKE_CXX_EXTENSIONS OFF` trong [CMakeLists.txt](../../backend/CMakeLists.txt) để phát hiện lỗi kiểu và cú pháp ngay khi biên dịch.
   - Frontend chạy `flutter analyze` với [analysis_options.yaml](../../frontend/analysis_options.yaml) (`flutter_lints`, `prefer_single_quotes`, `require_trailing_commas`) và quy ước dùng `package:material_ui/material_ui.dart` trong [CONTRIBUTING.md](../../CONTRIBUTING.md).
   - Workflow [ci.yml](../../.github/workflows/ci.yml) tự động chạy 3 job (`backend-tests`, `backend-image`, `frontend`) trên mọi `push` vào `main` và mọi `pull_request`; quy trình Pull Request yêu cầu hoàn thành checklist tại [pull_request_template.md](../../.github/pull_request_template.md) và 3 job CI chạy xanh trước khi gộp.

### 2.2. Dynamic Verification (Kiểm thử động tự động mức đơn vị & tích hợp)

- **Kiểm thử đơn vị tự động (13 tệp GoogleTest C++ và 16 tệp Flutter)**:
  - **Backend C++ (`backend/tests/`)**: Tách toàn bộ logic nghiệp vụ thuần C++ vào thư viện `dcsv_core` và `dcsv_models` (không phụ thuộc Drogon) để biên dịch và chạy test nhanh bằng GoogleTest v1.15.2:
    1. [AuthUtilsTest.cc](../../backend/tests/AuthUtilsTest.cc): băm/xác minh bcrypt, chính sách mật khẩu (`NFR02`), ký/xác minh JWT HMAC-SHA256 (chặn token giả, `alg: none`), chuẩn hóa email, SĐT, vai trò (`FR01`, `FR05`, `FR08`).
    2. [ArtifactCodeTest.cc](../../backend/tests/ArtifactCodeTest.cc): sinh mã `DCSV-[KHU]-[0001..9999]`, ép hoa mã khu, chặn biên `0` và `10000` (`FR10`).
    3. [ArtifactModelsTest.cc](../../backend/tests/ArtifactModelsTest.cc): kiểm tra `ArtifactRequest`, `ArtifactQuery`, `MediaUpdateRequest` (`NFR13`), `VideoRequest`, `MediaOrderRequest`, `ZoneRequest`, kiểm tra ẩn/hiện `storageLocation` & `conservationStatus`.
    4. [ContentModelsTest.cc](../../backend/tests/ContentModelsTest.cc): `isContentType` (`artifact`/`exhibition`), `PublicDescriptionRequest` giới hạn `200`/`20000` ký tự Unicode, `RejectRequest` bắt buộc lý do (`FR17`, `FR23`, `FR27`).
    5. [ContentRulesTest.cc](../../backend/tests/ContentRulesTest.cc): đếm Unicode code points (kể cả ký tự tiếng Việt đa byte & emoji 4 byte) và tách `media:ID` trong Markdown (`FR17`).
    6. [DateTimeTest.cc](../../backend/tests/DateTimeTest.cc): kiểm tra ngày hợp lệ/năm nhuận (`2028-02-29` vs `2027-02-29`, `2026-02-30`) và giờ `HH:MM` (`00:00`–`23:59`).
    7. [EmailReportTest.cc](../../backend/tests/EmailReportTest.cc): sinh ảnh QR PNG hợp lệ (`QrPng`), thoát HTML (`htmlEscape`), đóng gói MIME RFC 5322 kèm ảnh QR inline (`cid:qr`), parse `ForgotPasswordRequest`/`ResetPasswordRequest`, `RevenueQuery` (`from <= to`, tối đa `366` ngày) và `RevenueReport` (`FR04`, `FR40`, `FR42`, `FR46`).
    8. [ExhibitionModelsTest.cc](../../backend/tests/ExhibitionModelsTest.cc): kiểm tra `ExhibitionRequest` (`endDate > startDate`, không trùng hiện vật, tối đa 100 hiện vật, đếm code point cho `title`/`summary`/`description`/`caption`), `toPublicDetailJson()` ẩn trường quy trình duyệt (`FR25`, `FR26`, `FR33`, `NFR04`).
    9. [MediaRulesTest.cc](../../backend/tests/MediaRulesTest.cc): nhận diện ảnh qua magic bytes JPEG/PNG/WEBP, giới hạn đúng `10 MB`, trích xuất YouTube ID (`FR13`, `FR14`).
    10. [ModelsTest.cc](../../backend/tests/ModelsTest.cc): `TicketType`, `TimeSlot`, `ClosedDay`, `TicketOrder`, `CreateOrderRequest` (giới hạn `1..10` vé/đơn, bỏ qua `memberId`/`price` giả mạo từ client), `CheckInResult`, `PaymentResult`, `Account` (không rò `passwordHash`/`sessionVersion`), `RegisterRequest`, `StaffAccountRequest` (`FR05`, `FR08`, `FR34`–`FR44`).
    11. [VnpaySignatureTest.cc](../../backend/tests/VnpaySignatureTest.cc): sắp xếp & URL-encode tham số VNPay (`+` cho dấu cách), ký & xác minh HMAC-SHA512 chống sửa số tiền/khóa rỗng (`NFR06`).
    12. [AssistantTest.cc](../../backend/tests/AssistantTest.cc): chọn bài viết liên quan, dựng câu hỏi gửi dịch vụ AI, xử lý câu trả lời và giới hạn số câu hỏi (`FR51`, `FR52`).
    13. [OopDesignTest.cc](../../backend/tests/OopDesignTest.cc): kiểm thử thiết kế hướng đối tượng `CD01` (đa hình `Content`) và `CD02` (Dependency Injection với `PaymentGateway`, `EmailSender`, `ImageStorage`).
  - **Frontend Flutter (`frontend/test/`)**: **16 file test** dùng `http/testing.dart` (`MockClient`) kiểm tra đầy đủ: `auth_test.dart`, `password_reset_test.dart`, `artifacts_test.dart`, `contents_test.dart`, `exhibitions_test.dart`, `portal_test.dart`, `ticket_settings_page_test.dart`, `ticket_purchase_page_test.dart`, `payment_result_page_test.dart`, `my_tickets_test.dart`, `check_in_page_test.dart`, `reports_test.dart`, `formatters_test.dart`, `timeline_test.dart`, `assistant_test.dart`, `assistant_questions_test.dart` (bao gồm kiểm tra `guard()` phân quyền từng route, định dạng tiền/ngày `NFR10`, responsive không tràn màn hình `360px`–`1920px` theo `NFR09`).
- **API & Integration Testing**:
  - Xác minh chuỗi Controller → `AuthFilters` → Service → Repository → PostgreSQL 17 đối với truy vấn tìm kiếm không dấu `unaccent`, khóa bi quan `SELECT ... FOR UPDATE`, `EXCLUDE USING gist`, xử lý giao dịch khi VNPay IPN gọi về, gửi thư SMTP qua `Mailer`, lưu/xóa tệp ảnh trong `MediaStorage` (`/data/media`) và job nền `ExpiredOrderJob` (`runEvery(60.0)`).

### 2.3. Validation (Thẩm định sản phẩm trên nghiệp vụ & dữ liệu thật)

- Kiểm thử hệ thống & NFR bằng [kiem-chung-he-thong-va-nfr.py](kiem-chung-he-thong-va-nfr.py) kết hợp kiểm thử chấp nhận UAT theo kịch bản của 7 tác nhân trên dữ liệu bảo tàng thật:
  - **60 hiện vật lịch sử Việt Nam** phân bổ trên 5 khu (`KN`, `GT`, `RB`, `VN`, `HT`) trong [04_seed_hien_vat.sql](../../database/init/04_seed_hien_vat.sql) & [06_seed_hien_vat_bo_sung.sql](../../database/init/06_seed_hien_vat_bo_sung.sql), kèm **93 ảnh** và **24 video YouTube** nạp qua [nap_anh_video.py](../../database/nap_anh_video.py).
  - **4 triển lãm mẫu** thuộc đủ 3 giai đoạn `CURRENT` (2), `UPCOMING` (1), `PAST` (1) trong [05_seed_trien_lam.sql](../../database/init/05_seed_trien_lam.sql).
  - Thẩm định các ràng buộc cốt lõi: (i) ẩn tuyệt đối `conservationStatus`, `storageLocation`, `expertDescription` và ảnh `INTERNAL` đối với Biên tập viên & Khách tham quan (`NFR04`); (ii) quy trình BTV gửi duyệt → Quản lý bảo tàng duyệt (một cấp duyệt) và tự thu hồi về `DRAFT` khi sửa nội dung đã công bố (`FR11`, `FR20`, `SM01`); (iii) giữ chỗ vé `15` phút và hủy trả chỗ tự động (`FR39`, `FR41`); (iv) không bán quá sức chứa dưới tải đồng thời (`NFR07`); (v) soát mã QR một lần duy nhất cho cả đoàn đúng ngày (`FR44`, `FR45`).

---

## 3. Thiết kế ca kiểm thử theo kỹ thuật chuẩn (Sommerville Ch.08)

### 3.1. Phân vùng tương đương (EP) & Phân tích giá trị biên (BVA)

#### Bảng 3.1a — Số lượng vé mỗi đơn (`CreateOrderRequest`, `MAX_TICKETS_PER_ORDER = 10` – FR38)

| Phân vùng / Biên | Giá trị đầu vào (`items` / tổng vé) | Loại vùng | Kết quả mong đợi | Nơi kiểm chứng |
|---|---|---|---|---|
| P1: Rỗng / tổng = 0 | `items = []` hoặc `quantity = 0`, `-1` | Không hợp lệ | HTTP `400 INVALID_INPUT` (`"Cần chọn khung giờ và từ 1 đến 10 vé..."`) | `ModelsTest.cc` (`RejectsBadTickets`) |
| P2: Hợp lệ (`1..10`) | Biên dưới `1`, `2`, giữa `5`, biên trên `9`, `10` (1 hoặc nhiều loại vé cộng lại `<= 10`) | Hợp lệ | Parse thành công (`CreateOrderRequest`), HTTP `201 Created` nếu đủ `remaining` | `ModelsTest.cc`, `ticket_purchase_page_test.dart` |
| P3: Vượt quá 10 vé | Biên trên+1: `11` vé (1 dòng `quantity = 11` hoặc `6 + 5 = 11`) | Không hợp lệ | HTTP `400 INVALID_INPUT` | `ModelsTest.cc` (`RejectsBadTickets`) |
| P4: Trùng loại vé | `[{"ticketTypeId":1,"quantity":1},{"ticketTypeId":1,"quantity":1}]` | Không hợp lệ | HTTP `400 INVALID_INPUT` | `ModelsTest.cc` (`RejectsBadTickets`) |
| P5: Vượt chỗ trống còn lại | `1 <= total <= 10` nhưng `total > remaining` | Không hợp lệ (trạng thái kho) | HTTP `409 SOLD_OUT` | `TicketOrderService.cc`, `kiem-chung-he-thong-va-nfr.py` |

#### Bảng 3.1b — Trường tóm tắt `summary` (`0..200` Unicode code points – FR17, `ContentRules::countCodePoints`)

| Phân vùng / Biên | Giá trị đầu vào (số code point) | Loại vùng | Kết quả mong đợi | Nơi kiểm chứng |
|---|---|---|---|---|
| P1: Rỗng (`0` ký tự) | `""` (`0` code points) | Hợp lệ khi **lưu Nháp** / Không hợp lệ khi **Gửi duyệt** | Lưu `PUT` trả `200`; Bấm `POST /submit` trả `400 INCOMPLETE` | `ContentModelsTest.cc`, `contents_test.dart` |
| P2: Hợp lệ (`1..200`) | `1`, `10` (`"Trống đồng"` dù >10 bytes UTF-8), `199`, `200` chữ `"ố"` (>400 bytes) hoặc `200` emoji 4-byte | Hợp lệ | Lưu `200 OK`, gửi duyệt hợp lệ nếu đủ bài | `ContentRulesTest.cc`, `ContentModelsTest.cc` |
| P3: Vượt giới hạn (`>= 201`) | Biên `201` ký tự `"ố"`, hoặc `150` chữ dấu tổ hợp `"é"` (= `300` code points) | Không hợp lệ | Chặn ở client & backend trả `400 INVALID_INPUT` (`"Tóm tắt tối đa 200 ký tự"`) | `ContentModelsTest.cc`, `contents_test.dart` |

#### Bảng 3.1c — Bài giới thiệu `publicDescription` / `description` (`0..20000` Unicode code points – FR17, FR25)

| Phân vùng / Biên | Giá trị đầu vào | Loại vùng | Kết quả mong đợi | Nơi kiểm chứng |
|---|---|---|---|---|
| P1: Rỗng (`0` ký tự) | `""` (`0` code points) | Hợp lệ khi **Nháp** / Cấm khi **Gửi duyệt** | Lưu `200`; `POST /submit` trả `400 INCOMPLETE` | `ContentModelsTest.cc`, `ExhibitionModelsTest.cc` |
| P2: Hợp lệ (`1..20000`) | Biên `1`, nội dung Markdown chuẩn + `![alt](media:ID)` với `ID` là ảnh `PUBLIC` của chính hiện vật, biên `19999`, `20000` | Hợp lệ | Lưu `200 OK`; Markdown render đúng tiêu đề/đậm/nghiêng/danh sách/ảnh | `ContentModelsTest.cc`, `contents_test.dart` |
| P3: Vượt quá 20.000 | Biên `20001` code points | Không hợp lệ | HTTP `400 INVALID_INPUT` (`"Bài giới thiệu tối đa 20000 ký tự"`) | `ContentModelsTest.cc` |
| P4: Nhúng `media:ID` trái phép | `media:999` không thuộc hiện vật hoặc thuộc ảnh `visibility = 'INTERNAL'` | Không hợp lệ | HTTP `400 INVALID_INPUT` (`"Chỉ chèn được ảnh Công khai của hiện vật này"`) | `ContentService.cc` (dòng 68–75) |
| P5: Biên phụ Triển lãm | `title` (`1..200`), `caption` (`0..2000`), `items` (`0..100`, biên `101`, hiện vật chưa `PUBLISHED`) | Biên hỗn hợp | `title=0`/`201`, `caption=2001`, `items=101`, trùng `artifactId`, hiện vật `DRAFT` → `400 INVALID_INPUT` | `ExhibitionModelsTest.cc`, `ExhibitionService.cc` |

#### Bảng 3.1d — Ngày tham quan `visitDate` (`today .. today + 30` theo giờ VN – FR38)

| Phân vùng / Biên | Giá trị đầu vào | Loại vùng | Kết quả mong đợi | Nơi kiểm chứng |
|---|---|---|---|---|
| P1: Sai định dạng / ngày ảo | `"01/12/2026"`, `"2026-02-30"`, `"2027-02-29"`, `""` | Không hợp lệ | HTTP `400 INVALID_INPUT` (`"Ngày phải có dạng YYYY-MM-DD"`) | `DateTimeTest.cc`, `ModelsTest.cc` |
| P2: Quá khứ | `today - 1` (hôm qua theo `Asia/Ho_Chi_Minh`) | Không hợp lệ | HTTP `400 DATE_OUT_OF_RANGE` (`"Chỉ bán vé cho hôm nay và 30 ngày tới"`) | `TicketOrderRepository.cc` (dòng 79–81) |
| P3: Hợp lệ trong cửa sổ 30 ngày | Biên `today` (còn khung giờ chưa qua), `today + 1`, `today + 29`, biên `today + 30` (không thuộc `closed_days`) | Hợp lệ | `/public/availability` trả `closed: false` & danh sách khung giờ còn chỗ | `TicketOrderRepository.cc`, `kiem-chung-he-thong-va-nfr.py` |
| P4: Quá 30 ngày | Biên `today + 31` | Không hợp lệ | HTTP `400 DATE_OUT_OF_RANGE` | `TicketOrderService.cc` |
| P5: Ngày đóng cửa | Ngày nằm trong `today..today+30` nhưng có trong bảng `closed_days` | Không hợp lệ để đặt vé | `/availability` trả `closed: true, slots: []`; `POST /orders` trả `400 CLOSED_DAY` | `TicketOrderService.cc`, `ticket_purchase_page_test.dart` |

#### Bảng 3.1e — Khoảng ngày báo cáo doanh thu (`from`, `to`: `1..366` ngày – FR46, `RevenueQuery::MAX_DAYS = 366`)

| Phân vùng / Biên | Giá trị đầu vào (`from`, `to`) | Loại vùng | Kết quả mong đợi | Nơi kiểm chứng |
|---|---|---|---|---|
| P1: Thiếu / sai ngày | Thiếu `to`, hoặc `from = "2026-02-30"` | Không hợp lệ | HTTP `400 INVALID_INPUT` | `EmailReportTest.cc` (`RevenueQuery.ValidatesRange`) |
| P2: `from > to` (`days < 1`) | `from = "2026-11-02"`, `to = "2026-11-01"` | Không hợp lệ | HTTP `400 INVALID_INPUT` (`"Từ ngày phải trước hoặc bằng đến ngày"`) | `EmailReportTest.cc`, `reports_test.dart` |
| P3: Hợp lệ `1..366` ngày | Biên `1` ngày (`2026-11-01..2026-11-01`), `30` ngày, biên `366` ngày (`2028-01-01..2028-12-31` năm nhuận) | Hợp lệ | HTTP `200 OK`, đủ mọi ngày trong `byDay` (kể cả ngày `0`) | `EmailReportTest.cc`, `ReportRepository.cc` |
| P4: Vượt 366 ngày (`>= 367`) | Biên `367` ngày (`2027-12-31..2028-12-31`) | Không hợp lệ | HTTP `400 INVALID_INPUT` (`"Mỗi lần xem tối đa 366 ngày"`) | `EmailReportTest.cc` |

#### Bảng 3.1f — Tải ảnh lên: Magic bytes & Dung lượng (`<= 10 MB = 10.485.760 bytes` – FR13, `MediaRules`)

| Phân vùng / Biên | Giá trị đầu vào | Loại vùng | Kết quả mong đợi | Nơi kiểm chứng |
|---|---|---|---|---|
| P1: Magic bytes hợp lệ | JPEG (`FF D8 FF`), PNG (`89 50 4E 47 0D 0A 1A 0A`), WEBP (`RIFF....WEBP`) | Hợp lệ | `detectImageType()` nhận đúng MIME; `MediaService::uploadImages` trả `201` | `MediaRulesTest.cc` |
| P2: Định dạng cấm / giả mạo đuôi | Rỗng (`0 B`), 2 byte (`FF D8`), GIF (`GIF89a`), PDF (`%PDF-1.7`), WAV (`RIFF....WAVE`), text đổi đuôi `.jpg` | Không hợp lệ | `400 INVALID_FILE` (khi tải lô có 1 file sai thì **không lưu file nào**) | `MediaRulesTest.cc`, `MediaService.cc`, `artifacts_test.dart` |
| P3: Dung lượng hợp lệ (`<= 10 MB`) | `10 B`, biên `10.485.760 B` (đúng 10 MB) | Hợp lệ | `imageProblem()` trả `""`, được chấp nhận | `MediaRulesTest.cc` (`ImageProblemChecksSizeLimit`) |
| P4: Quá 10 MB | Biên `10.485.761 B` (`MAX_IMAGE_BYTES + 1`) | Không hợp lệ | Client `checkImageFile` chặn trước; Backend trả `400 INVALID_FILE` (`"ảnh lớn hơn 10 MB"`) | `MediaRulesTest.cc`, `artifacts_test.dart` |

#### Bảng 3.1g — Mật khẩu & Kiểm tra đầu vào tài khoản (NFR02, FR05, FR08, `Password.cc`, `AccountRules.cc`)

| Trường & Quy tắc | Phân vùng / Biên | Giá trị mẫu | Kết quả mong đợi | Nơi kiểm chứng |
|---|---|---|---|---|
| **Mật khẩu** (`8..72` bytes, có chữ & số) | `< 8` bytes (biên 7) | `"mk1"`, `"matkha1"` | Từ chối (`false` / `400`) | `AuthUtilsTest.cc`, `EmailReportTest.cc` |
| | `8..72` bytes đủ chữ & số | `"matkhau1"`, `"mậtkhẩu9"` (UTF-8), biên `72` bytes (`70*'a'+"12"`) | Hợp lệ (`true`), băm `$2b$12$` | `AuthUtilsTest.cc`, `auth_test.dart` |
| | Chỉ chữ hoặc chỉ số | `"matkhaumoi"`, `"12345678"`, `"1234567!"` | Từ chối (`false`) | `AuthUtilsTest.cc`, `auth_test.dart` |
| | `> 72` bytes (biên 73, giới hạn bcrypt) | `std::string(70, 'a') + "123"` (`73` bytes) | Từ chối (`false`) | `AuthUtilsTest.cc` |
| **Email** (`<= 254` ký tự, regex chuẩn) | Đúng dạng (có khoảng trắng/hoa) | `"  An.Nguyen@Gmail.COM "` | Chuẩn hóa `"an.nguyen@gmail.com"` | `AuthUtilsTest.cc`, `ModelsTest.cc` |
| | Sai dạng / thiếu domain / trùng | `"an@gmail"`, `"an gmail.com"`, `"@gmail.com"`, email đã có | Từ chối (`400` / `409 EMAIL_TAKEN`) | `AuthUtilsTest.cc`, `AuthService.cc` |
| **SĐT Thành viên** (`^0[0-9]{9}$`) | Đúng 10 số đầu `0` / sai độ dài hoặc đầu | `"0912345678"` vs `"912345678"` (9), `"09123456789"` (11), `"1912345678"`, `null` | `0912345678` hợp lệ; các trường hợp kia từ chối | `AuthUtilsTest.cc`, `ModelsTest.cc` |

---

### 3.2. Kiểm thử dựa trên trạng thái (State-based Testing)

#### Bảng 3.2a — Ma trận chuyển trạng thái cho `SM01`: Vòng đời nội dung (`DRAFT`, `PENDING`, `PUBLISHED`, `UNPUBLISHED`)

Áp dụng đồng nhất cho bài giới thiệu hiện vật (`type = artifact`) và trang triển lãm (`type = exhibition`).

| Trạng thái nguồn | Sự kiện / Hành động | Tác nhân & Điều kiện bảo vệ (Guard) | Trạng thái đích | Kết quả mong đợi (Hợp lệ / Cấm) |
|---|---|---|---|---|
| *(Khởi tạo)* | Tạo hồ sơ hiện vật / tạo triển lãm | CV tạo hiện vật (`FR09`); BTV tạo triển lãm (`FR25`) | `DRAFT` | Hợp lệ (`201 Created`) |
| `DRAFT` | Sửa hồ sơ / lưu bài / đổi ảnh bìa / sửa media | CV (hiện vật) hoặc BTV chủ sở hữu (`editor_id == me` hoặc `NULL`) | `DRAFT` | Hợp lệ (`200 OK`) |
| `DRAFT` | Xóa hồ sơ hiện vật / xóa triển lãm | CV (`DELETE /artifacts/{id}`) hoặc BTV chủ sở hữu (`DELETE /exhibitions/{id}`) | *(Đã xóa)* | Hợp lệ (`204 No Content`) |
| `DRAFT` | Gửi duyệt (`POST /contents/{type}/{id}/submit`) | BTV chủ sở hữu; đủ `summary`, `publicDescription` (và `hasCover`, `hasItems` với triển lãm) | `PENDING` | Hợp lệ (`200`), xóa `rejectReason`, gán `submittedAt` |
| `DRAFT` | Gửi duyệt khi **thiếu** nội dung bắt buộc | Thiếu `summary` / `publicDescription` / ảnh bìa / hiện vật | `DRAFT` | **Cấm** — `400 INCOMPLETE` nêu rõ phần thiếu |
| `DRAFT` | QL bấm Duyệt / Từ chối / Gỡ *(negative)* | QL gọi `/approve`, `/reject` hoặc `/unpublish` trên bài đang `DRAFT` | `DRAFT` | **Cấm** — `409 INVALID_STATE` |
| `PENDING` | QL bấm Duyệt (`POST .../approve`) | QL (`MANAGER`) | `PUBLISHED` | Hợp lệ (`200`), gán `publishedAt`, hiện trên `/public/*` |
| `PENDING` | QL bấm Từ chối (`POST .../reject`) | QL; `reason` không rỗng | `DRAFT` | Hợp lệ (`200`), lưu `rejectReason` |
| `PENDING` | QL bấm Từ chối **thiếu lý do** *(negative)* | `reason` rỗng / chỉ khoảng trắng | `PENDING` | **Cấm** — `400 INVALID_INPUT` (`"Cần nhập lý do từ chối"`) |
| `PENDING` | BTV sửa bài / đổi ảnh bìa / BTV gửi lại *(negative)* | Nội dung đang bị khóa khi `PENDING` (`FR19`) | `PENDING` | **Cấm** — sửa trả `409 CONTENT_LOCKED`; gửi lại trả `409 INVALID_STATE`; xóa trả `409` (`ARTIFACT_NOT_DRAFT` / `NOT_DRAFT`) |
| `PUBLISHED` | QL bấm Gỡ nội dung (`POST .../unpublish`) | QL (`MANAGER`, `FR24`) | `UNPUBLISHED` | Hợp lệ (`200`), ẩn khỏi `/public/*` và kết quả tìm kiếm |
| `PUBLISHED` | CV sửa hồ sơ/media **hoặc** BTV chủ sở hữu sửa bài/triển lãm | Tác động vào nội dung đã xuất bản (`FR11`, `FR20`) | `DRAFT` | Hợp lệ (`200`), **tự động đưa về Nháp** và ẩn khỏi cổng công khai |
| `PUBLISHED` | CV/BTV xóa *(negative)* | Gọi `DELETE` trên nội dung `PUBLISHED` | `PUBLISHED` | **Cấm** — `409 ARTIFACT_NOT_DRAFT` / `NOT_DRAFT` |
| `UNPUBLISHED` | CV sửa hồ sơ/media **hoặc** BTV chủ sở hữu sửa lại | Chỉnh sửa nội dung đã gỡ (`FR11`, `FR20`) | `DRAFT` | Hợp lệ (`200`), chuyển về Nháp để có thể gửi duyệt lại |
| `UNPUBLISHED` | QL bấm Gỡ lại hoặc Duyệt thẳng *(negative)* | Gọi `/unpublish` hoặc `/approve` khi đang `UNPUBLISHED` | `UNPUBLISHED` | **Cấm** — `409 INVALID_STATE` |
| *(Bất kỳ)* | BTV khác thao tác sửa / gửi duyệt / xóa *(negative)* | `editor_id != current_user.id` | *(Không đổi)* | **Cấm** — `403 NOT_OWNER` |

#### Bảng 3.2b — Ma trận chuyển trạng thái cho `SM02`: Vòng đời đơn vé (`PENDING`, `PAID`, `USED`, `CANCELLED`)

| Trạng thái nguồn | Sự kiện / Hành động | Điều kiện bảo vệ (Guard) | Trạng thái đích | Kết quả mong đợi (Hợp lệ / Cấm) |
|---|---|---|---|---|
| *(Khởi tạo)* | Thành viên đặt vé (`POST /orders`) | `visitDate` hợp lệ (`today..today+30`), không thuộc `closed_days`, `1..10` vé `<= remaining` (khóa `FOR UPDATE`) | `PENDING` | Hợp lệ (`201 Created`), giữ chỗ `HOLD_MINUTES = 15` phút, sinh `paymentUrl` VNPay |
| `PENDING` | VNPay IPN báo thất bại (`vnp_ResponseCode != "00"`) | Chữ ký HMAC-SHA512 hợp lệ (`NFR06`) | `PENDING` | Hợp lệ (`RspCode: "00"`), đơn giữ nguyên `PENDING` chờ thanh toán lại hoặc hết hạn |
| `PENDING` | VNPay IPN **sai chữ ký** *(negative)* | `VnpayGateway::verify(params) == false` | `PENDING` | **Từ chối cập nhật** — IPN trả `{"RspCode":"97","Message":"Invalid signature"}` |
| `PENDING` | VNPay IPN **sai số tiền** *(negative)* | `vnp_Amount != totalAmount * 100` | `PENDING` | **Từ chối cập nhật** — IPN trả `{"RspCode":"04","Message":"Invalid amount"}` |
| `PENDING` | VNPay IPN thành công (`00`) trong hạn 15 phút | `verify == true`, `expires_at > now()` | `PAID` | Hợp lệ (`RspCode: "00"`), sinh QR (mã `code`), gửi email vé qua `Mailer` |
| `PENDING` | Hết 15 phút (`expires_at <= now()`) + `ExpiredOrderJob` | Job chạy mỗi 60s (`FR41`) | `CANCELLED` | Hợp lệ, chuyển `CANCELLED` và trả lại chỗ (chỗ đã được giải phóng theo `expires_at > now()`) |
| `PENDING` | NV soát vé QR *(negative)* | `POST /check-in` cho mã đơn `PENDING` | `PENDING` | **Không hợp lệ** (`200` với `valid: false`, `reason: "Vé chưa được thanh toán"`) |
| `PAID` | VNPay gửi lại IPN trùng | `status == PAID` | `PAID` | IPN trả `{"RspCode":"02","Message":"Order already confirmed"}`, **không gửi lại email** |
| `PAID` | NV soát vé QR **sai ngày** *(negative)* | `visit_date != VN_NOW::date` | `PAID` | **Không hợp lệ** (`valid: false`, `reason: "Vé dành cho ngày dd/mm/yyyy, không phải hôm nay"`) |
| `PAID` | NV soát vé QR **đúng ngày** | `visit_date == VN_NOW::date`, `markUsed` chạy một câu `UPDATE ... WHERE status='PAID'` | `USED` | Hợp lệ (`valid: true`, ghi `checked_in_at = now()`, hiện số khách theo loại vé) |
| `USED` | NV quét lại vé đã dùng *(negative)* | `status == USED` | `USED` | **Không hợp lệ** (`valid: false`, `reason: "Vé đã được sử dụng lúc HH:MM ngày dd/mm/yyyy"`) |
| `CANCELLED` | VNPay IPN đến muộn hoặc NV quét vé đã hủy *(negative)* | `status == CANCELLED` hoặc `expires_at <= now()` | `CANCELLED` | IPN không đổi trạng thái (`RspCode: "02"`, ghi log đối soát); soát vé trả `valid: false` (`"Đơn đã bị hủy vì quá hạn thanh toán"`) |

---

### 3.3. Kiểm thử theo kịch bản tuần tự & tranh chấp đồng thời (Sequence & Concurrency Testing)

1. **Đặt vé & Giữ chỗ đồng thời (`SD01` – `NFR07`)**:
   - Trong `TicketOrderService::createOrder`, toàn bộ bước kiểm tra ngày, khóa hàng `time_slots` bằng `SELECT s.capacity FROM time_slots s WHERE s.id = $2 ... FOR UPDATE` (`TicketOrderRepository::lockSlotAndCountRemaining`), đếm số ghế `HELD_SEATS` (`PAID` + `USED` + `PENDING` chưa quá `expires_at`), khóa giá vé (`FOR SHARE OF t`) và chèn `ticket_orders` + `order_items` chạy trong **một giao dịch CSDL duy nhất**.
   - Kịch bản thử nhiều người đặt vé (tự động hóa trong `kiem-chung-he-thong-va-nfr.py`): tạo một khung giờ có sức chứa nhỏ (hoặc kiểm tra `remaining` thực tế), đồng thời bắn `N = 20` luồng `POST /api/v1/orders` mua vé vào cùng ngày và khung giờ đó. Kỳ vọng: tổng số vé của các đơn `201 Created` **tuyệt đối `<= remaining`**, các luồng dư nhận `409 SOLD_OUT`.
2. **Xác nhận IPN, không xử lý trùng (`SD01` – `FR40`, `NFR06`)**:
   - VNPay chuyển trình duyệt về `/api/v1/payment/return` để hiển thị trạng thái; mặc định chỉ `/api/v1/payment/ipn` (có kiểm HMAC-SHA512 và số tiền `totalAmount * 100`) mới gọi `TicketOrderRepository::markPaid`. Khi bật `VNPAY_CONFIRM_ON_RETURN`, đường trả về cũng xác nhận đơn sau khi kiểm đủ các điều kiện như IPN.
   - Gọi IPN 2 lần liên tiếp cho cùng 1 đơn: lần 1 trả `RspCode: "00"` và gửi đúng 1 email tới người đặt; lần 2 trả `RspCode: "02"` và không gửi trùng email.
3. **Soát vé QR đồng thời (`SD02` – `FR44`, `FR45`)**:
   - `TicketOrderRepository::markUsed` thực hiện một câu `UPDATE` kèm điều kiện `status = 'PAID' AND visit_date = VN_NOW::date`. Khi 2 thiết bị quầy vé gửi `POST /api/v1/check-in` cùng một mã QR trong cùng một mili-giây, chỉ duy nhất 1 request cập nhật được `affectedRows() == 1` (`valid: true`), request thứ hai nhận `valid: false` với lý do đã sử dụng.

---

## 4. Tiêu chí Vào/Ra (Entry/Exit Criteria) và Hướng dẫn thực thi

### 4.1. Tiêu chí Vào / Ra (Entry / Exit Criteria)

| Cổng kiểm soát | Tiêu chí Vào (Entry Criteria) | Tiêu chí Ra (Exit Criteria) |
|---|---|---|
| **Mức Đơn vị (Unit)** | Mã nguồn C++20 biên dịch sạch không lỗi; `flutter analyze` không có error | 100% test cases trong `backend/tests/*.cc` và `frontend/test/*.dart` PASS; CI workflow xanh |
| **Mức Tích hợp & Hệ thống** | Stack Docker (`db`, `backend`) khởi động thành công; `/api/health` và `/api/health/db` trả `200 OK`; đã chạy seed `01`–`09` và nạp ảnh/video nếu kiểm tra cổng công khai | `kiem-chung-he-thong-va-nfr.py` thoát mã `0` (100% kiểm tra NFR01, NFR03, NFR04, NFR06, NFR07, FR31, FR44 PASS) |
| **Mức Chấp nhận (UAT)** | Hoàn tất System Test không còn lỗi mức Blocker/Critical; giao diện Flutter Web kết nối được Backend | Toàn bộ 25 US, 55 FR, 13 NFR trong [ma-tran-truy-vet-va-test-case.md](ma-tran-truy-vet-va-test-case.md) được nghiệm thu PASS bởi đại diện 7 tác nhân |

### 4.2. Hướng dẫn chạy toàn bộ bộ kiểm thử (Linux / Docker)

#### Bước 1: Chạy Unit Test Backend (GoogleTest C++20, không cần cài Drogon)
```bash
cmake -S backend -B backend/build -DBUILD_SERVER=OFF -DBUILD_TESTS=ON
cmake --build backend/build -j"$(nproc)"
ctest --test-dir backend/build --output-on-failure
```

#### Bước 2: Phân tích tĩnh & Chạy Unit/Widget Test Frontend (Flutter)
```bash
cd frontend
flutter pub get
flutter analyze
flutter test
cd ..
```

#### Bước 3: Khởi động hệ thống Docker, nạp dữ liệu ảnh/video và chạy System/NFR Verification
```bash
cp -n .env.example .env
# Đảm bảo .env có POSTGRES_PASSWORD, JWT_SECRET (và VNPAY_HASH_SECRET nếu muốn test trọn luồng IPN thành công)
docker compose up --build -d

# Kiểm tra sức khỏe dịch vụ
curl -fsS http://localhost:8080/api/health
curl -fsS http://localhost:8080/api/health/db

# (Tùy chọn lần đầu) Nạp 93 ảnh và 24 video cho 60 hiện vật thật
DCSV_PASSWORD=123456789 python3 database/nap_anh_video.py http://localhost:8080

# Script tự đăng ký một Thành viên mới (email @dcsv.test) để đặt vé; nên để trống SMTP_URL khi chạy
# Chạy kiểm chứng hệ thống & NFR tự động (chế độ cơ bản)
python3 docs/kiem-thu/kiem-chung-he-thong-va-nfr.py --base-url http://localhost:8080

# Hoặc truyền thêm khóa bí mật VNPay từ .env để kiểm chứng trọn vẹn luồng IPN, chống xử lý trùng và soát vé QR 1 lần:
python3 docs/kiem-thu/kiem-chung-he-thong-va-nfr.py --base-url http://localhost:8080 --vnpay-secret "<VNPAY_HASH_SECRET>" --threads 20
```

#### Bước 4: Kiểm tra Frontend Web & email
```bash
cd frontend
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8080
```
Điền `SMTP_*` trong `.env`, đăng ký một Thành viên bằng email của chính mình rồi xác minh email đặt lại mật khẩu (`FR04`) và email vé kèm ảnh QR (`FR40`) trong hộp thư đó.
