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
