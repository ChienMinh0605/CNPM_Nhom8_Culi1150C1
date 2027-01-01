# Mô hình Dữ liệu Vật lý (ERD – PostgreSQL 17)

Tài liệu này mô tả chi tiết lược đồ cơ sở dữ liệu quan hệ của **DCSV Digital CMS** trên **PostgreSQL 17** (`postgres:17-alpine`), bám sát 100% nguồn sự thật tại [01_extensions.sql](../../database/init/01_extensions.sql) và [02_schema.sql](../../database/init/02_schema.sql).

- **Sơ đồ nguồn chỉnh sửa:** [ERD_DCSV.drawio](ERD_DCSV.drawio)
- **Ảnh sơ đồ độ phân giải cao:** [ERD_DCSV.png](ERD_DCSV.png)

![Sơ đồ Thực thể – Liên kết Vật lý DCSV Digital CMS](ERD_DCSV.png)

---

## 1. Tổng quan lược đồ và dữ liệu hạt giống

Lược đồ gồm **12 bảng vật lý** (và bảng `assistant_questions` thêm sau ở `09_cau_hoi_tro_ly.sql`, không liên kết bảng nào, chưa có trên sơ đồ) thuộc 4 phân hệ (`E01`, `E02`, `E03`, `E05`), cộng 1 extension và 1 kiểu miền tùy biến:

- **Extension:** `unaccent` ([01_extensions.sql](../../database/init/01_extensions.sql)) phục vụ tìm kiếm tiếng Việt không dấu và không phân biệt hoa thường (`FR31`).
- **Kiểu dữ liệu tùy biến:** `CREATE TYPE timerange AS RANGE (subtype = time)` ([02_schema.sql](../../database/init/02_schema.sql)) cho ràng buộc loại trừ chống chồng lấn khung giờ (`FR36`).
- **Bộ dữ liệu hạt giống (Seed data):**
  - [03_seed.sql](../../database/init/03_seed.sql): **5 tài khoản** thử cho 5 vai trò nội bộ (Thành viên tự đăng ký), **5 khu trưng bày** theo dòng thời gian (`KN`, `GT`, `RB`, `VN`, `HT`) và **4 loại vé** (*Người lớn*, *Sinh viên*, *Trẻ em*, *Người cao tuổi*).
  - [04_seed_hien_vat.sql](../../database/init/04_seed_hien_vat.sql) & [06_seed_hien_vat_bo_sung.sql](../../database/init/06_seed_hien_vat_bo_sung.sql): **60 hiện vật lịch sử Việt Nam** đã xuất bản kèm mô tả chuyên môn, mô tả công chúng và thuyết minh cho 5 khu (được bổ sung **93 ảnh** và **24 video YouTube** qua [nap_anh_video.py](../../database/nap_anh_video.py)).
  - [05_seed_trien_lam.sql](../../database/init/05_seed_trien_lam.sql): **4 triển lãm** mẫu (`2 CURRENT`, `1 UPCOMING`, `1 PAST`) liên kết tới các hiện vật qua `exhibition_items`.

---

## 2. Đặc tả chi tiết 12 bảng vật lý

### 2.1. Phân hệ E01 – Người dùng & Phiên

| Bảng | Khóa chính | Cột chính & Kiểu PostgreSQL | Khóa ngoại & Toàn vẹn |
|---|---|---|---|
| `accounts` | `id BIGSERIAL` | `full_name TEXT`, `email TEXT`, `phone TEXT`, `password_hash TEXT` (bcrypt), `role TEXT`, `locked BOOLEAN`, `session_version INTEGER`, `created_at TIMESTAMPTZ` | — |
| `password_resets` | `token_hash TEXT` | `account_id BIGINT`, `created_at TIMESTAMPTZ`, `expires_at TIMESTAMPTZ`, `used_at TIMESTAMPTZ` | `account_id → accounts(id) ON DELETE CASCADE` |

### 2.2. Phân hệ E02 – Hiện vật & Tài nguyên số

