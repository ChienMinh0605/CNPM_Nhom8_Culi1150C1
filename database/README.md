# database

- `init/`: các file `.sql` chạy **một lần** khi PostgreSQL tạo CSDL mới, theo thứ tự tên file.
  - `01_extensions.sql`: bật `unaccent`.
  - `02_schema.sql`: lược đồ bảng, mỗi mảng một phần. Hiện có phần E01: `accounts`, `password_resets`;
    phần E02: `zones`, `artifacts` (kèm các cột E03: tóm tắt, bài giới thiệu,
    người viết, lý do từ chối, thời điểm gửi duyệt và xuất bản), `media_assets`; phần E03: `exhibitions`, `exhibition_items`; phần E05: `ticket_types`, `time_slots`, `closed_days`, `ticket_orders`, `order_items`.
  - `03_seed.sql`: dữ liệu mẫu. Hiện có 5 khu trưng bày, 4 loại vé và 5 tài khoản thử (mỗi vai trò nội bộ
    một tài khoản), chỉ dùng khi phát triển.
  - `04_seed_hien_vat.sql`: 36 hiện vật có thật của 5 khu, đã xuất bản, kèm giới thiệu từng khu. File
    sinh tự động; nguồn, ảnh và giấy phép xem `docs/du-lieu/nguon-hien-vat.md`. Cần sẵn một tài khoản
    Chuyên viên sưu tập và một Biên tập viên.
  - `05_seed_trien_lam.sql`: 4 triển lãm mẫu đã xuất bản (2 đang diễn ra, 1 sắp diễn ra, 1 đã kết
    thúc, ngày tính theo ngày tạo CSDL), chưa có ảnh bìa.
  - `06_seed_hien_vat_bo_sung.sql`: 24 hiện vật bổ sung, đưa mỗi khu lên đủ 12 (tổng 60). Chạy được cả trên
    CSDL đang có dữ liệu (lệnh ghi ở đầu file), chạy lại không tạo trùng; sau đó chạy script nạp ảnh bên dưới.
  - `07_thuyet_minh.sql`: cho `media_assets` nhận loại `AUDIO` (thuyết minh giọng nói, mỗi hiện vật một bản).
    Chạy được cả trên CSDL đang có dữ liệu, chạy lại vẫn an toàn.
  - `08_dong_thoi_gian.sql`: thêm `year_from`, `year_to` cho `artifacts` và điền năm của 60 hiện vật (dòng thời gian).
    Chạy được cả trên CSDL đang có dữ liệu, chạy lại không đè năm đã sửa.
  - `09_cau_hoi_tro_ly.sql`: bảng `assistant_questions` lưu câu khách hỏi trợ lý AI (không kèm tài khoản hay IP, tự xóa
    sau 90 ngày). Chạy được cả trên CSDL đang có dữ liệu, chạy lại vẫn an toàn.
  - `thuyet-minh/`: 60 file MP3 `{mã hiện vật}.mp3`, tạo trên máy bằng `tao_thuyet_minh.py` (model mã nguồn mở
    VieNeu-TTS v3 Turbo, Apache 2.0, không cần khóa API), nạp bằng
    `python3 database/nap_thuyet_minh.py http://localhost:8080` sau khi nạp ảnh.
  - `anh-hien-vat/`: 84 ảnh và danh sách 24 video YouTube của 60 hiện vật trên. Ảnh không nằm trong
    file SQL: sau khi backend chạy, nạp bằng `python3 database/nap_anh_video.py http://localhost:8080`
    (cần mật khẩu tài khoản thử; chạy lại nhiều lần vẫn an toàn).
  - `anh-bia-khu/`: 5 ảnh bìa khu trưng bày kèm `nguon.json` (nguồn, giấy phép), cùng script trên nạp.

Các file trong `init/` chỉ chạy khi volume dữ liệu còn trống. Muốn chạy lại thì dừng các
container và xóa volume `db_data` (lệnh `docker compose down` kèm tùy chọn `-v`); thao tác này
xóa toàn bộ dữ liệu trong CSDL phát triển.

## Tài khoản thử (chỉ máy phát triển)

`quantri@gmail.com` (Quản trị viên), `quanli@gmail.com` (Quản lý bảo tàng), `chuyenvien@gmail.com` (Chuyên viên
sưu tập), `bientap@gmail.com` (Biên tập viên), `nhanvien@gmail.com` (Nhân viên quầy vé).
Cùng mật khẩu: `123456789` (cố ý đơn giản cho dễ thao tác, không đạt NFR02 nên chỉ tạo được bằng seed, không đặt được qua giao diện).

Không có sẵn Thành viên: đăng ký trên web bằng email của mình.

Phải xóa các tài khoản này trong `03_seed.sql` trước khi triển khai thật: địa chỉ `@gmail.com` có thể là
hộp thư thật của người khác, chỉ an toàn khi để trống `SMTP_URL` (không gửi thư); mật khẩu lại công khai ngay trong file này.
