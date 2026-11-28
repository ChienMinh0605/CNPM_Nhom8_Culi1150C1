-- 4 triển lãm mẫu (FR25–FR27, FR33), đã xuất bản, do Biên tập viên thử tạo.
-- Ngày tính theo ngày tạo CSDL để luôn có triển lãm đang, sắp và đã diễn ra.
-- Chưa có ảnh bìa: giao diện dùng ảnh đại diện của hiện vật đầu tiên.

INSERT INTO exhibitions (title, summary, public_description, start_date, end_date, status,
  editor_id, submitted_at, published_at) VALUES
  ('Trống đồng – Tiếng vọng Đông Sơn',
   'Những chiếc trống, thạp và tượng đồng tiêu biểu của văn hóa Đông Sơn và tiếng trống đồng còn vang tới thời Tây Sơn.',
   E'## Về triển lãm\n\nTrống đồng là biểu tượng của văn hóa Đông Sơn và của người Việt cổ. Triển lãm đặt cạnh nhau những hiện vật đồng tiêu biểu nhất trong bộ sưu tập để khách so sánh hoa văn, kỹ thuật đúc và cách người xưa kể chuyện bằng hình khắc.\n\nCuối triển lãm là chiếc trống đồng thời Tây Sơn, cho thấy truyền thống đúc trống còn được tiếp nối gần hai nghìn năm sau.',
   CURRENT_DATE - 20, CURRENT_DATE + 70, 'PUBLISHED',
   (SELECT id FROM accounts WHERE email = 'bientap@gmail.com'), now() - interval '25 days', now() - interval '21 days'),
  ('Báu vật cung đình Nguyễn',
   'Cửu đỉnh, ấn vàng và ngai vua: dấu ấn quyền lực của triều đại phong kiến cuối cùng.',
   E'## Về triển lãm\n\nTriều Nguyễn (1802–1945) để lại nhiều cổ vật cung đình gắn với nghi lễ và quyền lực của nhà vua. Triển lãm giới thiệu những hiện vật đã được công nhận Bảo vật quốc gia trong bộ sưu tập của bảo tàng.',
   CURRENT_DATE - 5, CURRENT_DATE + 40, 'PUBLISHED',
   (SELECT id FROM accounts WHERE email = 'bientap@gmail.com'), now() - interval '9 days', now() - interval '6 days'),
  ('Ký ức trên đá – Văn bia qua các triều đại',
   'Từ bia thời thuộc Tùy tới bia Tiến sĩ Văn Miếu: lịch sử được khắc lên đá.',
   E'## Về triển lãm\n\nBia đá là nguồn tư liệu quý về lịch sử, tôn giáo và giáo dục. Triển lãm đi theo dòng thời gian, từ những tấm bia sớm nhất còn lại tới hệ thống bia Tiến sĩ ở Văn Miếu – Quốc Tử Giám.',
   CURRENT_DATE + 30, CURRENT_DATE + 120, 'PUBLISHED',
   (SELECT id FROM accounts WHERE email = 'bientap@gmail.com'), now() - interval '3 days', now() - interval '2 days'),
  ('Dấu ấn Phật giáo',
   'Tượng Phật và cột kinh qua nhiều thế kỷ, từ Óc Eo tới Lê trung hưng.',
   E'## Về triển lãm\n\nPhật giáo có mặt từ rất sớm trên đất Việt và để lại nhiều tác phẩm điêu khắc đặc sắc. Triển lãm giới thiệu các hiện vật từ thời Óc Eo, Chăm Pa tới thời Đinh, Lý và Lê trung hưng.',
   CURRENT_DATE - 150, CURRENT_DATE - 30, 'PUBLISHED',
   (SELECT id FROM accounts WHERE email = 'bientap@gmail.com'), now() - interval '155 days', now() - interval '152 days');