| Bảng | Khóa chính | Cột chính & Kiểu PostgreSQL | Khóa ngoại & Toàn vẹn |
|---|---|---|---|
| `zones` | `id BIGSERIAL` | `code TEXT UNIQUE`, `name TEXT`, `period_range TEXT`, `description TEXT`, `sort_order INTEGER`, `cover_file TEXT`, `cover_content_type TEXT`, `next_seq INTEGER` | — |
| `artifacts` | `id BIGSERIAL` | `code TEXT UNIQUE`, `zone_id BIGINT`, `name TEXT`, `dating TEXT`, `year_from INTEGER`, `year_to INTEGER`, `material TEXT`, `dimensions TEXT`, `discovery_place TEXT`, `conservation_status TEXT` *(nội bộ)*, `storage_location TEXT` *(nội bộ)*, `expert_description TEXT`, `status TEXT`, `created_by BIGINT`, `created_at TIMESTAMPTZ`, `updated_at TIMESTAMPTZ`, `summary TEXT`, `public_description TEXT`, `editor_id BIGINT`, `reject_reason TEXT`, `submitted_at TIMESTAMPTZ`, `published_at TIMESTAMPTZ` | `zone_id → zones(id) ON DELETE RESTRICT`; `created_by → accounts(id)` (NOT NULL, phía `accounts` là `1`); `editor_id → accounts(id)` (**cho phép NULL** khi bài chưa có Biên tập viên lưu, phía `accounts` là `0..1`) — hai khóa ngoại độc lập, vẽ thành hai quan hệ riêng trong ERD |
| `media_assets` | `id BIGSERIAL` | `artifact_id BIGINT`, `type TEXT`, `file_key TEXT`, `content_type TEXT`, `youtube_id TEXT`, `title TEXT`, `source TEXT`, `license TEXT`, `visibility TEXT`, `sort_order INTEGER`, `is_cover BOOLEAN` | `artifact_id → artifacts(id) ON DELETE CASCADE` |

> **Lưu ý về phân mảnh theo chiều ngang / dọc giữa E02 và E03:** Bảng `artifacts` lưu cả thông tin chuyên môn nội bộ (`conservation_status`, `storage_location`, `expert_description`) do `CURATOR` nhập lẫn phần biên tập công chúng (`summary`, `public_description`, `editor_id`, `reject_reason`, `submitted_at`, `published_at`) do `EDITOR`/`MANAGER` vận hành. Tầng `ArtifactRepository` và `PublicRepository` kiểm soát nghiêm ngặt các cột trả ra theo vai trò để bảo đảm `NFR04`.

### 2.3. Phân hệ E03 – Triển lãm

| Bảng | Khóa chính | Cột chính & Kiểu PostgreSQL | Khóa ngoại & Toàn vẹn |
|---|---|---|---|
| `exhibitions` | `id BIGSERIAL` | `title TEXT`, `summary TEXT`, `public_description TEXT`, `start_date DATE`, `end_date DATE`, `cover_file TEXT`, `cover_content_type TEXT`, `status TEXT`, `editor_id BIGINT`, `reject_reason TEXT`, `submitted_at TIMESTAMPTZ`, `published_at TIMESTAMPTZ`, `created_at TIMESTAMPTZ`, `updated_at TIMESTAMPTZ` | `editor_id → accounts(id)` |
| `exhibition_items` | `(exhibition_id, artifact_id)` | `exhibition_id BIGINT`, `artifact_id BIGINT`, `sort_order INTEGER`, `caption TEXT` | `exhibition_id → exhibitions(id) ON DELETE CASCADE`; `artifact_id → artifacts(id) ON DELETE CASCADE` |

### 2.4. Phân hệ E05 – Bán vé & Soát vé

| Bảng | Khóa chính | Cột chính & Kiểu PostgreSQL | Khóa ngoại & Toàn vẹn |
|---|---|---|---|
| `ticket_types` | `id BIGSERIAL` | `name TEXT`, `audience TEXT`, `price INTEGER`, `active BOOLEAN` | — |
| `time_slots` | `id BIGSERIAL` | `start_time TIME`, `end_time TIME`, `capacity INTEGER` | — |
| `closed_days` | `day DATE` | `reason TEXT` | — (bảng tra cứu độc lập theo ngày đóng cửa) |
| `ticket_orders` | `id BIGSERIAL` | `code TEXT UNIQUE DEFAULT upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 12))`, `member_id BIGINT`, `visit_date DATE`, `time_slot_id BIGINT`, `status TEXT`, `total_amount INTEGER`, `created_at TIMESTAMPTZ`, `expires_at TIMESTAMPTZ`, `paid_at TIMESTAMPTZ`, `checked_in_at TIMESTAMPTZ` | `member_id → accounts(id)`; `time_slot_id → time_slots(id)` |
| `order_items` | `(order_id, ticket_type_id)` | `order_id BIGINT`, `ticket_type_id BIGINT`, `quantity INTEGER`, `unit_price INTEGER` | `order_id → ticket_orders(id) ON DELETE CASCADE`; `ticket_type_id → ticket_types(id)` |

