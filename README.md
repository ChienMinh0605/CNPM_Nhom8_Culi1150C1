# DCSV Digital CMS

**Phần mềm quản lý nội dung và tài nguyên số bảo tàng tích hợp (Museum Digital CMS)**, áp dụng cho **Bảo tàng Dòng chảy Sử Việt (DCSV)** – một bảo tàng lịch sử Việt Nam giả định, trưng bày theo 5 khu: Khởi nguồn (`KN`), Giao thoa (`GT`), Rồng bay (`RB`), Vững nền (`VN`), Hoàng triều (`HT`).

Đồ án môn Công nghệ phần mềm – Nhóm 8 (`Culi1150C1`). Bản chạy thật: <https://dongchaysuvietcms.id.vn>.

> **Trạng thái:** Đã hoàn thiện toàn bộ **6 Epics (`E01`–`E06`)**, **22 User Stories (`US01`–`US22`)**, **46 yêu cầu chức năng (`FR01`–`FR46`)** và **13 yêu cầu phi chức năng (`NFR01`–`NFR13`)**, kèm kiến trúc 4+1, ERD 12 bảng PostgreSQL 17, bộ dữ liệu mẫu thật và hệ thống kiểm thử V-Model 3 lớp.
>
> **Mở rộng sau bảo vệ (E07):** dòng thời gian hiện vật (`US23`), thuyết minh giọng nói (`US25`) và trợ lý hỏi đáp AI (`US26`).

---

## Hệ thống làm gì

Một luồng hoàn chỉnh khép kín: **nhập hiện vật & tải tài nguyên số → viết mô tả công chúng & lập triển lãm → gửi duyệt và Quản lý bảo tàng duyệt (DRAFT → PENDING → PUBLISHED) → khách xem & tìm kiếm → mua vé online VNPay → soát vé QR & báo cáo doanh thu**.

| Epic | Nội dung | User Story | Yêu cầu chức năng |
|---|---|---|---|
| **E01** | Quản lý người dùng & phân quyền (6 vai trò) | `US01`–`US04` | `FR01`–`FR08` |
| **E02** | Quản lý hiện vật, tài nguyên số & khu trưng bày | `US05`–`US07` | `FR09`–`FR16` |
| **E03** | Biên tập và duyệt nội dung (`DRAFT → PENDING → PUBLISHED → UNPUBLISHED`) | `US08`–`US11` | `FR17`–`FR27` |
| **E04** | Cổng thông tin công khai (tìm kiếm không dấu `unaccent`, triển lãm) | `US12`–`US16` | `FR28`–`FR33` |
| **E05** | Bán vé online (VNPay Sandbox, giữ chỗ 15 phút) & soát vé QR | `US17`–`US21` | `FR34`–`FR45` |
| **E06** | Thống kê doanh thu và lượt khách vào cổng | `US22` | `FR46` |

Tác nhân: Quản trị viên (`ADMIN`), Quản lý bảo tàng (`MANAGER`), Chuyên viên sưu tập (`CURATOR`), Biên tập viên (`EDITOR`), Nhân viên quầy vé (`TICKET_STAFF`) *(nội bộ)*; Khách tham quan, Thành viên (`MEMBER`) *(công chúng)*.

---

## Kiến trúc tổng quan & Công nghệ

- **Kiến trúc:** Tách biệt Frontend – Backend qua REST API (`NFR12`), tổ chức theo Mô hình 4+1 (`docs/thiet-ke/kien-truc.md`), Backend phân tầng một chiều `Controller → Service → Repository → Model / Integration / Utils`, Frontend dùng Observer Pattern (`Session extends ChangeNotifier`, `ListenableBuilder`, `GoRouter`).
- **CSDL & Dữ liệu thật:** PostgreSQL 17 (`postgres:17-alpine`, 13 bảng vật lý, `unaccent`, `EXCLUDE USING gist`, `SELECT ... FOR UPDATE`), nạp sẵn **5 khu trưng bày**, **60 hiện vật lịch sử Việt Nam**, **93 ảnh**, **24 video YouTube**, **4 triển lãm** (`2 CURRENT`, `1 UPCOMING`, `1 PAST`), **4 loại vé** và **5 tài khoản thử** cho 5 vai trò nội bộ (Thành viên tự đăng ký bằng email).

