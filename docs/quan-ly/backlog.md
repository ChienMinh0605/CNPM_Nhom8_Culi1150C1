# Backlog và phân công

Nguồn: [Tài liệu đặc tả yêu cầu](../yeu-cau/DacTaYeuCau_DCSV_DigitalCMS.docx). Đánh dấu `[x]` khi hạng mục / User Story đã hoàn thiện và tích hợp đầy đủ Backend, Frontend, CSDL và kiểm thử.

## Phân công theo mảng

Mỗi người làm trọn mảng của mình: bảng dữ liệu, API C++, màn hình Flutter và kiểm thử (backend lẫn frontend). Chiến điều phối thêm phần tích hợp, triển khai và kiểm thử tích hợp.

| Người | Mảng | User Story | Số FR |
|---|---|---|---|
| **Trung** | Tài khoản, phân quyền và cổng công khai | US01–US04, US11–US16 | 17 |
| **Hải** | Hiện vật, biên tập và duyệt, báo cáo | US05–US10, US22 | 17 |
| **Chiến** | Bán vé và soát vé | US17–US21 | 12 |

## Thiết kế chi tiết (trước Sprint 1)

- [x] ERD: thiết kế 12 bảng hoàn chỉnh trong `database/init/02_schema.sql`, kèm sơ đồ và mô tả tại [thiet-ke/erd.md](../thiet-ke/erd.md) & [ERD_DCSV.png](../thiet-ke/ERD_DCSV.png)
- [x] Giao diện và định tuyến Flutter Web cho toàn bộ màn hình (`portal`, `auth`, `admin`, `checkin`)
- [x] Chốt đặc tả REST API đầy đủ cho E01–E06 tại [thiet-ke/api.md](../thiet-ke/api.md)
- [x] Khung dự án Flutter + Drogon C++20 + PostgreSQL 17 + Docker Compose (`docker-compose.yml`)

## Sprint 1

| Xong | US | Tên | Ưu tiên | FR | Phụ trách |
|---|---|---|---|---|---|
| [x] | US01 | Đăng nhập và đăng xuất | Must | FR01–FR03 | Trung |
| [x] | US03 | Quản lý tài khoản nhân viên và vai trò | Must | FR05–FR07 | Trung |
| [x] | US04 | Đăng ký tài khoản Thành viên | Must | FR08 | Trung |
| [x] | US05 | Quản lý hồ sơ hiện vật | Must | FR09–FR12 | Hải |
| [x] | US06 | Quản lý ảnh và tài nguyên số | Must | FR13–FR15 | Hải |
| [x] | US07 | Quản lý khu trưng bày | Should | FR16 | Hải |
| [x] | US17 | Thiết lập loại vé và giá vé | Must | FR34–FR35 | Chiến |
| [x] | US18 | Thiết lập khung giờ, sức chứa và ngày đóng cửa | Must | FR36–FR37 | Chiến |

Hoàn tất bộ lọc `AuthFilters` (9 filter tương ứng Ma trận phân quyền v1.0), sinh mã hiện vật an toàn đồng thời (`takeSequence`), kiểm tra magic bytes ảnh (`<= 10 MB`), `EXCLUDE USING gist` cho khung giờ (`409 TIME_SLOT_OVERLAP`) và xác thực chữ ký VNPay HMAC-SHA512 (`VnpaySignature`).

## Sprint 2

| Xong | US | Tên | Ưu tiên | FR | Phụ trách |
|---|---|---|---|---|---|
| [x] | US02 | Quên mật khẩu | Should | FR04 | Trung |
| [x] | US12 | Xem trang chủ và thông tin tham quan | Must | FR28–FR29 | Trung |
| [x] | US13 | Duyệt hiện vật theo khu trưng bày | Must | FR30 | Trung |
| [x] | US14 | Tìm kiếm hiện vật | Must | FR31 | Trung |
| [x] | US15 | Xem chi tiết hiện vật | Must | FR32 | Trung |
| [x] | US08 | Viết mô tả công chúng cho hiện vật | Must | FR17–FR18 | Hải |
| [x] | US09 | Gửi duyệt và chỉnh sửa nội dung | Must | FR19–FR21 | Hải |
| [x] | US10 | Duyệt, xuất bản và gỡ nội dung | Must | FR22–FR24 | Hải |
| [x] | US19 | Mua vé online | Must | FR38–FR41 | Chiến |
| [x] | US20 | Xem vé của tôi | Must | FR42 | Chiến |