---

## 3. Ràng buộc CHECK, UNIQUE, EXCLUDE và Chỉ mục (Index)

| Bảng | Loại & Tên ràng buộc / Index | Biểu thức chính xác trong `02_schema.sql` | Ý nghĩa nghiệp vụ & NFR |
|---|---|---|---|
| `accounts` | `CHECK` (định dạng SĐT) | `phone ~ '^0[0-9]{9}$'` | SĐT Việt Nam 10 chữ số bắt đầu bằng `0` (`FR08`) |
| `accounts` | `CHECK` (SĐT Thành viên) | `role <> 'MEMBER' OR phone IS NOT NULL` | Tài khoản Thành viên bắt buộc có SĐT; nhân viên được để `NULL` |
| `accounts` | `CHECK` (vai trò) | `role IN ('ADMIN','MANAGER','CURATOR','EDITOR','TICKET_STAFF','MEMBER')` | Đúng 5 vai trò nội bộ + Thành viên (`FR05`, `FR08`) |
| `accounts` | `UNIQUE INDEX accounts_email` | `ON accounts (lower(email))` | Chống đăng ký trùng email không phân biệt chữ hoa/thường |
| `password_resets` | `INDEX password_resets_account` | `ON password_resets (account_id)` | Tăng tốc hủy các token đặt lại cũ của cùng tài khoản (`FR04`) |
| `zones` | `UNIQUE` / `CHECK` | `code UNIQUE`; `name <> ''`; `period_range <> ''` | Mã khu (`KN`, `GT`, `RB`, `VN`, `HT`) cố định làm gốc cấp mã hiện vật |
| `artifacts` | `UNIQUE` / `CHECK` | `code UNIQUE`; `name <> ''`; `material <> ''`; `status IN ('DRAFT','PENDING','PUBLISHED','UNPUBLISHED')` | Mã `DCSV-[KHU]-[4 số]` duy nhất (`FR10`); vòng đời `SM01` |
| `artifacts` | `INDEX` | `artifacts_zone (zone_id)`, `artifacts_status (status)`, `artifacts_editor (editor_id)` | Tăng tốc lọc cổng công khai, hàng chờ duyệt và `Nội dung của tôi` (`NFR01`) |
| `media_assets` | `CHECK` (định dạng & NFR13) | `type IN ('IMAGE','VIDEO')`; `visibility IN ('PUBLIC','INTERNAL')`; `type <> 'IMAGE' OR (file_key IS NOT NULL AND content_type IS NOT NULL)`; `type <> 'VIDEO' OR youtube_id IS NOT NULL`; `visibility = 'INTERNAL' OR (source <> '' AND license <> '')`; `NOT is_cover OR type = 'IMAGE'` | Ngăn dữ liệu mồ côi giữa ảnh/video; ép buộc ảnh `PUBLIC` phải có nguồn & giấy phép (`NFR13`); chỉ `IMAGE` mới được làm ảnh đại diện |
| `media_assets` | `UNIQUE INDEX media_assets_one_cover` | `ON media_assets (artifact_id) WHERE is_cover` | Partial unique index bảo đảm mỗi hiện vật có **tối đa 1 ảnh đại diện** |
| `artifacts` | `CHECK artifacts_years` (`08_dong_thoi_gian.sql`) | `year_from`, `year_to` cùng `NULL` hoặc cùng có giá trị; `year_from <= year_to`; cả hai khác `0` | Khoảng năm để xếp dòng thời gian (`FR48`), số âm là trước Công nguyên |
| `media_assets` | `CHECK` & `UNIQUE INDEX media_assets_one_audio` (`07_thuyet_minh.sql`) | `type` nhận thêm `'AUDIO'`; `type <> 'AUDIO' OR (file_key IS NOT NULL AND content_type IS NOT NULL)`; `ON media_assets (artifact_id) WHERE type = 'AUDIO'` | Mỗi hiện vật có **tối đa 1 bản thuyết minh** (`FR49`) |
| `assistant_questions` | `09_cau_hoi_tro_ly.sql` | `id UUID`, `asked_at`, `question`, `answer`, `unanswered BOOLEAN`, `helpful BOOLEAN` | Câu khách hỏi trợ lý AI (`FR54`): không lưu tài khoản hay địa chỉ IP, câu cũ hơn 90 ngày tự xóa khi có câu mới |
| `media_assets` | `INDEX media_assets_artifact` | `ON media_assets (artifact_id, sort_order)` | Tải danh sách tài nguyên đúng thứ tự hiển thị |
| `exhibitions` | `CHECK` & `INDEX` | `title <> ''`; `end_date > start_date`; `status IN (...)`; `exhibitions_status (status, start_date)`, `exhibitions_editor (editor_id)` | Bảo đảm ngày kết thúc sau ngày bắt đầu (`FR25`) và truy vấn giai đoạn `CURRENT`/`UPCOMING`/`PAST` (`FR33`) |
| `exhibition_items` | `INDEX exhibition_items_artifact` | `ON exhibition_items (artifact_id)` | Tăng tốc truy vấn liên kết hiện vật – triển lãm |
| `ticket_types` | `CHECK` | `price >= 0` | Giá vé nguyên VNĐ không âm (`FR34`) |
| `time_slots` | `CHECK` & `EXCLUDE` | `capacity > 0`; `start_time < end_time`; `CONSTRAINT time_slots_no_overlap EXCLUDE USING gist (timerange(start_time, end_time) WITH &&)` | Cấm tuyệt đối 2 khung giờ giao nhau kể cả khi chèn song song; cho phép hai khung liền nhau tại biên `[)` (`FR36` → `409 TIME_SLOT_OVERLAP`) |
| `ticket_orders` | `CHECK` & `INDEX` | `status IN ('PENDING','PAID','USED','CANCELLED')`; `total_amount >= 0`; `ticket_orders_slot_day (time_slot_id, visit_date)`, `ticket_orders_member (member_id)` | Vòng đời `SM02`; tăng tốc đếm chỗ trống `HELD_SEATS` và trang *Vé của tôi* (`FR42`, `NFR01`) |
| `order_items` | `CHECK` | `quantity > 0`; `unit_price >= 0` | Lưu giá tại thời điểm mua (`unit_price` snapshot – `NFR08`) |