| Thành phần | Công nghệ / Triển khai |
|---|---|
| **Giao diện** | Flutter Web (`>= 3.47.0` / Dart `^3.13.0`): cổng công khai, trang quản trị, màn hình soát vé (`mobile_scanner`, `qr_flutter`, `go_router`) |
| **Backend** | C++20 + Drogon REST API (`dcsv_core`, `dcsv_models`, `dcsv_server`), `libqrencode`, OpenSSL HMAC, bcrypt (`libxcrypt`), `ExpiredOrderJob` |
| **CSDL** | PostgreSQL 17 (`postgres:17-alpine`, extension `unaccent`, kiểu `timerange`) |
| **Hạ tầng Docker** | `docker-compose.yml` gồm **2 containers**: `db` (`:5432`), `backend` (`:8080`, volume `media_data:/data/media`) |
| **Tích hợp ngoài** | `PaymentGateway` → `VnpayGateway` (VNPay Sandbox), `EmailSender` → `Mailer` (Gmail SMTP qua `libcurl`), `ImageStorage` → `MediaStorage`, `ChatModel` → `OpenAiChatModel` (Gemini, DeepSeek hoặc mô hình tự chạy) |
| **Kiểm thử (V&V)** | 3 lớp: **13 file GoogleTest C++** (`backend/tests`), **16 file Flutter test** (`frontend/test`), **System & NFR Python script** (`docs/kiem-thu/kiem-chung-he-thong-va-nfr.py`) |

---

## Cấu trúc thư mục

```text
backend/            Máy chủ REST C++20 + Drogon
  src/controllers   15 REST Controllers (chỉ xử lý HTTP, gọi Service)
  src/services      14 Services (quy tắc nghiệp vụ, giao dịch, tích hợp)
  src/repositories  12 Repositories (truy vấn SQL PostgreSQL 17)
  src/models        Thực thể (Content, Artifact, Exhibition, TicketOrder...) & DTO
  src/filters       Bộ lọc xác thực JWT và phân quyền theo vai trò (AuthFilters)
  src/integrations  Interface & cài đặt: PaymentGateway/VnpayGateway, EmailSender/Mailer, ImageStorage/MediaStorage
  src/jobs          Tác vụ định kỳ hủy đơn quá hạn 15 phút (ExpiredOrderJob)
  src/utils         Logic thuần C++ (Jwt, Password, VnpaySignature, QrPng, ContentRules, MediaRules...)
  tests             12 bộ Unit Test (GoogleTest v1.15.2)
frontend/           Giao diện Flutter Web
  lib/core          Cấu hình, ApiClient, Session (ChangeNotifier), GoRouter, Theme, Formatters
  lib/features      portal (cổng công khai & mua vé), auth, admin, checkin
  test              16 bộ Unit & Widget Test (flutter test)
database/           Tài nguyên CSDL & dữ liệu mẫu
  init/             01_extensions.sql .. 09_cau_hoi_tro_ly.sql (60 hiện vật, 4 triển lãm, 4 loại vé, 5 tài khoản nội bộ)
  anh-hien-vat/     93 ảnh & video.json (24 video YouTube)
  anh-bia-khu/      5 ảnh bìa khu trưng bày & nguon.json (nguồn, giấy phép)
  nap_anh_video.py  Script nạp ảnh và video vào backend qua API
  tao_thuyet_minh.py, nap_thuyet_minh.py  Tạo file thuyết minh bằng VieNeu-TTS rồi nạp qua API
docs/               Tài liệu đặc tả, kiến trúc 4+1, ERD, API, UML, V-Model, RTM, backlog, báo cáo & slide
deploy/             Caddyfile.tunnel: phục vụ Flutter Web và chuyển tiếp /api/* khi triển khai
docker-compose.yml  2 containers: db (PostgreSQL 17) + backend (:8080)
docker-compose.cloudflare.yml  Thêm web (Caddy) + cloudflared để chạy HTTPS
```

---

## Chạy dự án

### Cần cài trước

- Git
- Docker và Docker Compose (`docker compose`)
- Flutter SDK bản stable từ `3.47` trở lên (để chạy/build frontend)
- Python 3 *(tùy chọn, dùng cho script nạp ảnh/video và script kiểm chứng hệ thống/NFR)*

