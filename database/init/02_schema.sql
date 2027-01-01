-- Lược đồ bảng. Mỗi mảng thêm bảng của mình vào đúng phần bên dưới.

-- ===== E01 – Người dùng =====

-- Tài khoản nhân viên (5 vai trò, FR05) và Thành viên (FR08). Mỗi tài khoản
-- một vai trò; nhân viên không mua vé bằng tài khoản nhân viên.
CREATE TABLE accounts (
  id              BIGSERIAL PRIMARY KEY,
  full_name       TEXT    NOT NULL,
  email           TEXT    NOT NULL,                 -- lưu chữ thường
  phone           TEXT CHECK (phone ~ '^0[0-9]{9}$'),
  password_hash   TEXT    NOT NULL,                 -- bcrypt (NFR02)
  role            TEXT    NOT NULL CHECK (role IN
                    ('ADMIN', 'MANAGER', 'CURATOR', 'EDITOR', 'TICKET_STAFF', 'MEMBER')),
  locked          BOOLEAN NOT NULL DEFAULT FALSE,   -- FR02
  -- Tăng lên khi đăng xuất hoặc bị khóa: mọi token cũ hết hiệu lực (FR03).
  session_version INTEGER NOT NULL DEFAULT 0,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (role <> 'MEMBER' OR phone IS NOT NULL)     -- Thành viên phải có số điện thoại
);
CREATE UNIQUE INDEX accounts_email ON accounts (lower(email));

-- Liên kết đặt lại mật khẩu (FR04): chỉ lưu mã băm SHA-256 của token gửi qua
-- email, hết hạn sau 30 phút, dùng một lần.
CREATE TABLE password_resets (
  token_hash TEXT PRIMARY KEY,
  account_id BIGINT NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  expires_at TIMESTAMPTZ NOT NULL,
  used_at    TIMESTAMPTZ
);
CREATE INDEX password_resets_account ON password_resets (account_id);

-- ===== E02 – Hiện vật và tài nguyên số =====

-- Khu trưng bày theo dòng thời gian (FR16). code là phần giữa của mã hiện vật
-- nên không sửa được. next_seq: số thứ tự mã đã cấp, không dùng lại khi xóa
-- hồ sơ (FR10).
CREATE TABLE zones (
  id                 BIGSERIAL PRIMARY KEY,
  code               TEXT    NOT NULL UNIQUE,
  name               TEXT    NOT NULL CHECK (name <> ''),
  period_range       TEXT    NOT NULL CHECK (period_range <> ''),
  description        TEXT    NOT NULL DEFAULT '',
  sort_order         INTEGER NOT NULL,
  cover_file         TEXT,                         -- khóa file trong kho ảnh
  cover_content_type TEXT,
  next_seq           INTEGER NOT NULL DEFAULT 0
);

-- Hồ sơ hiện vật (FR09–FR12). Khu còn hiện vật thì CSDL chặn xóa khu.
CREATE TABLE artifacts (
  id                  BIGSERIAL PRIMARY KEY,
  code                TEXT   NOT NULL UNIQUE,      -- DCSV-KN-0001 (FR10)
  zone_id             BIGINT NOT NULL REFERENCES zones (id) ON DELETE RESTRICT,
  name                TEXT   NOT NULL CHECK (name <> ''),
  dating              TEXT   NOT NULL,             -- niên đại; 08 thêm year_from, year_to
  material            TEXT   NOT NULL CHECK (material <> ''),
  dimensions          TEXT   NOT NULL DEFAULT '',
  discovery_place     TEXT   NOT NULL DEFAULT '',
  conservation_status TEXT   NOT NULL DEFAULT '',  -- nội bộ
  storage_location    TEXT   NOT NULL DEFAULT '',  -- nội bộ
  expert_description  TEXT   NOT NULL DEFAULT '',
  -- Vòng đời nội dung (Hình 8); sửa hồ sơ Đã xuất bản hoặc Đã gỡ thì về Nháp (FR11).
  status              TEXT   NOT NULL DEFAULT 'DRAFT'
                      CHECK (status IN ('DRAFT', 'PENDING', 'PUBLISHED', 'UNPUBLISHED')),
  created_by          BIGINT NOT NULL REFERENCES accounts (id),
  created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
  -- E03: phần công chúng do Biên tập viên viết và quy trình duyệt (FR17–FR24).
  summary             TEXT   NOT NULL DEFAULT '',  -- tối đa 200 ký tự (FR17)
  public_description  TEXT   NOT NULL DEFAULT '',  -- Markdown, tối đa 20000 ký tự (FR17)
  editor_id           BIGINT REFERENCES accounts (id),  -- BTV đầu tiên lưu bài
  reject_reason       TEXT,                        -- NULL khi không bị từ chối (FR23)
  submitted_at        TIMESTAMPTZ,                 -- lần gửi duyệt gần nhất (FR19)
  published_at        TIMESTAMPTZ                  -- lần duyệt gần nhất (FR23)
);
CREATE INDEX artifacts_zone ON artifacts (zone_id);
CREATE INDEX artifacts_status ON artifacts (status);
CREATE INDEX artifacts_editor ON artifacts (editor_id);

