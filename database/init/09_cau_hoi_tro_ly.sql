-- Câu hỏi khách gửi trợ lý AI (US26, FR54), để nhân viên biết bài nào còn thiếu. Không lưu tài khoản hay
-- địa chỉ IP; câu cũ hơn 90 ngày tự xóa khi có câu mới.
-- CSDL đang có dữ liệu cũng chạy được, chạy lại nhiều lần vẫn an toàn:
--   docker compose exec -T db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < database/init/09_cau_hoi_tro_ly.sql

CREATE TABLE IF NOT EXISTS assistant_questions (
  -- UUID khó đoán vì khách không đăng nhập vẫn gửi đánh giá theo id này.
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  asked_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
  question   TEXT NOT NULL CHECK (question <> ''),
  answer     TEXT NOT NULL,
  unanswered BOOLEAN NOT NULL,  -- trợ lý nói bảo tàng chưa có thông tin
  helpful    BOOLEAN            -- NULL là khách chưa đánh giá
);
CREATE INDEX IF NOT EXISTS assistant_questions_asked_at ON assistant_questions (asked_at);
