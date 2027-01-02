# DCSV Digital CMS

Phần mềm quản lý nội dung và tài nguyên số bảo tàng tích hợp, áp dụng cho **Bảo tàng Dòng chảy Sử Việt**, một bảo tàng lịch sử Việt Nam giả định.

Đồ án môn Công nghệ phần mềm, Nhóm 8 (`Culi1150C1`).

- Trang web đang chạy: <https://dongchaysuvietcms.id.vn>
- Kho mã nguồn: <https://github.com/ChienMinh0605/CNPM_Nhom8_Culi1150C1>

## Chức năng

| Epic | Nội dung | User Story | Yêu cầu chức năng |
|---|---|---|---|
| E01 | Tài khoản và phân quyền | US01–US04 | FR01–FR08 |
| E02 | Hiện vật, ảnh và khu trưng bày | US05–US07 | FR09–FR16 |
| E03 | Biên tập và duyệt nội dung | US08–US11 | FR17–FR27 |
| E04 | Cổng công khai | US12–US16 | FR28–FR33 |
| E05 | Bán vé qua VNPay Sandbox và soát vé QR | US17–US21 | FR34–FR45 |
| E06 | Báo cáo doanh thu và lượt khách | US22 | FR46 |
| E07 | Dòng thời gian, thuyết minh, trợ lý AI | US23, US25, US26 | FR47–FR55 |

Tổng cộng 7 Epic, 25 User Story, 55 yêu cầu chức năng và 13 yêu cầu phi chức năng. Dữ liệu mẫu gồm 5 khu trưng bày, 60 hiện vật, 93 ảnh, 24 video, 60 bản thuyết minh và 4 triển lãm.

## Công nghệ

| Phần | Công nghệ |
|---|---|
| Giao diện | Flutter Web (Flutter từ 3.47, Dart từ 3.13) |
| Máy chủ | C++20, Drogon, 76 REST API |
| Cơ sở dữ liệu | PostgreSQL 17, 13 bảng |
| Dịch vụ ngoài | VNPay Sandbox, Gmail SMTP, Gemini (trợ lý AI), VieNeu-TTS (tạo thuyết minh) |
| Triển khai | Docker Compose, Caddy, Cloudflare Tunnel |
| Kiểm thử | GoogleTest, flutter test, script Python, GitHub Actions |

## Cấu trúc thư mục

```text
backend/                Máy chủ C++20
  src/controllers       16 controller: nhận yêu cầu HTTP, gọi service
  src/services          15 service: quy tắc nghiệp vụ
  src/repositories      13 repository: truy vấn SQL
  src/models            15 tệp model: thực thể và dữ liệu vào ra của API
  src/filters           Kiểm tra đăng nhập và phân quyền
  src/integrations      Kết nối VNPay, email, kho ảnh, dịch vụ AI
  src/jobs              Tự hủy đơn vé quá 15 phút chưa thanh toán
  src/utils             Hàm dùng chung, không phụ thuộc Drogon
  tests                 13 tệp kiểm thử (97 ca)
frontend/               Giao diện Flutter Web
  lib/core              Gọi API, phiên đăng nhập, điều hướng, màu và chữ
  lib/features          portal (cổng công khai), auth, admin, checkin
  test                  16 tệp kiểm thử (90 ca)
database/               Tệp SQL tạo bảng và dữ liệu mẫu, ảnh, thuyết minh, script nạp
deploy/                 Cấu hình Caddy khi đưa lên Internet
docs/                   Tài liệu yêu cầu, thiết kế, kiểm thử, nguồn dữ liệu
docker-compose.yml      Cơ sở dữ liệu và máy chủ
docker-compose.cloudflare.yml  Thêm web (Caddy) và Cloudflare Tunnel
```

## Chạy dự án

### Cần cài trước

- Docker và Docker Compose (`docker compose`)
- Flutter SDK bản stable từ `3.47` trở lên (để chạy/build frontend)
- Python 3 *(tùy chọn, dùng cho script nạp ảnh/video và script kiểm chứng hệ thống/NFR)*

### 1. Tạo file cấu hình

Mở terminal tại thư mục này:

```bash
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

## Chạy kiểm thử

Backend (không cần cài Drogon; cần CMake và các gói `libjsoncpp-dev libqrencode-dev zlib1g-dev libssl-dev libcrypt-dev`):

```bash
cmake -S backend -B backend/build -DBUILD_SERVER=OFF -DBUILD_TESTS=ON
cmake --build backend/build -j"$(nproc)"
ctest --test-dir backend/build --output-on-failure
```

Frontend:

```bash
cd frontend
flutter analyze
flutter test
```

Kiểm tra cả hệ thống khi Docker đang chạy (thêm `--vnpay-secret` để kiểm tra trọn luồng thanh toán và soát vé):

```bash
python3 docs/kiem-thu/kiem-chung-he-thong-va-nfr.py --base-url http://localhost:8080 --threads 20
```

Tài liệu chi tiết: [docs/README.md](docs/README.md).

## Nhóm thực hiện

Nhóm 8 – `Culi1150C1`, môn Công nghệ phần mềm, Khoa Điện tử và Trí tuệ nhân tạo,
Trường Đại học Bách khoa – Đại học Đà Nẵng.

- **Lê Minh Chiến** — Bán vé, soát vé (`E05`) & kiểm thử phân hệ; tích hợp, triển khai, điều phối kiểm thử tích hợp; trợ lý hỏi đáp AI
- **Nguyễn Đức Hải** — Hiện vật, biên tập, duyệt nội dung, báo cáo (`E02`, `E03`, `E06`) & kiểm thử phân hệ; thuyết minh bằng giọng nói, mở rộng bộ sưu tập
- **Đinh Tiến Trung** — Tài khoản, phân quyền, cổng công khai, triển lãm (`E01`, `E03`, `E04`) & kiểm thử phân hệ; dòng thời gian, giao diện mới của cổng công khai

Giảng viên hướng dẫn: **TS. Đào Duy Tuấn**
