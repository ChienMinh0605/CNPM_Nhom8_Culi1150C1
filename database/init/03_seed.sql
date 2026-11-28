-- Dữ liệu mẫu. Giá vé là giá giả định, Quản lý bảo tàng sửa được ở trang quản trị.

-- 4 loại vé mẫu (FR34).
INSERT INTO ticket_types (name, audience, price) VALUES
  ('Người lớn',      'Khách từ 16 đến 59 tuổi',       40000),
  ('Sinh viên',      'Sinh viên có thẻ còn hạn',      20000),
  ('Trẻ em',         'Trẻ em từ 6 đến 15 tuổi',       10000),
  ('Người cao tuổi', 'Khách từ 60 tuổi',              20000);

-- Tài khoản thử, mỗi vai trò một tài khoản, cùng một mật khẩu (mật khẩu thử
-- ghi trong database/README.md). CHỈ dùng khi phát triển, xóa khi triển khai.
INSERT INTO accounts (full_name, email, phone, password_hash, role) VALUES
  ('Quản trị viên thử',   'qtv@dcsv.test',       NULL,         '$2b$12$5Nh8izaT3oNq5nZuij1hk.HER.kiBqUw7TZGoU0CEDHy/0Nr.sGUa', 'ADMIN'),
  ('Quản lý thử',         'ql@dcsv.test',        NULL,         '$2b$12$5Nh8izaT3oNq5nZuij1hk.HER.kiBqUw7TZGoU0CEDHy/0Nr.sGUa', 'MANAGER'),
  ('Chuyên viên thử',     'cv@dcsv.test',        NULL,         '$2b$12$5Nh8izaT3oNq5nZuij1hk.HER.kiBqUw7TZGoU0CEDHy/0Nr.sGUa', 'CURATOR'),
  ('Biên tập viên thử',   'btv@dcsv.test',       NULL,         '$2b$12$5Nh8izaT3oNq5nZuij1hk.HER.kiBqUw7TZGoU0CEDHy/0Nr.sGUa', 'EDITOR'),
  ('Nhân viên quầy thử',  'nv@dcsv.test',        NULL,         '$2b$12$5Nh8izaT3oNq5nZuij1hk.HER.kiBqUw7TZGoU0CEDHy/0Nr.sGUa', 'TICKET_STAFF'),
  ('Thành viên thử',      'thanhvien@dcsv.test', '0912345678', '$2b$12$5Nh8izaT3oNq5nZuij1hk.HER.kiBqUw7TZGoU0CEDHy/0Nr.sGUa', 'MEMBER');

-- 5 khu trưng bày theo dòng thời gian (FR16). Chưa có hiện vật mẫu.
INSERT INTO zones (code, name, period_range, description, sort_order) VALUES
  ('KN', 'Khởi nguồn',  'Tiền sử – Sơ sử (đến 179 TCN)',
   'Dấu tích người Việt cổ từ thời đồ đá tới văn hóa Đông Sơn, thời Văn Lang – Âu Lạc với trống đồng và những công cụ bằng đồng đầu tiên.', 1),
  ('GT', 'Giao thoa',   'Bắc thuộc (179 TCN – 938)',
   'Hơn một nghìn năm Bắc thuộc: văn hóa bản địa vẫn giữ được bản sắc khi tiếp thu kỹ thuật và tư tưởng mới, cùng các cuộc khởi nghĩa giành độc lập.', 2),
  ('RB', 'Rồng bay',    'Ngô – Đinh – Tiền Lê – Lý – Trần – Hồ (938 – 1407)',
   'Từ chiến thắng Bạch Đằng tới các triều đại độc lập đầu tiên, thời dời đô về Thăng Long và ba lần đánh thắng quân Nguyên Mông.', 3),
  ('VN', 'Vững nền',    'Thuộc Minh – Lê sơ – Mạc – Lê trung hưng – Tây Sơn (1407 – 1802)',
   'Nhà nước phong kiến hoàn thiện với luật Hồng Đức, gốm sứ và nghệ thuật phát triển, rồi phong trào Tây Sơn thống nhất đất nước.', 4),
  ('HT', 'Hoàng triều', 'Nhà Nguyễn (1802 – 1945)',
   'Triều đại phong kiến cuối cùng: kinh đô Huế, cổ vật cung đình và những đổi thay của đất nước trong thời cận đại.', 5);