-- Ảnh và video YouTube của hiện vật (FR13–FR15). Ảnh mới tải lên là Nội bộ.
CREATE TABLE media_assets (
  id           BIGSERIAL PRIMARY KEY,
  artifact_id  BIGINT  NOT NULL REFERENCES artifacts (id) ON DELETE CASCADE,
  type         TEXT    NOT NULL CHECK (type IN ('IMAGE', 'VIDEO')),  -- 07 thêm AUDIO
  file_key     TEXT,                               -- ảnh: khóa file trong kho ảnh
  content_type TEXT,                               -- ảnh
  youtube_id   TEXT,                               -- video
  title        TEXT    NOT NULL DEFAULT '',
  source       TEXT    NOT NULL DEFAULT '',
  license      TEXT    NOT NULL DEFAULT '',
  visibility   TEXT    NOT NULL DEFAULT 'INTERNAL' CHECK (visibility IN ('PUBLIC', 'INTERNAL')),
  sort_order   INTEGER NOT NULL DEFAULT 0,
  is_cover     BOOLEAN NOT NULL DEFAULT FALSE,
  CHECK (type <> 'IMAGE' OR (file_key IS NOT NULL AND content_type IS NOT NULL)),
  CHECK (type <> 'VIDEO' OR youtube_id IS NOT NULL),
  -- NFR13: ảnh công khai phải ghi nguồn và giấy phép.
  CHECK (visibility = 'INTERNAL' OR (source <> '' AND license <> '')),
  CHECK (NOT is_cover OR type = 'IMAGE')
);
CREATE INDEX media_assets_artifact ON media_assets (artifact_id, sort_order);
-- Mỗi hiện vật tối đa một ảnh đại diện.
CREATE UNIQUE INDEX media_assets_one_cover ON media_assets (artifact_id) WHERE is_cover;

-- ===== E03 – Triển lãm =====

-- Trang triển lãm (FR25–FR27) do Biên tập viên tạo, đi qua cùng quy trình
-- duyệt với bài hiện vật nên dùng cùng tên cột status, editor_id, summary,
-- public_description, reject_reason, submitted_at, published_at.
CREATE TABLE exhibitions (
  id                 BIGSERIAL PRIMARY KEY,
  title              TEXT   NOT NULL CHECK (title <> ''),
  summary            TEXT   NOT NULL DEFAULT '',  -- giới thiệu ngắn, tối đa 200 ký tự
  public_description TEXT   NOT NULL DEFAULT '',  -- bài giới thiệu, Markdown
  start_date         DATE   NOT NULL,
  end_date           DATE   NOT NULL,
  cover_file         TEXT,                        -- khóa file trong kho ảnh
  cover_content_type TEXT,
  status             TEXT   NOT NULL DEFAULT 'DRAFT'
                     CHECK (status IN ('DRAFT', 'PENDING', 'PUBLISHED', 'UNPUBLISHED')),
  editor_id          BIGINT NOT NULL REFERENCES accounts (id),  -- BTV tạo
  reject_reason      TEXT,
  submitted_at       TIMESTAMPTZ,
  published_at       TIMESTAMPTZ,
  created_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (end_date > start_date)                   -- FR25
);
CREATE INDEX exhibitions_status ON exhibitions (status, start_date);
CREATE INDEX exhibitions_editor ON exhibitions (editor_id);