### 1. Lấy mã nguồn và tạo file cấu hình

```bash
git clone https://github.com/ChienMinh0605/CNPM_Nhom8_Culi1150C1.git
cd CNPM_Nhom8_Culi1150C1
cp .env.example .env
```

Mở `.env` và đổi `POSTGRES_PASSWORD`, `JWT_SECRET` (cùng `VNPAY_TMN_CODE`, `VNPAY_HASH_SECRET` nếu chạy thanh toán VNPay Sandbox).

### 2. Khởi động CSDL, Backend và nạp ảnh/video

```bash
docker compose up --build -d
```

Kiểm tra dịch vụ:

```bash
curl http://localhost:8080/api/health
curl http://localhost:8080/api/health/db
```

Kết quả mong đợi: `{"service":"dcsv-backend","status":"ok"}` và `{"database":"ok"}`.

Nạp **93 ảnh**, **24 video YouTube** và **60 bài thuyết minh** cho 60 hiện vật thật (lần đầu khi volume còn trống; chạy lại nhiều lần vẫn an toàn):

```bash
DCSV_PASSWORD=123456789 python3 database/nap_anh_video.py http://localhost:8080
DCSV_PASSWORD=123456789 python3 database/nap_thuyet_minh.py http://localhost:8080
```

Muốn nhận email (đặt lại mật khẩu, vé kèm QR) thì điền các biến `SMTP_*` trong `.env` rồi thử bằng tài khoản đăng ký với email của chính bạn. Để trống `SMTP_URL` thì backend không gửi thư, chỉ ghi lỗi vào log.

Muốn bật trợ lý hỏi đáp thì điền `AI_BASE_URL`, `AI_API_KEY`, `AI_MODEL` trong `.env` (hướng dẫn ngay trong `.env.example`) rồi chạy lại `docker compose up -d`. Để trống thì trợ lý báo chưa được bật. Câu hỏi của khách được gửi tới dịch vụ AI đã chọn.

### 3. Chạy Frontend (Flutter Web)

```bash
cd frontend
flutter pub get
flutter run -d chrome --web-port 5180 --dart-define=API_BASE_URL=http://localhost:8080
```

Giữ cổng `5180` vì `VNPAY_RETURN_URL` và `FRONTEND_URL` mặc định trong `.env.example` trỏ về cổng này.

Nếu Flutter báo thiếu tệp nền tảng web, chạy `flutter create --platforms web .` một lần trong `frontend/`.

### 4. Triển khai công khai qua HTTPS (tùy chọn)

Tạo một Cloudflare Tunnel trỏ tên miền về `http://web:80`, rồi điền vào `.env`: `CLOUDFLARE_TUNNEL_TOKEN`, `FRONTEND_URL`, `CORS_ALLOWED_ORIGIN`, `VNPAY_RETURN_URL` theo tên miền của bạn và các biến `SMTP_*`. Sau đó chạy:

```bash
cd frontend && flutter build web --release --pwa-strategy=none --dart-define=API_BASE_URL=https://<ten-mien> && cd ..
docker compose -f docker-compose.yml -f docker-compose.cloudflare.yml up --build -d
```

Trước khi mở cho người ngoài, phải đổi mật khẩu hoặc xóa 5 tài khoản thử (xem [database/README.md](database/README.md)).

---

## Chạy kiểm thử (3 lớp V&V)

### Lớp 1: Unit Test Backend (C++20 / GoogleTest — 12 tệp test, không cần cài Drogon)

```bash
cmake -S backend -B backend/build -DBUILD_SERVER=OFF -DBUILD_TESTS=ON
cmake --build backend/build
ctest --test-dir backend/build --output-on-failure
```

### Lớp 2: Phân tích tĩnh & Unit/Widget Test Frontend (Flutter — 13 tệp test)

```bash
cd frontend
flutter analyze
flutter test
```

### Lớp 3: Kiểm chứng Hệ thống & NFR tự động (Python 3 stdlib, yêu cầu Docker stack đang chạy)

```bash
python3 docs/kiem-thu/kiem-chung-he-thong-va-nfr.py --base-url http://localhost:8080
# Kèm kiểm chứng trọn luồng VNPay IPN, Idempotency & Soát vé QR 1 lần:
python3 docs/kiem-thu/kiem-chung-he-thong-va-nfr.py --base-url http://localhost:8080 --vnpay-secret "<VNPAY_HASH_SECRET>" --threads 20
```