---

## 4. Ánh xạ Mô hình OOP (CD01) xuống CSDL Quan hệ (ERD)

Thiết kế lược đồ vật lý chuyển hóa trung thực ngữ nghĩa **Composition (Hợp thành ◆)** và **Aggregation (Tập hợp ◇)** từ sơ đồ lớp khái niệm [CD01_MoHinhKhaiNiem.png](uml/Class/CD01_MoHinhKhaiNiem.png) sang hành vi toàn vẹn tham chiếu của PostgreSQL 17:

| Quan hệ trong OOP (`CD01` / Models C++) | Quan hệ vật lý trong `02_schema.sql` | Chính sách xóa (`ON DELETE`) | Giải thích kỹ thuật & mã lỗi API tương ứng |
|---|---|---|---|
| **Composition**: `Account ◆──▶ PasswordReset` | `password_resets.account_id → accounts(id)` | **`ON DELETE CASCADE`** | Token đặt lại mật khẩu không có ý nghĩa độc lập ngoài tài khoản; xóa tài khoản sẽ xóa toàn bộ token đặt lại liên quan. |
| **Composition**: `Artifact ◆──▶ MediaAsset` | `media_assets.artifact_id → artifacts(id)` | **`ON DELETE CASCADE`** | Tệp ảnh/video được tải lên gắn vòng đời riêng với từng hiện vật (`FR13`, tách biệt quyền `INTERNAL`/`PUBLIC` theo `NFR04`). Khi xóa hồ sơ `DRAFT` (`ArtifactRepository::removeDraft`), CSDL tự xóa `media_assets` và service xóa các tệp vật lý tương ứng trong `MediaStorage`. |
| **Composition**: `Exhibition ◆──▶ ExhibitionItem` | `exhibition_items.exhibition_id → exhibitions(id)` | **`ON DELETE CASCADE`** | Dòng hiện vật kèm thứ tự và lời dẫn (`caption`) thuộc trọn về một trang triển lãm (`FR26`). Xóa triển lãm `DRAFT` xóa toàn bộ `exhibition_items`. *(Ngoài ra `exhibition_items.artifact_id` cũng đặt `ON DELETE CASCADE` ở SQL để tự dọn dòng tham chiếu nếu một hiện vật bị xóa ở pha Nháp).* |
| **Composition**: `TicketOrder ◆──▶ OrderItem` | `order_items.order_id → ticket_orders(id)` | **`ON DELETE CASCADE`** | Dòng vé (`OrderItem`) là thành phần nội tại của một đơn vé (`TicketOrder`), không tồn tại độc lập bên ngoài đơn. |
| **Aggregation**: `ExhibitionZone ◇──▶ Artifact` | `artifacts.zone_id → zones(id)` | **`ON DELETE RESTRICT`** *(tường minh)* | Hiện vật có thể chuyển giữa các khu trưng bày mà không mất hồ sơ. Khi khu vẫn còn hiện vật, PostgreSQL trả SQLSTATE `23503` (`foreign_key_violation`), `ZoneService::remove` chuyển thành `409 ZONE_HAS_ARTIFACTS` (`FR16`). |
| **Bảo toàn lịch sử giao dịch**: `TicketType ───▶ OrderItem` | `order_items.ticket_type_id → ticket_types(id)` | **`NO ACTION` (mặc định, hành vi như `RESTRICT`)** | Không dùng `CASCADE` để chặn xóa loại vé đã từng bán trong lịch sử (`23503` → `TicketTypeService::remove` trả `409 TICKET_TYPE_IN_USE`); quản lý chỉ có thể tắt `active = FALSE` (`FR35`). |
| **Bảo toàn lịch sử giao dịch**: `TimeSlot ───▶ TicketOrder` | `ticket_orders.time_slot_id → time_slots(id)` | **`NO ACTION` (mặc định, hành vi như `RESTRICT`)** | Chặn xóa khung giờ đã có đơn đặt (`23503` → `TimeSlotService::remove` trả `409 TIME_SLOT_IN_USE`). |
| **Bảo toàn lịch sử tác giả & đơn hàng**: `Account ───▶ Artifact / Exhibition / TicketOrder` | `artifacts.created_by` (`1`), `artifacts.editor_id` (`0..1`, cho phép NULL), `exhibitions.editor_id` (`1`), `ticket_orders.member_id` (`1`) `→ accounts(id)` | **`NO ACTION` (mặc định, hành vi như `RESTRICT`)** | Bảo toàn dấu vết biên tập và giao dịch tài chính; hệ thống dùng cơ chế khóa tài khoản (`accounts.locked = TRUE`, `FR02`, `FR06`) thay cho xóa vật lý tài khoản. |

### Ghi chú đối chiếu `CD01` (Model khái niệm) vs. `02_schema.sql` (CSDL vật lý)

- **Thực thể `Payment` trong `CD01`:** Ở giai đoạn thiết kế chi tiết và cài đặt, do hệ thống không lưu thông tin thẻ và mọi giao dịch thành công xác thực qua VNPay IPN (`NFR06`) được ghi nhận trực tiếp qua trạng thái `status`, `code` (`vnp_TxnRef`), `total_amount` và `paid_at` của bảng `ticket_orders`, nhóm không tách thêm bảng `payments` dư thừa trong `02_schema.sql`.
- **Cột `qrCode` trong `CD01`:** `ticket_orders.code` (chuỗi ngẫu nhiên 12 ký tự chữ hoa trích từ `gen_random_uuid()`) đồng thời đóng vai trò mã đơn, `vnp_TxnRef` và nội dung mã QR, giúp giảm dư thừa cột và bảo đảm tính duy nhất qua chỉ mục `UNIQUE`.