-- Hiện vật trong triển lãm theo thứ tự, kèm lời dẫn (FR26). Chỉ chọn được
-- hiện vật Đã xuất bản (service kiểm); hiện vật bị gỡ sau đó thì cổng công
-- khai tự ẩn.
CREATE TABLE exhibition_items (
  exhibition_id BIGINT  NOT NULL REFERENCES exhibitions (id) ON DELETE CASCADE,
  artifact_id   BIGINT  NOT NULL REFERENCES artifacts (id) ON DELETE CASCADE,
  sort_order    INTEGER NOT NULL,
  caption       TEXT    NOT NULL DEFAULT '',
  PRIMARY KEY (exhibition_id, artifact_id)
);
CREATE INDEX exhibition_items_artifact ON exhibition_items (artifact_id);

-- ===== E05 – Bán vé và soát vé =====

-- Loại vé (FR34). Loại vé bị tắt không hiện ở trang mua vé (FR35).
CREATE TABLE ticket_types (
  id       BIGSERIAL PRIMARY KEY,
  name     TEXT    NOT NULL,
  audience TEXT    NOT NULL,                      -- đối tượng áp dụng
  price    INTEGER NOT NULL CHECK (price >= 0),   -- VNĐ
  active   BOOLEAN NOT NULL DEFAULT TRUE
);

-- Khung giờ tham quan, áp dụng cho mọi ngày mở cửa (FR36).
-- Ràng buộc EXCLUDE chặn hai khung giờ chồng nhau, kể cả khi tạo cùng lúc;
-- hai khung liền nhau (08:00–10:00 và 10:00–12:00) thì được.
CREATE TYPE timerange AS RANGE (subtype = time);
CREATE TABLE time_slots (
  id         BIGSERIAL PRIMARY KEY,
  start_time TIME    NOT NULL,
  end_time   TIME    NOT NULL,
  capacity   INTEGER NOT NULL CHECK (capacity > 0),
  CHECK (start_time < end_time),
  CONSTRAINT time_slots_no_overlap
    EXCLUDE USING gist (timerange(start_time, end_time) WITH &&)
);

-- Ngày đóng cửa: không bán vé cho những ngày này (FR37).
CREATE TABLE closed_days (
  day    DATE PRIMARY KEY,
  reason TEXT NOT NULL DEFAULT ''
);

-- Đơn vé (FR39–FR41). Chỗ được tính là đang giữ khi đơn đã thanh toán, đã sử
-- dụng, hoặc còn chờ thanh toán và chưa quá expires_at.
CREATE TABLE ticket_orders (
  id            BIGSERIAL PRIMARY KEY,
  -- Mã đơn ngẫu nhiên, khó đoán: dùng làm mã giao dịch VNPay và nội dung QR.
  code          TEXT NOT NULL UNIQUE
                DEFAULT upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 12)),
  member_id     BIGINT  NOT NULL REFERENCES accounts (id),  -- Thành viên đặt vé
  visit_date    DATE    NOT NULL,
  time_slot_id  BIGINT  NOT NULL REFERENCES time_slots (id),
  status        TEXT    NOT NULL DEFAULT 'PENDING'
                CHECK (status IN ('PENDING', 'PAID', 'USED', 'CANCELLED')),
  total_amount  INTEGER NOT NULL CHECK (total_amount >= 0),  -- VNĐ
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  expires_at    TIMESTAMPTZ NOT NULL,
  paid_at       TIMESTAMPTZ,
  checked_in_at TIMESTAMPTZ
);
CREATE INDEX ticket_orders_slot_day ON ticket_orders (time_slot_id, visit_date);
CREATE INDEX ticket_orders_member ON ticket_orders (member_id);  -- Vé của tôi (FR42)

-- Dòng vé của đơn. unit_price giữ giá lúc mua (NFR08).
CREATE TABLE order_items (
  order_id       BIGINT  NOT NULL REFERENCES ticket_orders (id) ON DELETE CASCADE,
  ticket_type_id BIGINT  NOT NULL REFERENCES ticket_types (id),
  quantity       INTEGER NOT NULL CHECK (quantity > 0),
  unit_price     INTEGER NOT NULL CHECK (unit_price >= 0),
  PRIMARY KEY (order_id, ticket_type_id)
);