Hoàn tất luồng duyệt (`DRAFT → PENDING → PUBLISHED → UNPUBLISHED`) dùng chung cho hiện vật và triển lãm (ràng buộc trạng thái nằm trong câu UPDATE có điều kiện; lớp `Content` là mô hình miền minh họa OOP), gửi email SMTP qua `Mailer`, tìm kiếm không dấu `unaccent` và khóa giữ chỗ 15 phút (`FOR UPDATE`, `ExpiredOrderJob`).

## Sprint 3

| Xong | US | Tên | Ưu tiên | FR | Phụ trách |
|---|---|---|---|---|---|
| [x] | US11 | Tạo trang triển lãm | Must | FR25–FR27 | Trung |
| [x] | US16 | Xem triển lãm trực tuyến | Must | FR33 | Trung |
| [x] | US22 | Xem báo cáo doanh thu và lượt khách | Should | FR46 | Hải |
| [x] | US21 | Soát vé bằng mã QR | Must | FR43–FR45 | Chiến |

Hoàn tất trang triển lãm tái sử dụng quy trình duyệt `ContentService`, báo cáo doanh thu/lượt khách giữ nguyên giá lúc mua (`order_items.unit_price`), và màn hình soát vé QR (`mobile_scanner` + nhập tay, `CheckInService::checkIn` nguyên tử 1 lần cho cả đoàn).

## Mở rộng sau bảo vệ (E07 – Trải nghiệm tại bảo tàng)

| Xong | US | Tên | Ưu tiên | FR | Phụ trách |
|---|---|---|---|---|---|
| [x] | US23 | Dòng thời gian hiện vật | Should | FR47–FR48 | Chưa phân |
| [ ] | US24 | Nhận diện hiện vật bằng ảnh (AI) | Should | – | Chưa phân |
| [x] | US25 | Thuyết minh bằng giọng nói (AI) | Should | FR49–FR50 | Chưa phân |
| [x] | US26 | Trợ lý hỏi đáp (AI) | Should | FR51–FR55 | Chưa phân |

## Kiểm thử và hoàn thiện

- [x] Bộ kiểm thử tự động 3 lớp: **13 file GoogleTest C++** (`backend/tests/`), **16 file Flutter test** (`frontend/test/`), cùng kế hoạch V-Model & RTM phủ 100% 22 US / 46 FR / 13 NFR ([ke-hoach-kiem-thu-v-model.md](../kiem-thu/ke-hoach-kiem-thu-v-model.md), [ma-tran-truy-vet-va-test-case.md](../kiem-thu/ma-tran-truy-vet-va-test-case.md))
- [x] Bộ dữ liệu lịch sử thực tế đã kiểm chứng nguồn & giấy phép ([nguon-hien-vat.md](../du-lieu/nguon-hien-vat.md)): **60 hiện vật** trên 5 khu (`04_seed_hien_vat.sql`, `06_seed_hien_vat_bo_sung.sql`), **93 ảnh** & **24 video YouTube** (`nap_anh_video.py`), **4 triển lãm** (`05_seed_trien_lam.sql`), **4 loại vé** & **5 tài khoản thử nội bộ** (`03_seed.sql`)
- [x] Kiểm chứng tự động 5 NFR (độ trễ `NFR01`, RBAC `NFR03`, cô lập dữ liệu nội bộ `NFR04`, chữ ký VNPay `NFR06`, stress test 20 luồng `NFR07`) qua [kiem-chung-he-thong-va-nfr.py](../kiem-thu/kiem-chung-he-thong-va-nfr.py); các NFR còn lại kiểm bằng unit/widget test, xem xét cấu hình hoặc UAT theo RTM
- [x] Đồng bộ hoàn chỉnh kiến trúc 4+1, ERD vật lý, đặc tả API và tài liệu nghiệm thu demo
- [x] Làm lại giao diện cổng công khai theo hướng sơn mài: hiện vật lớn trên nền tối, bài đọc và mua vé trên nền sáng, ô hỏi trợ lý ở trang chủ; quản trị giữ nguyên ([kien-truc.md](../thiet-ke/kien-truc.md#33-hai-bộ-giao-diện-cổng-công-khai-và-quản-trị))

## Quy ước phối hợp

- Mọi thay đổi gộp vào `main` qua Pull Request và được CI kiểm tra tự động.
- File dùng chung (`backend/src/main.cc`, `frontend/lib/core/router.dart`, file schema): sửa nhỏ, báo nhóm trước khi sửa.
- Mỗi nhánh kiểm tra xanh CI (`.github/workflows/ci.yml`: `backend-tests`, `backend-image`, `frontend`) trước khi gộp vào `main`.