INSERT INTO exhibition_items (exhibition_id, artifact_id, sort_order, caption)
SELECT x.id, a.id, i.sort_order, i.caption
FROM (VALUES
  ('Trống đồng – Tiếng vọng Đông Sơn', 'DCSV-KN-0002', 1, 'Chiếc trống mở đầu triển lãm: hãy chú ý ngôi sao ở tâm mặt trống và các vành hoa văn bao quanh.'),
  ('Trống đồng – Tiếng vọng Đông Sơn', 'DCSV-KN-0003', 2, 'Cùng thời với trống Ngọc Lũ; so sánh hai mặt trống để thấy sự khác nhau trong cách bố cục hoa văn.'),
  ('Trống đồng – Tiếng vọng Đông Sơn', 'DCSV-KN-0004', 3, 'Không chỉ có trống: thạp đồng là đồ đựng, cũng được trang trí cầu kỳ không kém.'),
  ('Trống đồng – Tiếng vọng Đông Sơn', 'DCSV-KN-0005', 4, 'Tượng đồng nhỏ cho thấy người Đông Sơn đã biết tạc hình người sống động.'),
  ('Trống đồng – Tiếng vọng Đông Sơn', 'DCSV-KN-0007', 5, 'Khuôn đúc tìm thấy ở Cổ Loa: bằng chứng về kỹ thuật đúc đồng tại chỗ.'),
  ('Trống đồng – Tiếng vọng Đông Sơn', 'DCSV-VN-0007', 6, 'Khép lại triển lãm là trống đồng thời Tây Sơn, năm 1800.'),
  ('Báu vật cung đình Nguyễn', 'DCSV-HT-0001', 1, 'Chín chiếc đỉnh đồng đúc thời Minh Mạng, mỗi đỉnh có một tên riêng.'),
  ('Báu vật cung đình Nguyễn', 'DCSV-HT-0002', 2, 'Quốc ấn bằng vàng, được dùng qua nhiều đời vua.'),
  ('Báu vật cung đình Nguyễn', 'DCSV-HT-0003', 3, 'Ngai vàng đặt trong điện Thái Hòa, nơi diễn ra các đại lễ của triều đình.'),
  ('Báu vật cung đình Nguyễn', 'DCSV-HT-0004', 4, 'Ngai được làm cho lễ đăng quang của vua Duy Tân năm 1907.'),
  ('Báu vật cung đình Nguyễn', 'DCSV-HT-0005', 5, 'Chín khẩu súng đồng đúc thời Gia Long, được tôn là thần công giữ kinh thành.'),
  ('Ký ức trên đá – Văn bia qua các triều đại', 'DCSV-GT-0002', 1, 'Một trong những tấm bia có niên đại sớm nhất còn lại, năm 601.'),
  ('Ký ức trên đá – Văn bia qua các triều đại', 'DCSV-RB-0004', 2, 'Bia thời Lý, năm 1121.'),
  ('Ký ức trên đá – Văn bia qua các triều đại', 'DCSV-VN-0001', 3, 'Bia ở Lam Kinh, dựng sau khi vua Lê Thái Tổ mất.'),
  ('Ký ức trên đá – Văn bia qua các triều đại', 'DCSV-VN-0006', 4, 'Bia Thủy Môn Đình, năm 1670.'),
  ('Ký ức trên đá – Văn bia qua các triều đại', 'DCSV-VN-0003', 5, 'Hệ thống bia Tiến sĩ ghi danh người đỗ đạt qua hơn ba thế kỷ.'),
  ('Dấu ấn Phật giáo', 'DCSV-GT-0008', 1, 'Tượng Phật thời Óc Eo, thế kỷ 4–6.'),
  ('Dấu ấn Phật giáo', 'DCSV-GT-0006', 2, 'Tượng Phật Đồng Dương của văn hóa Chăm Pa.'),
  ('Dấu ấn Phật giáo', 'DCSV-RB-0001', 3, 'Cột kinh Phật dựng ở kinh đô Hoa Lư thời Đinh.'),
  ('Dấu ấn Phật giáo', 'DCSV-RB-0003', 4, 'Tượng Phật A Di Đà thời Lý, năm 1057.'),
  ('Dấu ấn Phật giáo', 'DCSV-VN-0005', 5, 'Tượng Phật nghìn mắt nghìn tay chùa Bút Tháp, năm 1656.')
) AS i (title, code, sort_order, caption)
JOIN exhibitions x ON x.title = i.title
JOIN artifacts a ON a.code = i.code;
