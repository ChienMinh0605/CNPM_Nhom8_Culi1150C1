-- Dòng thời gian (US23, FR47–FR48): mỗi hiện vật có khoảng năm để xếp thứ tự, số âm là trước Công nguyên.
-- Năm suy từ cột dating (niên đại ghi theo nguồn): "thế kỷ 15" là 1401–1500, "cách nay 3.000 năm" là -1000.
-- Niên đại ghi "khoảng" thì lấy tròn thế kỷ. DCSV-KN-0009 chỉ ghi "văn hóa Đông Sơn" nên lấy cả thời kỳ này.
-- CSDL đang có dữ liệu cũng chạy được, chạy lại không đè năm đã sửa:
--   docker compose exec -T db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < database/init/08_dong_thoi_gian.sql

BEGIN;

ALTER TABLE artifacts ADD COLUMN IF NOT EXISTS year_from INTEGER;
ALTER TABLE artifacts ADD COLUMN IF NOT EXISTS year_to INTEGER;

ALTER TABLE artifacts DROP CONSTRAINT IF EXISTS artifacts_years;
ALTER TABLE artifacts ADD CONSTRAINT artifacts_years CHECK (
  (year_from IS NULL AND year_to IS NULL) OR
  (year_from IS NOT NULL AND year_to IS NOT NULL AND year_from <= year_to
   AND year_from <> 0 AND year_to <> 0));

UPDATE artifacts a SET year_from = y.year_from, year_to = y.year_to
FROM (VALUES
  ('DCSV-KN-0001', -400000, -300000),
  ('DCSV-KN-0002', -300, -101),
  ('DCSV-KN-0003', -300, -101),
  ('DCSV-KN-0004', -300, -101),
  ('DCSV-KN-0005', -300, -101),
  ('DCSV-KN-0006', -300, 50),
  ('DCSV-KN-0007', -300, -101),
  ('DCSV-KN-0008', -600, -401),
  ('DCSV-KN-0009', -700, 100),
  ('DCSV-KN-0010', -2000, -1000),
  ('DCSV-KN-0011', -1400, -1000),
  ('DCSV-KN-0012', -100, 100),
  ('DCSV-GT-0001', 1, 300),
  ('DCSV-GT-0002', 601, 601),
  ('DCSV-GT-0003', 798, 798),
  ('DCSV-GT-0004', 101, 300),
  ('DCSV-GT-0005', 201, 500),
  ('DCSV-GT-0006', 701, 900),
  ('DCSV-GT-0007', 601, 800),
  ('DCSV-GT-0008', 301, 600),
  ('DCSV-GT-0009', 801, 1000),
  ('DCSV-GT-0010', 601, 800),
  ('DCSV-GT-0011', 601, 800),
  ('DCSV-GT-0012', 501, 700),
  ('DCSV-RB-0001', 973, 979),
  ('DCSV-RB-0002', 1001, 1100),
  ('DCSV-RB-0003', 1057, 1057),
  ('DCSV-RB-0004', 1121, 1121),
  ('DCSV-RB-0005', 1201, 1400),
  ('DCSV-RB-0006', 1201, 1400),
  ('DCSV-RB-0007', 1377, 1377),
  ('DCSV-RB-0008', 1001, 1100),
  ('DCSV-RB-0009', 1001, 1200),
  ('DCSV-RB-0010', 1201, 1400),
  ('DCSV-RB-0011', 1301, 1400),
  ('DCSV-RB-0012', 1288, 1288),
  ('DCSV-VN-0001', 1433, 1433),
  ('DCSV-VN-0002', 1401, 1500),
  ('DCSV-VN-0003', 1484, 1780),
  ('DCSV-VN-0004', 1582, 1582),
  ('DCSV-VN-0005', 1656, 1656),
  ('DCSV-VN-0006', 1670, 1670),
  ('DCSV-VN-0007', 1800, 1800),
  ('DCSV-VN-0008', 1467, 1467),
  ('DCSV-VN-0009', 1501, 1600),
  ('DCSV-VN-0010', 1677, 1677),
  ('DCSV-VN-0011', 1709, 1709),
  ('DCSV-VN-0012', 1710, 1710),
  ('DCSV-HT-0001', 1835, 1837),
  ('DCSV-HT-0002', 1823, 1823),
  ('DCSV-HT-0003', 1801, 1900),
  ('DCSV-HT-0004', 1907, 1907),
  ('DCSV-HT-0005', 1803, 1804),
  ('DCSV-HT-0006', 1802, 1945),
  ('DCSV-HT-0007', 1802, 1945),
  ('DCSV-HT-0008', 1827, 1827),
  ('DCSV-HT-0009', 1871, 1875),
  ('DCSV-HT-0010', 1916, 1925),
  ('DCSV-HT-0011', 1927, 1927),
  ('DCSV-HT-0012', 1942, 1943)
) AS y (code, year_from, year_to)
WHERE a.code = y.code AND a.year_from IS NULL;

COMMIT;