Chi tiết chiến lược V-Model và 33 ca kiểm thử hệ thống xem tại [Kế hoạch kiểm thử V-Model](docs/kiem-thu/ke-hoach-kiem-thu-v-model.md) và [Ma trận truy vết RTM](docs/kiem-thu/ma-tran-truy-vet-va-test-case.md).

---

## Tài liệu dự án

| Tài liệu | Nội dung chính |
|---|---|
| [Đặc tả yêu cầu (SRS)](docs/yeu-cau/DacTaYeuCau_DCSV_DigitalCMS.docx) | 22 User Stories (`US01`–`US22`), 46 FR (`FR01`–`FR46`), 13 NFR (`NFR01`–`NFR13`) |
| [Ma trận phân quyền v1.0](docs/yeu-cau/MaTranPhanQuyen_DCSV_DigitalCMS_v10.docx) | Phạm vi truy cập và hành động của 6 vai trò & khách |
| [Kiến trúc hệ thống 4+1](docs/thiet-ke/kien-truc.md) | 4+1 Views, MVC + Service + Repository, OOP, Observer Pattern, quyết định thiết kế |
| [Mô hình dữ liệu vật lý (ERD)](docs/thiet-ke/erd.md) | 12 bảng PostgreSQL 17, [ERD_DCSV.png](docs/thiet-ke/ERD_DCSV.png), ánh xạ Composition/Aggregation |
| [Đặc tả REST API chính thức](docs/thiet-ke/api.md) | Toàn bộ endpoint E01–E06, payload JSON và mã lỗi |
| [Danh mục tài liệu & Sơ đồ UML](docs/README.md) | Tổng hợp sơ đồ tổng quan (Hình 1), 12 sơ đồ UML (Hình 2–13), ERD (Hình 14), V-Model (Hình 15) |
| [Kế hoạch kiểm thử V-Model](docs/kiem-thu/ke-hoach-kiem-thu-v-model.md) | Ánh xạ V-Model, phân biệt Verification/Validation, thiết kế ca kiểm thử EP/BVA/State |
| [Ma trận truy vết & Test Case (RTM)](docs/kiem-thu/ma-tran-truy-vet-va-test-case.md) | Phủ 100% 22 US / 46 FR / 13 NFR và 33 ca kiểm thử trọng yếu |
| [Nguồn dữ liệu hiện vật](docs/du-lieu/nguon-hien-vat.md) | Nguồn khảo cổ, hình ảnh, giấy phép của 60 hiện vật trong 5 khu |
| [Backlog theo sprint](docs/quan-ly/backlog.md) | Tiến độ hoàn thiện 3 sprint và phân công thành viên |
| [Quản lý rủi ro](docs/quan-ly/quan-ly-rui-ro.md) | 10 rủi ro chính, xác suất, hậu quả và biện pháp |
| [Báo cáo cuối kỳ](docs/bao-cao/bao-cao-cuoi-ky.pdf) · [Slide](docs/bao-cao/slide-cuoi-ky.pdf) | Bản PDF nộp cuối kỳ, đã lược mã số sinh viên |
| [Quy ước làm việc của nhóm](CONTRIBUTING.md) | Quy trình Git, quy chuẩn mã nguồn C++/Flutter và Pull Request |

---

## Nhóm thực hiện

Nhóm 8 – `Culi1150C1`, môn Công nghệ phần mềm, Khoa Điện tử và Trí tuệ nhân tạo,
Trường Đại học Bách khoa – Đại học Đà Nẵng.

- **Lê Minh Chiến** — Bán vé, soát vé (`E05`) & kiểm thử phân hệ; tích hợp, triển khai, điều phối kiểm thử tích hợp
- **Nguyễn Đức Hải** — Hiện vật, biên tập, duyệt nội dung, báo cáo (`E02`, `E03`, `E06`) & kiểm thử phân hệ
- **Đinh Tiến Trung** — Tài khoản, phân quyền, cổng công khai, triển lãm (`E01`, `E03`, `E04`) & kiểm thử phân hệ

Giảng viên hướng dẫn: **TS. Đào Duy Tuấn**
