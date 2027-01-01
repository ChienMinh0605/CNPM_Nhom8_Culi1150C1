-- Thuyết minh giọng nói (US25, FR49–FR50): media_assets nhận thêm loại AUDIO, lưu file như ảnh.
-- CSDL đang có dữ liệu cũng chạy được, chạy lại nhiều lần vẫn an toàn:
--   docker compose exec -T db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < database/init/07_thuyet_minh.sql

BEGIN;

ALTER TABLE media_assets DROP CONSTRAINT IF EXISTS media_assets_type_check;
ALTER TABLE media_assets ADD CONSTRAINT media_assets_type_check
  CHECK (type IN ('IMAGE', 'VIDEO', 'AUDIO'));

ALTER TABLE media_assets DROP CONSTRAINT IF EXISTS media_assets_audio_file;
ALTER TABLE media_assets ADD CONSTRAINT media_assets_audio_file
  CHECK (type <> 'AUDIO' OR (file_key IS NOT NULL AND content_type IS NOT NULL));

-- Mỗi hiện vật tối đa một bản thuyết minh.
CREATE UNIQUE INDEX IF NOT EXISTS media_assets_one_audio ON media_assets (artifact_id)
  WHERE type = 'AUDIO';

COMMIT;
