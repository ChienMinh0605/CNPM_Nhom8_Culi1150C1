-- 24 hiện vật có thật bổ sung cho 5 khu, đã qua duyệt (Đã xuất bản): mỗi khu đủ 12 hiện vật.
-- Nguồn, ảnh và giấy phép từng hiện vật: docs/du-lieu/nguon-hien-vat.md.
-- Chạy sau 04_seed_hien_vat.sql. CSDL đang có dữ liệu cũng chạy được, chạy lại không tạo trùng:
--   docker compose exec -T db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < database/init/06_seed_hien_vat_bo_sung.sql

BEGIN;

-- ===== KN – Khởi nguồn =====
INSERT INTO artifacts (code, zone_id, name, dating, material, dimensions, discovery_place,
  conservation_status, storage_location, expert_description, status, created_by, summary,
  public_description, editor_id, submitted_at, published_at) VALUES
  ('DCSV-KN-0008',
   (SELECT id FROM zones WHERE code = 'KN'),
   'Mộ thuyền Việt Khê',
   'Văn hóa Đông Sơn, cách nay khoảng 2.500 năm',
   'Thân cây gỗ khoét rỗng; đồ tùy táng bằng đồng, gỗ và da sơn',
   'Dài 476 cm, rộng 77 cm, sâu 39 cm, cao cả nắp 60 cm',
   'Cánh đồng ven sông Hàn, thôn Ngọc Khê (Việt Khê), xã Phù Ninh, huyện Thủy Nguyên, Hải Phòng; phát hiện năm 1961 cùng 4 mộ thuyền khác',
   'Quan tài còn khá nguyên vẹn; một số đồ đan lát chôn theo đã mục',
   'Bản gốc: Bảo tàng Lịch sử Quốc gia, Hà Nội',
   'Mộ thuyền Việt Khê (ký hiệu M2) là quan tài hình thuyền làm từ một thân cây khoét rỗng, hai đầu bịt bằng ván hình bán nguyệt. Trong năm mộ tìm thấy năm 1961, đây là mộ lớn nhất và giàu đồ tùy táng nhất, với hơn 100 hiện vật gồm công cụ, vũ khí, đồ đựng và nhạc khí, phần lớn bằng đồng. Đáng chú ý có chiếc muôi đồng cán gắn tượng người thổi khèn và mảnh da có dấu vết sơn, có thể là tấm che ngực. Một số giáo, lao bị bẻ cong hoặc chặt mũi trước khi chôn, phản ánh tục chia của cho người chết. Bên cạnh đồ Đông Sơn còn có kiếm, chuông, dao gọt, khay cho thấy giao lưu với bên ngoài.

Bảo vật quốc gia: Quyết định số 2599/QĐ-TTg ngày 30/12/2013 (đợt 2).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Quan tài hình thuyền khoét từ một thân cây, chôn cùng hơn 100 món đồ của một người giàu có thời Đông Sơn cách nay khoảng 2.500 năm.',
   '## Mộ thuyền Việt Khê – chuyến đi cuối cùng của một người Đông Sơn

Năm 1961, ở một cánh đồng ven sông thuộc huyện Thủy Nguyên, Hải Phòng, người ta tìm thấy năm ngôi mộ cổ. Quan tài không đóng từ ván mà là **những thân cây khoét rỗng, giống chiếc thuyền độc mộc**. Lớn nhất trong số đó là mộ thuyền Việt Khê.

### Chiếc quan tài hình thuyền

Quan tài dài gần 5 mét. Hai đầu được bịt bằng hai tấm ván hình bán nguyệt, phía trên có nắp đậy. Sống giữa sông nước, cư dân Đông Sơn đi lại bằng thuyền, và khi mất cũng được đặt nằm trong một chiếc "thuyền".

### Hơn 100 món đồ mang theo

Bên trong là một kho đồ hiếm thấy:

- **công cụ và vũ khí**: rìu, đục, giáo, lao, dao găm, kiếm;
- **đồ dùng**: thố, thạp, bình, ấm, muôi;
- **nhạc khí**: trống đồng, chuông đồng.

Thú vị nhất là chiếc **muôi đồng** có cán gắn hình một người đang thổi khèn.

### Vì sao mũi giáo bị bẻ cong?

Một số ngọn giáo, ngọn lao trong mộ bị bẻ cong hoặc chặt mũi. Các nhà nghiên cứu xem đây là dấu vết của tục **"chia của" cho người đã khuất**: món đồ được làm hỏng để không còn thuộc về thế giới người sống.

Số đồ tùy táng lớn cho thấy người nằm trong mộ hẳn rất giàu có và có địa vị.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Bảo tàng Lịch sử Quốc gia, Hà Nội**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- Bảo tàng Lịch sử Quốc gia: *National Treasures: The Việt Khê boat-shaped coffin*
- Báo Đại Đoàn Kết: *Bảo vật quốc gia về hình thức táng cổ*
- Kiến Thức: *Tận mục ngôi mộ cổ xưa nhất Việt Nam*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-KN-0009',
   (SELECT id FROM zones WHERE code = 'KN'),
   'Trống đồng Cổ Loa',
   'Văn hóa Đông Sơn',
   'Đồng',
   '',
   'Khu Mả Tre, xã Cổ Loa, huyện Đông Anh, Hà Nội; phát hiện ngày 21/6/1982 khi hạ thấp ruộng lúa',
   'Trống còn nguyên vẹn',
   'Bản gốc: Bảo tàng Hà Nội',
   'Trống tìm thấy ở khu Mả Tre, trong lòng chứa hơn 200 đồ đồng. Thống kê của khu di tích ghi 247 hiện vật thu được, trong đó riêng lưỡi cày có 143 chiếc, ngoài ra có rìu, cuốc, xẻng, đục, giáo, dao găm, mũi tên, thạp vỡ, chậu, khay, một trống vỡ và 19,5 kg đồng vụn. Bộ sưu tập vừa có đồ Đông Sơn điển hình vừa có đồ do trao đổi mà có, như xẻng và giáo đuôi cá. Trống cùng bộ sưu tập lưỡi cày được công nhận Bảo vật quốc gia.

Bảo vật quốc gia: Quyết định số 2382/QĐ-TTg ngày 25/12/2015 (đợt 4).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Trống đồng tìm thấy ở Cổ Loa năm 1982, trong lòng chứa hơn 200 đồ đồng, nhiều nhất là lưỡi cày.',
   '## Trống đồng Cổ Loa – chiếc trống giấu cả một kho báu

Ngày 21 tháng 6 năm 1982, trong lúc hạ thấp một thửa ruộng ở khu **Mả Tre, xã Cổ Loa**, mấy thanh niên trong làng chạm phải một chiếc trống đồng. Khi nhấc lên, họ thấy bên trong **chứa đầy đồ đồng**.

### Trong lòng trống có gì?

Người ta đếm được **247 hiện vật**, gồm:

- 143 lưỡi cày, cùng cuốc, xẻng, rìu, đục;
- giáo, dao găm, mũi tên;
- thạp, chậu, khay và một chiếc trống khác đã vỡ;
- gần 20 kg đồng vụn.

### Vì sao nhiều lưỡi cày đến thế?

Lưỡi cày là công cụ của người trồng lúa nước. Con số 143 chiếc cho thấy nghề nông dùng cày ở vùng Cổ Loa đã rất phát triển. Còn việc tất cả được cất gọn trong trống vẫn là một câu hỏi thú vị: đây là kho cất giấu, hay nguyên liệu dành để đúc lại?

### Gắn với kinh đô Âu Lạc

Cổ Loa là nơi An Dương Vương đóng đô. Cùng với kho mũi tên đồng Cầu Vực và những khuôn đúc ở đền Thượng, chiếc trống Mả Tre cho thấy nơi đây từng là một trung tâm lớn về sản xuất và sử dụng đồ đồng.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Bảo tàng Hà Nội**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- Trung tâm Bảo tồn Di sản Thăng Long – Hà Nội: *Ma Tre relic (Co Loa commune)*
- Báo Văn hóa: *Chiêm ngưỡng Bảo vật quốc gia Trống đồng Cổ Loa tại Bảo tàng Hà Nội*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-KN-0010',
   (SELECT id FROM zones WHERE code = 'KN'),
   'Sưu tập đàn đá Bình Đa',
   'Thời tiền sử, cách nay khoảng 3.000 năm (có nguồn ghi 3.500–4.000 năm)',
   'Đá',
   '51 thanh, đoạn',
   'Di chỉ Bình Đa, phường An Bình, thành phố Biên Hòa, Đồng Nai; khai quật năm 1979 và 1983',
   'Phần lớn là mảnh, đoạn gãy',
   'Bản gốc: Bảo tàng Đồng Nai',
   'Sưu tập gồm 51 thanh, đoạn đàn đá nằm thành cụm ở độ sâu 55–90 cm, lẫn với gốm vỡ và công cụ đá, trong di chỉ rộng khoảng 7 ha. Các thanh dài, dẹt, thẳng, tiết diện hình thoi hoặc tam giác, hai rìa song song, có thanh thắt eo ở giữa. Vết ghè chạy đều từ rìa vào giữa thân. Vì được khai quật trong tầng văn hóa, sưu tập cung cấp cơ sở khoa học để xác định niên đại của đàn đá, điều mà những bộ tìm thấy ngẫu nhiên trước đó không có.

Bảo vật quốc gia: Quyết định số 41/QĐ-TTg ngày 30/01/2023 (đợt 11).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   '51 thanh, đoạn đàn đá khai quật ở Biên Hòa, một trong những nhạc cụ cổ nhất của cư dân tiền sử Đồng Nai.',
   '## Đàn đá Bình Đa – âm nhạc từ ba nghìn năm trước

Rất lâu trước khi có đàn dây hay sáo trúc còn lại đến nay, người xưa ở vùng Đồng Nai đã biết làm nhạc cụ từ **đá**.

### Tìm thấy ở đâu?

Tại di chỉ **Bình Đa** (Biên Hòa), các nhà khảo cổ khai quật vào năm 1979 và 1983. Dưới lớp đất sâu 55–90 cm, họ gặp những thanh đá nằm thành từng cụm, lẫn với gốm vỡ và công cụ đá. Tổng cộng có **51 thanh và đoạn**.

### Vì sao biết đó là đàn?

Các thanh đá dài, dẹt, được ghè đẽo rất đều từ rìa vào giữa, có thanh thắt eo ở giữa thân. Người thợ phải chọn đúng loại đá và ghè đến độ dày thích hợp thì khi gõ mới phát ra âm thanh mong muốn.

### Điều làm bộ đàn này quý

Nhiều bộ đàn đá khác được tìm thấy tình cờ, nên khó biết chính xác chúng bao nhiêu tuổi. Đàn đá Bình Đa thì nằm **ngay trong tầng đất có người xưa sinh sống**. Nhờ vậy, các nhà nghiên cứu có cơ sở để xác định niên đại.

### Bao nhiêu tuổi?

Hồ sơ Bảo vật quốc gia ghi khoảng **3.000 năm**, trong khi thông tin tại lễ công bố năm 2023 nêu 3.500–4.000 năm. Dù theo con số nào, đây vẫn là một trong những nhạc cụ cổ nhất trên đất Việt Nam.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Bảo tàng Đồng Nai**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- Báo Nhân Dân: *Đồng Nai: Công bố Bảo vật quốc gia Sưu tập đàn đá Bình Đa*
- Tuổi Trẻ: *Công bố bảo vật quốc gia Sưu tập đàn đá Bình Đa*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-KN-0011',
   (SELECT id FROM zones WHERE code = 'KN'),
   'Bình gốm Đầu Rằm',
   'Văn hóa Phùng Nguyên muộn, cách nay khoảng 3.400–3.000 năm',
   'Đất sét pha vụn vỏ nhuyễn thể, áo gốm màu đỏ sẫm',
   'Cao 25,3 cm; đường kính miệng 6,5 cm; đế vuông cạnh 6,8 cm; nặng khoảng 1 kg',
   'Hốc đá núi Đầu Rằm, xã Hoàng Tân, huyện Yên Hưng (nay là Quảng Yên), Quảng Ninh; tháng 1/1998',
   'Còn tương đối nguyên vẹn, sứt một phần miệng và chân đế; vòi đã mất',
   'Bản gốc: Bảo tàng tỉnh Quảng Ninh',
   'Bình do một thợ khai thác đá tìm thấy trong hốc núi Đầu Rằm lớn, được cán bộ Bảo tàng Quảng Ninh sưu tầm ngày 6/3/1998. Xương gốm xám đen làm từ đất sét mịn trộn vụn vỏ nhuyễn thể; áo gốm mỏng màu đỏ sẫm pha bột thổ hoàng, phủ bằng cách nhúng. Bình được tạo dáng bằng kỹ thuật dải cuộn, mặt trong còn rõ dấu vết, và nung ngoài trời ở khoảng 700–800 độ C nên màu gốm loang không đều. Gần miệng có một lỗ tròn khoảng 3 cm, là vị trí của chiếc vòi đã mất.

Bảo vật quốc gia: Quyết định số 1821/QĐ-TTg ngày 25/12/2018 (đợt 7).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Chiếc bình gốm hơn 3.000 tuổi, do một người thợ đập đá ở Quảng Ninh tình cờ tìm thấy trong hốc núi năm 1998.',
   '## Bình gốm Đầu Rằm – báu vật trong hốc đá

Tháng 1 năm 1998, ông Trần Quang Thủy, một thợ đập đá ở xã Hoàng Tân (Quảng Ninh), nhìn thấy một chiếc bình gốm nằm trong **hốc đá của núi Đầu Rằm**. Ông mang về nhà cất giữ. Hai tháng sau, cán bộ bảo tàng đến khảo sát khu vực này và nhận ra giá trị của nó.

### Được làm như thế nào?

Người thợ gốm thời đó chưa dùng bàn xoay cho chiếc bình này. Họ nặn đất thành **những dải tròn dài, cuộn chồng lên nhau**, rồi vuốt cho liền. Nhìn vào mặt trong bình vẫn thấy dấu các dải cuộn.

Đất sét được trộn với **vụn vỏ sò, ốc** để gốm không bị nứt khi nung. Sau đó bình được nhúng một lớp đất mịn màu đỏ sẫm.

### Nung không cần lò

Bình được nung ngoài trời, xếp lẫn với củi, ở khoảng 700–800 độ C. Vì lửa không đều, trên thân bình có những mảng màu đậm nhạt khác nhau.

### Chiếc vòi bí ẩn

Gần miệng bình có một lỗ tròn khoảng 3 cm: đó là chỗ của một **chiếc vòi đã mất**. Rất có thể bình từng được dùng để đựng và rót chất lỏng.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Bảo tàng tỉnh Quảng Ninh**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- VnExpress: *Bảo vật hơn 3.000 tuổi*
- VietnamPlus (TTXVN): *Bình gốm và hộp vàng ở Quảng Ninh được công nhận là bảo vật quốc gia*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-KN-0012',
   (SELECT id FROM zones WHERE code = 'KN'),
   'Kiếm ngắn Núi Nưa',
   'Văn hóa Đông Sơn, cách nay khoảng 2.000 năm (có nguồn ghi đầu thế kỷ 3)',
   'Đồng',
   'Dài 46,5 cm, rộng 5 cm; cán dài 18 cm; nặng 620 g',
   'Chân núi Nưa, xã Tân Ninh, huyện Triệu Sơn, Thanh Hóa; sưu tầm năm 1961',
   '',
   'Bản gốc: Bảo tàng tỉnh Thanh Hóa',
   'Kiếm đúc liền khối gồm lưỡi hình lá tre mỏng, hai rìa sắc, chắn tay hình sừng trâu và cán là tượng tròn một người phụ nữ đứng nhìn thẳng, hai tay chống nạnh. Người phụ nữ đội khăn chóp như búp sen, mặt trái xoan, mắt là hai vòng tròn đồng tâm, tai đeo khuyên lớn chấm vai, mặc áo và váy kín phủ hoa văn vạch ngắn và vòng tròn đồng tâm đặc trưng Đông Sơn. Kiếm được đánh giá là đẹp nhất trong các kiếm ngắn có cán hình người của văn hóa Đông Sơn.

Bảo vật quốc gia: Quyết định số 2599/QĐ-TTg ngày 30/12/2013 (đợt 2).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Thanh kiếm đồng Đông Sơn có cán là tượng một người phụ nữ chống nạnh, tìm thấy dưới chân núi Nưa, Thanh Hóa.',
   '## Kiếm ngắn Núi Nưa – người phụ nữ trên cán kiếm

Nhiều thanh kiếm, dao găm Đông Sơn có cán đúc hình người, nhưng ít cái nào sắc nét như thanh kiếm tìm thấy dưới chân **núi Nưa** (Thanh Hóa) năm 1961.

### Nhìn kỹ cán kiếm

Cán kiếm là tượng tròn một **người phụ nữ đứng, hai tay chống nạnh**:

- đầu vấn khăn nhọn như búp sen;
- mắt là hai vòng tròn đồng tâm;
- tai đeo đôi khuyên to chấm vai;
- áo dài tay, váy kín, phủ đầy hoa văn.

Nhờ pho tượng nhỏ này, ta biết phụ nữ quyền quý thời Đông Sơn ăn mặc và trang sức ra sao.

### Có phải Bà Triệu không?

Núi Nưa là nơi Bà Triệu dựng cờ khởi nghĩa năm 248, nên nhiều người tin bức tượng chính là bà. Tuy nhiên, kiếm mang phong cách Đông Sơn, và **các nhà nghiên cứu cho biết chưa có căn cứ khoa học** cho cách gắn kết này. Đó là một truyền thuyết đẹp hơn là một kết luận lịch sử.

### Vũ khí hay biểu tượng?

Lưỡi kiếm mỏng, hình lá tre, hai rìa sắc. Phần cán được làm công phu đến vậy gợi ý rằng đây không chỉ là vũ khí mà còn thể hiện **quyền uy** của người mang nó.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Bảo tàng tỉnh Thanh Hóa**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- Báo Đại Đoàn Kết: *Cận cảnh 3 bảo vật quốc gia gắn liền với mảnh đất xứ Thanh*
- Báo Thanh tra: *Thanh kiếm tượng người đẹp nhất Việt Nam*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now())
ON CONFLICT (code) DO NOTHING;
UPDATE zones SET next_seq = GREATEST(next_seq, 12) WHERE code = 'KN';

-- ===== GT – Giao thoa =====
INSERT INTO artifacts (code, zone_id, name, dating, material, dimensions, discovery_place,
  conservation_status, storage_location, expert_description, status, created_by, summary,
  public_description, editor_id, submitted_at, published_at) VALUES
  ('DCSV-GT-0009',
   (SELECT id FROM zones WHERE code = 'GT'),
   'Tượng Bồ tát Tara (Đồng Dương)',
   'Thế kỷ 9 – đầu thế kỷ 10, văn hóa Chăm Pa',
   'Đồng',
   'Cao gần 1,15 m',
   'Gần Phật viện Đồng Dương, xã Bình Định, huyện Thăng Bình, Quảng Nam; người dân phát hiện năm 1978',
   'Hai vật cầm tay (hoa sen, vỏ ốc) bị gãy rời từ khi phát hiện, được bàn giao về bảo tàng cuối năm 2023',
   'Bản gốc: Bảo tàng Điêu khắc Chăm Đà Nẵng',
   'Tượng nữ thần đứng thẳng, hai tay đưa cân xứng về phía trước, tay phải cầm hoa sen, tay trái cầm vỏ ốc. Phần thân trên để trần, cổ cao ba ngấn, váy quấn có nếp dọc bó sát. Khuôn mặt vuông, lông mày to giao nhau, mũi to, môi dày, gần với tượng đá phong cách Đồng Dương. Búi tóc cao mang hình Phật A Di Đà. Nhiều nhà nghiên cứu liên hệ tượng với vị thần chủ Laskmindra Lokeshvara được nhắc trong bia Đồng Dương; tên gọi Tara do Jean Boisselier đề xuất và vẫn còn được trao đổi.

Bảo vật quốc gia: Quyết định số 1426/QĐ-TTg ngày 01/10/2012 (đợt 1).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Pho tượng Bồ tát bằng đồng cao gần 1,15 m của vương quốc Chăm Pa, tìm thấy gần Phật viện Đồng Dương năm 1978.',
   '## Bồ tát Tara – báu vật suýt bị coi là đồng nát

Năm 1978, người dân ở **Đồng Dương** (Quảng Nam) đang đào đất thì gặp một pho tượng lớn phủ rêu xanh. Tưởng là vàng, họ bẻ thử vài chi tiết mang đi kiểm tra. Kết quả: không phải vàng, chỉ là **đồng**. Nhờ "kém giá trị" như vậy mà pho tượng thoát khỏi lò nung.

### Vị nữ thần nghiêm nghị

Tượng cao gần 1,15 mét, đứng thẳng, hai tay đưa về phía trước. Khuôn mặt vuông, lông mày rậm giao nhau, môi dày, đúng nét đặc trưng của nghệ thuật Đồng Dương. Trên búi tóc cao có hình **Phật A Di Đà** nhỏ.

### Tara hay Lokeshvara?

Tên "Tara" do nhà nghiên cứu Pháp Jean Boisselier đề xuất. Nhiều người khác cho rằng đây là **Laskmindra Lokeshvara**, vị thần chủ được khắc tên trong bia Đồng Dương. Đến nay cuộc trao đổi vẫn chưa kết thúc.

### Đóa sen trở về

Hai vật tượng cầm trên tay, **đóa sen và con ốc**, bị gãy rời ngay từ ngày phát hiện và được giữ ở nơi khác suốt hơn 40 năm. Tháng 12 năm 2023, chúng được bàn giao về Bảo tàng Điêu khắc Chăm, nơi đang giữ pho tượng.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Bảo tàng Điêu khắc Chăm Đà Nẵng**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- Cổng thông tin du lịch Đà Nẵng (Bảo tàng Điêu khắc Chăm): *Tượng Laskmindra Lokeshvara / Tara*
- Tuổi Trẻ: *Đưa đóa sen và con ốc về hiện vật gốc Bồ tát Tara*
- VnExpress: *Sen về trên tay Bồ tát*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-GT-0010',
   (SELECT id FROM zones WHERE code = 'GT'),
   'Đài thờ Trà Kiệu',
   'Thế kỷ 7–8, văn hóa Chăm Pa (có ý kiến xếp muộn hơn)',
   'Sa thạch',
   'Cao 128 cm, dài 190 cm, rộng 190 cm',
   'Kinh đô cổ Trà Kiệu, Quảng Nam',
   '',
   'Bản gốc: Bảo tàng Điêu khắc Chăm Đà Nẵng',
   'Đài thờ gồm ba phần: Linga ở trên, bệ Yoni gồm hai thớt tròn trang trí cánh sen đối xứng ở giữa, và bệ vuông ở dưới. Bốn mặt bệ vuông chạm 61 nhân vật với tư thế, trang phục đa dạng; các góc có sư tử đứng giơ chân đỡ bệ. Nội dung phù điêu được giải thích theo nhiều hướng: truyền thuyết lập nước Phù Nam (Jean Przyluski), chuyện thần Krisna (George Cœdès), trích đoạn sử thi Ramayana (Trần Kỳ Phương), và gần đây là cuộc đời Đức Phật.

Bảo vật quốc gia: Quyết định số 1426/QĐ-TTg ngày 01/10/2012 (đợt 1).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Đài thờ đá Chăm Pa chạm 61 nhân vật quanh bệ, câu chuyện họ kể vẫn khiến giới nghiên cứu tranh luận hơn một thế kỷ.',
   '## Đài thờ Trà Kiệu – câu chuyện đá chưa có lời giải

Với người Chăm xưa, **đài thờ** là nơi nối trời và đất, được đặt ở trung tâm ngôi tháp chính. Đài thờ tìm thấy ở kinh đô cổ Trà Kiệu là một trong những tác phẩm đẹp nhất còn lại.

### Ba tầng của đài thờ

- **Trên cùng** là Linga, biểu tượng của thần Shiva.
- **Ở giữa** là bệ Yoni gồm hai thớt tròn chạm cánh sen úp ngửa.
- **Dưới cùng** là bệ vuông, bốn góc có sư tử giơ chân nâng đỡ.

### 61 nhân vật đang làm gì?

Quanh bệ vuông là **61 nhân vật**: người kéo cung, người dâng lễ, các vũ nữ đang múa. Rõ ràng đây là một câu chuyện, nhưng chuyện gì thì mỗi người đọc một cách:

- đám cưới của **Rama và Sita** trong sử thi Ramayana;
- chuyện thần **Krisna**;
- truyền thuyết lập nước Phù Nam;
- hay cuộc đời **Đức Phật**, theo một nghiên cứu gần đây.

### Thử tự giải mã

Đứng trước đài thờ, bạn hãy tìm cảnh **kéo cung**. Đó là chi tiết mà hầu hết các cách giải thích đều phải dựa vào, vì cả Rama, Krisna và Thái tử Tất Đạt Đa đều có câu chuyện liên quan đến một cây cung.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Bảo tàng Điêu khắc Chăm Đà Nẵng**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- Cổng thông tin du lịch Đà Nẵng (Bảo tàng Điêu khắc Chăm): *Đài thờ Trà Kiệu*
- Báo Văn hóa: *Đài thờ Trà Kiệu, bản trường ca cuộc đời Đức Phật*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-GT-0011',
   (SELECT id FROM zones WHERE code = 'GT'),
   'Tượng Ganesha Mỹ Sơn E5',
   'Thế kỷ 7–8, văn hóa Chăm Pa',
   'Sa thạch',
   'Cao 95 cm, dài 48 cm, rộng 34 cm',
   'Tháp E5, khu di tích Mỹ Sơn, Quảng Nam; Viện Viễn Đông Bác Cổ phát hiện năm 1903',
   'Hai cánh tay (trái trên, phải dưới) đã mất',
   'Bản gốc: Bảo tàng Điêu khắc Chăm Đà Nẵng (từ năm 1918)',
   'Tượng thể hiện thần Ganesha đầu voi ở tư thế đứng với bốn tay. Theo ghi chép khi phát hiện, tay trái phía trên cầm rìu, tay phải phía dưới cầm vật giống gậy hoặc củ cải; hai tay này nay đã mất. Hai tay còn lại cầm bát đồ ngọt và chuỗi tràng hạt. Thần có con mắt thứ ba phía trên vòi, quấn da hổ quanh hông, đeo vòng tay, vòng bụng và sợi dây Bà La Môn hình rắn. Kiểu trang phục gần với các nhân vật trên đài thờ Mỹ Sơn E1.

Bảo vật quốc gia: Quyết định số 2283/QĐ-TTg ngày 31/12/2020 (đợt 9).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Tượng thần đầu voi Ganesha đứng, bốn tay, bằng sa thạch, tìm thấy ở thánh địa Mỹ Sơn năm 1903.',
   '## Ganesha Mỹ Sơn – vị thần đầu voi thích đồ ngọt

**Ganesha** là con trai của thần Shiva và nữ thần Parvati, vị thần của may mắn và trí tuệ. Người theo Hindu giáo cầu thần để vượt qua trở ngại. Pho tượng này được các nhà khảo cổ Pháp tìm thấy năm 1903 ở **tháp E5, thánh địa Mỹ Sơn**.

### Bốn cánh tay cầm gì?

Khi mới tìm thấy, tượng còn đủ bốn tay. Nay hai tay đã mất, nhưng nhờ ghi chép cũ ta vẫn biết:

- một tay cầm **chiếc rìu**;
- một tay cầm **chuỗi tràng hạt**;
- một tay cầm vật giống **cây gậy hoặc củ cải**;
- một tay bưng **bát đồ ngọt**, vòi đang vươn tới bát. Thần nổi tiếng là háu ăn!

### Những chi tiết dễ bỏ qua

- **Con mắt thứ ba** nằm ngay phía trên vòi.
- **Tấm da hổ** quấn quanh hông, gợi nhớ đến thần Shiva, cha của Ganesha.
- **Sợi dây đeo chéo người** là một con rắn.

### Vì sao pho tượng đặc biệt?

Nhiều tượng Ganesha được tạc ở thế ngồi. Ở đây thần **đứng**, thân hình khối khỏe, trang phục được chạm tỉ mỉ đến từng nếp vải.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Bảo tàng Điêu khắc Chăm Đà Nẵng (từ năm 1918)**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- Cổng thông tin du lịch Đà Nẵng (Bảo tàng Điêu khắc Chăm): *Thần Ganesha*
- VietTimes: *Ngắm 2 bảo vật Quốc gia ở Đà Nẵng vừa được công nhận*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-GT-0012',
   (SELECT id FROM zones WHERE code = 'GT'),
   'Tượng thần Surya (Ba Thê)',
   'Khoảng thế kỷ 6–7, văn hóa Óc Eo',
   'Sa thạch',
   '',
   'Ba Thê, An Giang',
   'Không còn nguyên vẹn',
   'Bản gốc: Bảo tàng Lịch sử Thành phố Hồ Chí Minh',
   'Tượng thần Mặt Trời Surya ở tư thế đứng, mặt tròn, đội mũ hình bát giác, tai đeo hoa tai, sau đầu có vòng tròn tượng trưng cho mặt trời. Áo dài phủ thân, cổ tay đeo trang sức, hai tay nâng ngang ngực cầm hoa sen. Bảo tàng nhận xét bố cục tượng cân đối, mang đặc điểm nghệ thuật sớm ở Đông Nam Á và tiêu biểu cho văn hóa Óc Eo.

Bảo vật quốc gia: Quyết định số 1426/QĐ-TTg ngày 01/10/2012 (đợt 1).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Tượng thần Mặt Trời của văn hóa Óc Eo, đội mũ tám cạnh, hai tay nâng hoa sen, tìm thấy ở Ba Thê, An Giang.',
   '## Thần Surya – vị thần Mặt Trời của Óc Eo

Trong các kinh Veda cổ của Ấn Độ, **Surya** là thần Mặt Trời, nguồn năng lượng của muôn loài. Pho tượng tìm thấy ở **Ba Thê** (An Giang) cho thấy vị thần này từng được thờ ở đồng bằng sông Cửu Long cách nay khoảng 14 thế kỷ.

### Nhận ra thần bằng cách nào?

- **Vòng tròn sau đầu** tượng trưng cho mặt trời.
- **Chiếc mũ tám cạnh** cao, khác hẳn mũ của các thần khác.
- **Hai tay nâng hoa sen** ngang ngực.
- **Áo dài phủ thân**, trong khi nhiều tượng thần cùng vùng để trần phần trên.

### Óc Eo – cửa ngõ giao thương

Ba Thê nằm cạnh khu di chỉ **Óc Eo**, nơi được xem là một trung tâm buôn bán của vương quốc Phù Nam. Tàu thuyền và thương nhân mang theo hàng hóa, và cả tín ngưỡng từ Ấn Độ. Những pho tượng như Surya, Vishnu hay tượng Phật gỗ cho thấy Hindu giáo và Phật giáo cùng tồn tại ở đây.

### Dấu vết thời gian

Tượng không còn nguyên vẹn, nhưng khuôn mặt tròn, dáng đứng cân đối và các chi tiết chính vẫn đủ để nhận ra vị thần.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Bảo tàng Lịch sử Thành phố Hồ Chí Minh**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- Bảo tàng Lịch sử Thành phố Hồ Chí Minh: *Surya God*
- Kiến Thức: *Khám phá nơi lưu giữ cả chục Bảo vật quốc gia ở Sài Gòn*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now())
ON CONFLICT (code) DO NOTHING;
UPDATE zones SET next_seq = GREATEST(next_seq, 12) WHERE code = 'GT';

-- ===== RB – Rồng bay =====
INSERT INTO artifacts (code, zone_id, name, dating, material, dimensions, discovery_place,
  conservation_status, storage_location, expert_description, status, created_by, summary,
  public_description, editor_id, submitted_at, published_at) VALUES
  ('DCSV-RB-0008',
   (SELECT id FROM zones WHERE code = 'RB'),
   'Cột đá chạm rồng chùa Dạm',
   'Thời Lý, thế kỷ 11',
   'Đá',
   'Khối dưới tiết diện 1,4 × 1,6 m; phần trụ tròn đường kính gần 1,3 m; ước nặng trên 50 tấn',
   'Chùa Dạm, núi Dạm, Nam Sơn, Bắc Ninh',
   'Vẫn đứng tại chỗ; mái che cũ bị phá thời chiến tranh',
   'Bản gốc: Chùa Dạm, Bắc Ninh',
   'Cột gồm khối hộp vuông ở dưới và trụ tròn thu nhỏ ở trên. Quanh trụ tròn chạm nổi đôi rồng phong cách thời Lý: thân như rắn quấn quanh cột, vuốt năm móng, bờm thành búi, đuôi ngoắc vào nhau, miệng ngậm ngọc. Trên cột có các lỗ vuông. Chức năng còn nhiều giả thuyết: trụ đỡ một kiến trúc kiểu chùa Một Cột (TS Lê Đình Phụng), Linga theo văn hóa Chăm Pa, hoặc vật trấn yểm theo truyền thuyết dân gian; phần đông nhà khoa học bác bỏ giả thuyết trấn yểm.

Bảo vật quốc gia: Quyết định số 2089/QĐ-TTg ngày 25/12/2017 (đợt 6).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Cột đá thời Lý ước nặng trên 50 tấn, chạm đôi rồng quấn quanh, công dụng ban đầu đến nay vẫn là câu đố.',
   '## Cột đá chùa Dạm – câu đố trên đỉnh núi

Trên núi Dạm (Bắc Ninh), giữa nền một ngôi chùa thời Lý, sừng sững một cột đá khổng lồ ước nặng **trên 50 tấn**. Người xưa đưa nó lên núi bằng cách nào, và để làm gì?

### Đôi rồng thời Lý

Quanh thân cột là **hai con rồng** quấn chặt lấy đá, đuôi ngoắc vào nhau, miệng ngậm ngọc. Rồng thời Lý rất dễ nhận ra: thân tròn, uốn mềm như rắn, bờm cuộn thành búi, chạm khắc tỉ mỉ.

### Ba cách giải thích

1. **Trụ đỡ một tòa kiến trúc.** Trên cột có những lỗ vuông như chỗ lắp xà gỗ. Có nhà nghiên cứu cho rằng đây là phần còn lại của một công trình giống **chùa Một Cột**.
2. **Biểu tượng Linga** của văn hóa Chăm Pa, vì hình dáng cột khá giống. Ý kiến phản đối cho rằng rồng và các lỗ vuông không phù hợp với một Linga.
3. **Vật trấn yểm của Cao Biền.** Đây là truyền thuyết dân gian, phần đông các nhà khoa học không đồng tình.

### Ngôi chùa đã mất

Chùa Dạm xưa có tới hàng trăm gian, nhưng đã bị đốt trong chiến tranh. Từ năm 2012, các nhà khảo cổ khai quật nền chùa. Câu trả lời cho chiếc cột có thể vẫn nằm dưới lớp đất ấy.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Chùa Dạm, Bắc Ninh**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- Giáo dục Việt Nam: *Kỳ quan cột đá chùa Dạm, Bắc Ninh*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-RB-0009',
   (SELECT id FROM zones WHERE code = 'RB'),
   'Rồng đá đền thờ Lê Văn Thịnh (Xà thần)',
   'Thời Lý, cuối thế kỷ 11 – đầu thế kỷ 12',
   'Đá',
   'Rộng 1,37 m, cao 0,72 m',
   'Khu đền thờ Lê Văn Thịnh, xã Đông Cứu, huyện Gia Bình, Bắc Ninh; phát hiện năm 1991',
   'Còn khá nguyên vẹn',
   'Bản gốc: Đền thờ Lê Văn Thịnh, Bắc Ninh',
   'Tượng con vật đầu rồng, thân rắn phủ vảy, cuộn tròn, miệng cắn vào thân mình, chân xé thân, không có bờm râu. Dáng này chưa gặp ở tác phẩm điêu khắc nào khác của Việt Nam. Tượng tìm thấy tại quê của Lê Văn Thịnh, người đỗ đầu khoa thi năm 1075, từng là thầy dạy vua Lý Nhân Tông, sau bị kết tội mưu hại vua và đi đày. Nhiều nhà nghiên cứu liên hệ hình tượng tự cắn thân mình với nỗi oan của ông, song đây là cách diễn giải.

Bảo vật quốc gia: Quyết định số 2599/QĐ-TTg ngày 30/12/2013 (đợt 2).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Pho tượng đá độc nhất: con rồng thân rắn tự cắn vào mình, gắn với nỗi oan của Thái sư Lê Văn Thịnh thời Lý.',
   '## Con rồng tự cắn mình

Rồng trong nghệ thuật Việt Nam thường bay lên, uốn lượn hay ngậm ngọc. Pho tượng ở **đền thờ Lê Văn Thịnh** (Bắc Ninh) thì khác hẳn: rồng cuộn tròn, **miệng cắn vào thân, chân tự xé mình**.

### Lê Văn Thịnh là ai?

Ông là người đỗ đầu khoa thi đầu tiên của nước ta (1075), con một nhà nho, rồi trở thành **thầy dạy của vua Lý Nhân Tông** và làm quan đầu triều.

Theo sử cũ, một hôm vua đi thuyền trên hồ, sương mù dày đặc. Khi sương tan, người ta thấy thuyền của Lê Văn Thịnh gần đó. Ông bị kết tội mưu hại vua và bị đày đi xa. Nhiều người đời sau tin rằng ông bị oan.

### Pho tượng muốn nói gì?

Năm 1991, người dân tìm thấy pho tượng ngay trên đất quê ông. Có nhà sử học cho rằng con rồng **tượng trưng cho nhà vua**, đau đớn vì đã kết tội thầy mình. Cũng có người thấy ở đó nỗi oan của chính Lê Văn Thịnh.

Chưa có văn bản nào xác nhận các cách hiểu này. Nhưng hiếm có tác phẩm nào diễn tả **nỗi đau** bằng đá mạnh mẽ đến vậy.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Đền thờ Lê Văn Thịnh, Bắc Ninh**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- VietnamPlus (TTXVN): *Đền thờ Thái sư Lê Văn Thịnh – Nơi lưu dấu vị Trạng nguyên khai khoa đất Bắc Ninh*
- Viet Nam News: *Divine sculpture reveals tales from history*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-RB-0010',
   (SELECT id FROM zones WHERE code = 'RB'),
   'Thống gốm hoa nâu thời Trần',
   'Thời Trần, thế kỷ 13–14',
   'Gốm men trắng ngà, hoa văn tô nâu',
   'Cao 57 cm, đường kính miệng 35 cm, đường kính đáy 34 cm',
   'Khu đền Trần, Nam Định; tìm thấy khi đào giếng năm 1972',
   '',
   'Bản gốc: Bảo tàng Lịch sử Quốc gia, Hà Nội',
   'Thống có miệng rộng, vai ngang đắp nổi băng cánh sen hai lớp, thân thuôn dần xuống đáy và chia thành tám múi nổi. Mỗi múi khắc và tô nâu hình bình hoa sen cách điệu trên nền men trắng ngà. Kỹ thuật khắc chìm rồi tô men nâu trên nền sáng là đặc trưng riêng của gốm Việt Nam thời Lý – Trần. Nơi tìm thấy thuộc vùng Thiên Trường, quê hương của nhà Trần.

Bảo vật quốc gia: Quyết định số 2496/QĐ-TTg ngày 22/12/2016 (đợt 5).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Chiếc thống lớn thời Trần dáng mập khỏe, chia tám múi vẽ hoa sen nâu, tìm thấy khi đào giếng ở đền Trần, Nam Định.',
   '## Thống gốm hoa nâu – vẻ đẹp khỏe khoắn thời Trần

Năm 1972, trong lúc **đào giếng ở khu đền Trần** (Nam Định), người ta gặp một chiếc thống gốm lớn. Đây là vùng quê hương của các vua Trần.

### Thống là gì?

Thống là loại chậu, vại lớn miệng rộng. Chiếc thống này cao 57 cm, dáng tròn mập, thành dày, trông rất chắc chắn.

### Tám múi hoa sen

Thân thống chia thành **tám múi** như một trái cây. Trong mỗi múi là một **bình cắm hoa sen**, cánh đối xứng hai bên. Quanh vai còn có hai lớp cánh sen đắp nổi. Hoa sen gắn với Phật giáo, tôn giáo rất thịnh dưới thời Lý và Trần.

### "Hoa nâu" được làm thế nào?

1. Người thợ phủ men trắng ngà lên thân gốm.
2. Dùng dao khắc đường viền hoa văn.
3. Cạo bớt men trong hình rồi **tô màu nâu** vào.

Cách làm này là nét riêng của gốm Việt thời Lý – Trần, không lẫn với gốm nước khác.

### Khác gì gốm thời sau?

Hãy so sánh với **bình gốm hoa lam vẽ thiên nga** ở khu Vững nền: gốm thời Lê vẽ bằng bút lông, nét mảnh và bay bổng, còn gốm hoa nâu thời Trần có nét khắc to, dứt khoát.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Bảo tàng Lịch sử Quốc gia, Hà Nội**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- Kiến Thức: *Cận cảnh các món đồ gốm sứ bảo vật hàng đầu Việt Nam*
- Bảo tàng Lịch sử Quốc gia: *Brown pattern and brown ceramics of Ly-Tran dynasties, 11th-14th century*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-RB-0011',
   (SELECT id FROM zones WHERE code = 'RB'),
   'Hộp vàng Ngọa Vân – Yên Tử',
   'Thời Trần, thế kỷ 14',
   'Vàng',
   'Cao 4,2 cm; nặng 56,44 g',
   'Thôn Trại Lốc, xã An Sinh, huyện Đông Triều, Quảng Ninh; phát hiện ngày 21/6/2012',
   '',
   'Bản gốc: Bảo tàng tỉnh Quảng Ninh',
   'Hộp vàng hình đóa sen, thân nổi 11 cánh sen gợi hình núi. Hộp lộ ra khi máy xúc mở rộng đường hành hương từ Trại Lốc lên chùa Ngọa Vân, nơi vua Trần Nhân Tông viên tịch. Đại đức Thích Quảng Hiển nhặt được và giao cho huyện Đông Triều; ngày 20/3/2015 hộp được chuyển cho Bảo tàng Quảng Ninh. Về công dụng, có ý kiến cho là đồ quý trong hoàng cung, có ý kiến cho là bát Át già, một vật khí dùng trong nghi lễ Phật giáo Mật tông.

Bảo vật quốc gia: Quyết định số 1821/QĐ-TTg ngày 25/12/2018 (đợt 7).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Hộp vàng hình đóa sen thời Trần, chỉ cao 4,2 cm, lộ ra khi mở đường lên chùa Ngọa Vân, Yên Tử năm 2012.',
   '## Hộp vàng Ngọa Vân – đóa sen dưới gầu máy xúc

Chiều 21 tháng 6 năm 2012, người ta đang mở rộng con đường hành hương lên **chùa Ngọa Vân** (Quảng Ninh). Đại đức Thích Quảng Hiển đi ngang qua và thấy một vật nhỏ màu vàng lộ ra từ sườn đồi vừa bị máy xúc đào. Đó là một chiếc **hộp vàng hình đóa sen**.

### Nhỏ mà tinh xảo

Hộp chỉ cao **4,2 cm**, nặng hơn 56 gram, tức khoảng 15 chỉ vàng. Quanh thân nổi 11 cánh sen, trông như những ngọn núi xếp vòng tròn.

### Vì sao lại ở Ngọa Vân?

Ngọa Vân là nơi **vua Trần Nhân Tông** viên tịch năm 1308. Sau khi hai lần lãnh đạo đánh thắng quân Nguyên, ông nhường ngôi, lên núi tu hành và sáng lập **thiền phái Trúc Lâm Yên Tử**. Chiếc hộp vàng thời Trần xuất hiện trên con đường này khó có thể là ngẫu nhiên.

### Hộp dùng để làm gì?

Hiện có hai cách hiểu:

- đồ dùng quý trong **hoàng cung**;
- **bát Át già**, một trong sáu vật khí của nghi lễ Phật giáo Mật tông.

Người tìm thấy đã giao hộp cho địa phương, nhờ đó hôm nay ai cũng có thể chiêm ngưỡng.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Bảo tàng tỉnh Quảng Ninh**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- Báo Đại Đoàn Kết: *Ngắm bảo vật quốc gia – Hộp vàng Ngọa Vân – Yên Tử tại Bảo tàng Quảng Ninh*
- VietNamNet: *Hộp vàng tìm thấy ở Ngọa Vân được công nhận là Bảo vật Quốc gia*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-RB-0012',
   (SELECT id FROM zones WHERE code = 'RB'),
   'Cọc gỗ trận Bạch Đằng',
   'Thời Trần, thế kỷ 13 (trận Bạch Đằng năm 1288)',
   'Gỗ, chủ yếu là lim',
   'Cọc ở bãi Yên Giang: đường kính 20–30 cm, dài 2,6–2,8 m, phần vạt nhọn dài 0,5–1 m',
   'Các bãi cọc Yên Giang, Đồng Vạn Muối, Đồng Má Ngựa ở Quảng Yên, Quảng Ninh; phát hiện lần đầu năm 1953',
   'Phần giác gỗ đã mục, lõi còn rất chắc',
   'Bản gốc: Khu di tích Chiến thắng Bạch Đằng, Quảng Ninh; một số cọc trưng bày ở các bảo tàng',
   'Cọc được người dân phát hiện năm 1953 khi đào đất đắp đê. Bãi cọc Yên Giang được khai quật lần đầu năm 1958 và nhiều lần sau đó. Cọc chủ yếu bằng gỗ lim, cắm thẳng, cách nhau trung bình 0,9–1,5 m, gốc vạt nhọn. Kết quả đo C14 tập trung vào thế kỷ 13, phù hợp với trận Bạch Đằng năm 1288. Gỗ còn tới nay nhờ nằm trong bùn cửa biển thiếu oxy; khi đưa lên phải ngâm tẩy muối và xử lý bằng PEG. Khu di tích được xếp hạng Di tích quốc gia đặc biệt năm 2012.',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Cọc gỗ lim hơn 700 năm tuổi của trận địa Bạch Đằng năm 1288, nơi quân Trần đánh tan thủy quân Nguyên.',
   '## Cọc gỗ Bạch Đằng – cái bẫy dưới lòng sông

Năm 1953, người dân Quảng Yên (Quảng Ninh) đào đất đắp đê thì gặp những cây gỗ lớn cắm sâu dưới bùn. Có người nhổ về làm xà nhà. Sau này mọi người mới biết đó là **cọc của trận Bạch Đằng**.

### Trận đánh năm 1288

Quân Nguyên rút lui bằng đường thủy qua sông Bạch Đằng. **Trần Hưng Đạo** đã cho cắm cọc nhọn dưới lòng sông từ trước.

1. Khi **nước lên**, cọc bị che khuất, thuyền ta nhử thuyền giặc đi qua.
2. Khi **nước rút**, bãi cọc nhô lên.
3. Thuyền giặc to và nặng vướng vào cọc, bị quân ta đánh tan.

### Cây cọc trông thế nào?

Cọc phần lớn bằng **gỗ lim**, to 20–30 cm, dài hơn 2,5 mét, gốc vạt nhọn. Các cọc cắm cách nhau khoảng một mét.

### Vì sao gỗ còn sau hơn 700 năm?

Cọc nằm sâu trong lớp bùn cửa biển **gần như không có oxy**, nên vi khuẩn làm mục gỗ khó sống. Khi lấy lên khỏi bùn, gỗ rất dễ nứt, vì vậy phải ngâm xử lý nhiều công đoạn. Đó cũng là lý do nhiều bãi cọc được **lấp lại để bảo vệ**.

### Hai trận Bạch Đằng

Trước đó, năm 938, **Ngô Quyền** cũng dùng cọc gỗ đánh thắng quân Nam Hán trên con sông này. Những cây cọc tìm thấy ở Quảng Yên được đo tuổi vào thế kỷ 13, nên thuộc về trận đánh thời Trần.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Khu di tích Chiến thắng Bạch Đằng, Quảng Ninh; một số cọc trưng bày ở các bảo tàng**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- Báo Nhân Dân: *Phát huy giá trị bãi cọc Bạch Đằng – Di sản lịch sử quan trọng*
- Tiền Phong: *Bãi cọc Bạch Đằng trở thành Di tích quốc gia đặc biệt*
- Báo Đại Đoàn Kết: *Trận chiến trên nửa sông Bạch Đằng?*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now())
ON CONFLICT (code) DO NOTHING;
UPDATE zones SET next_seq = GREATEST(next_seq, 12) WHERE code = 'RB';

-- ===== VN – Vững nền =====
INSERT INTO artifacts (code, zone_id, name, dating, material, dimensions, discovery_place,
  conservation_status, storage_location, expert_description, status, created_by, summary,
  public_description, editor_id, submitted_at, published_at) VALUES
  ('DCSV-VN-0008',
   (SELECT id FROM zones WHERE code = 'VN'),
   'Thành bậc đá chạm rồng điện Kính Thiên',
   'Thời Lê sơ, năm 1467 (đời vua Lê Thánh Tông)',
   'Đá',
   'Đôi rồng giữa dài 5,3 m; thềm bậc ngang khoảng 13,7 m, cao 2,1 m',
   'Nền điện Kính Thiên, Hoàng thành Thăng Long, Hà Nội (tại chỗ)',
   'Còn tương đối nguyên vẹn; tòa điện đã bị phá năm 1886',
   'Bản gốc: Khu trung tâm Hoàng thành Thăng Long, Hà Nội',
   'Thềm phía nam nền điện Kính Thiên có bốn thành bậc chia thành ba lối lên: lối giữa dành cho vua, hai lối bên dành cho quan. Đôi rồng ở giữa chạm từ đá nguyên khối, thân uốn bảy khúc, chân năm móng, theo lối tả thực; hai thành bên là rồng hóa mây. Điện Kính Thiên xây năm 1428 trên nền cung điện thời Lý – Trần, hoàn thiện thời Lê Thánh Tông. Đây là phần kiến trúc còn lại quan trọng nhất của tòa chính điện.

Bảo vật quốc gia: Quyết định số 2283/QĐ-TTg ngày 31/12/2020 (đợt 9).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Đôi rồng đá dài 5,3 m chạm năm 1467, canh giữ lối đi của nhà vua lên điện Kính Thiên trong Hoàng thành Thăng Long.',
   '## Đôi rồng đá giữ lối vua đi

**Điện Kính Thiên** từng là nơi vua Lê thiết triều, trung tâm của kinh thành Thăng Long. Tòa điện không còn nữa, nhưng những con rồng đá trên thềm vẫn nằm đúng chỗ cũ suốt hơn 550 năm.

### Ba lối lên

Bốn thành bậc đá chia thềm điện thành **ba lối**:

- lối giữa, có đôi rồng lớn, **chỉ dành cho nhà vua**;
- hai lối bên dành cho các quan.

### Ngắm đôi rồng

Mỗi con rồng dài **5,3 mét**, chạm từ một khối đá. Thân uốn **bảy khúc** như đang từ trên điện trườn xuống, chân có **năm móng**, dấu hiệu của quyền lực nhà vua. Đầu rồng to, bờm chải ra sau, trông mạnh mẽ hơn rồng mảnh mai thời Lý.

Hai thành bậc ngoài cùng cũng là rồng, nhưng thân đã biến thành **những cụm mây**.

### Số phận tòa điện

Điện được xây năm 1428, ngay sau khi Lê Lợi đánh thắng quân Minh. Thời Nguyễn, nơi đây thành hành cung. Năm 1886, người Pháp phá điện để xây nhà chỉ huy pháo binh. Chỉ nền điện và hai bộ thềm rồng còn lại.

Bộ thềm ở phía trước và bộ thời Lê Trung hưng đều đã được công nhận Bảo vật quốc gia.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Khu trung tâm Hoàng thành Thăng Long, Hà Nội**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- Báo Nhân Dân (special.nhandan.vn): *Di tích nền điện Kính Thiên*
- Báo Nhân Dân: *Rồng trên bảo vật quốc gia*
- Kiến Thức: *Hình tượng rồng trên 6 Bảo vật quốc gia của Hoàng thành Thăng Long*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-VN-0009',
   (SELECT id FROM zones WHERE code = 'VN'),
   'Tượng Quan Âm nghìn mắt nghìn tay chùa Hội Hạ',
   'Thế kỷ 16 (danh sách bảo vật ghi thời Lê Trung hưng)',
   'Gỗ phủ sơn',
   'Cao hơn 3 m; nặng khoảng 3 tấn',
   'Chùa Hội Hạ (Động Lâm tự), xã Hợp Thịnh, huyện Tam Dương, Vĩnh Phúc',
   'Một số tay và tượng Ngọc Nữ từng rơi rời khi tìm thấy, sau được lắp lại',
   'Bản gốc: Bảo tàng Mỹ thuật Việt Nam, Hà Nội',
   'Tượng gồm ba phần: tượng, đài sen và bệ lục giác. Quan Âm ngồi thiền với 42 đôi tay, một đôi chắp trước ngực, một đôi đặt trong lòng kết ấn thiền định, các tay còn lại tỏa sang hai bên cầm pháp khí. Đài sen được đội lên bởi hình quỷ biển, diễn tả Phật bà vượt lên biển khổ. Tượng được cán bộ sưu tầm mỹ thuật phát hiện trong ngôi chùa dột nát sắp bị dỡ làm sân kho; họa sĩ Nguyễn Đỗ Cung đã đến xin tượng về bảo tàng.

Bảo vật quốc gia: Quyết định số 2599/QĐ-TTg ngày 30/12/2013 (đợt 2).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Pho tượng gỗ sơn cao hơn 3 m với 42 đôi tay, được cứu khỏi ngôi chùa dột nát sắp bị dỡ làm sân kho.',
   '## Quan Âm chùa Hội Hạ – pho tượng suýt biến mất

Một nhóm cán bộ đi tìm cổ vật ghé xin nước ở một làng quê Vĩnh Phúc. Người nông dân chỉ sang ngôi chùa bên cạnh: *chùa dột lâu rồi, hợp tác xã sắp dỡ để làm sân kho, trong đó có bức tượng to lắm, ai lấy thì biếu*.

Trong gian thờ đầy mạng nhện là pho tượng Quan Âm cao hơn **3 mét**, vài cánh tay đã rơi ra, được dân làng xếp tạm quanh tòa sen.

### Được cứu như thế nào?

Họa sĩ **Nguyễn Đỗ Cung** trực tiếp về làm việc với xã để xin tượng. Sau này, Bảo tàng Mỹ thuật Việt Nam hỗ trợ kinh phí xây chùa mới và làm tặng địa phương một phiên bản của pho tượng.

### Bốn mươi hai đôi tay

- Một đôi **chắp trước ngực**.
- Một đôi **đặt trong lòng**, thế ngồi thiền.
- Những đôi còn lại tỏa sang hai bên, mỗi bàn tay một dáng, cầm các vật báu nhà Phật.

"Nghìn mắt nghìn tay" nghĩa là Phật bà **thấy hết và cứu giúp hết** mọi người đau khổ.

### Ai đang đỡ tòa sen?

Hãy nhìn phía dưới: một hình **quỷ** nhô lên từ mặt nước đang đội tòa sen. Chi tiết này nói rằng cái thiện vượt lên trên biển khổ.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Bảo tàng Mỹ thuật Việt Nam, Hà Nội**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- VietTimes: *Bảo vật quốc gia từng suýt biến mất*
- Kiến Thức: *Loạt tượng Phật nghìn mắt nghìn tay trăm tuổi, đặc biệt nhất Việt Nam*
- Báo Pháp luật Việt Nam: *9 bảo vật quốc gia ở Bảo tàng Mỹ thuật Việt Nam*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-VN-0010',
   (SELECT id FROM zones WHERE code = 'VN'),
   'Tượng Trấn Vũ đền Quán Thánh',
   'Năm 1677, đời vua Lê Hy Tông',
   'Đồng hun đen',
   'Cao gần 4 m, nặng khoảng 4 tấn',
   'Đền Quán Thánh (quán Trấn Vũ), Ba Đình, Hà Nội (tại chỗ)',
   '',
   'Bản gốc: Đền Quán Thánh, Hà Nội',
   'Tượng thần Huyền Thiên Trấn Vũ ngồi trên bệ đá, mặt vuông, tóc xõa, chân trần, mặc áo đạo sĩ. Tay trái bắt ấn, tay phải đặt lên chuôi kiếm; kiếm có rắn quấn, mũi kiếm chống lên lưng rùa. Tượng được đúc năm 1677 trong đợt trùng tu do chúa Trịnh Tạc cho tiến hành, quan Vũ Công Chấn trực tiếp chỉ huy, thay cho tượng gỗ trước đó. Đây là tác phẩm tiêu biểu của nghề đúc đồng thế kỷ 17, thường được gắn với làng Ngũ Xã.

Bảo vật quốc gia: Quyết định số 2496/QĐ-TTg ngày 22/12/2016 (đợt 5).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Pho tượng đồng đen cao gần 4 m đúc năm 1677, vị thần trấn giữ phía bắc kinh thành Thăng Long.',
   '## Trấn Vũ – vị thần giữ cửa Bắc Thăng Long

Kinh thành Thăng Long xưa có bốn ngôi đền trấn giữ bốn hướng, gọi là **Thăng Long tứ trấn**. Giữ phía bắc là đền Quán Thánh, nơi có pho tượng đồng đen **Huyền Thiên Trấn Vũ**.

### Vị thần trông ra sao?

Thần ngồi uy nghi, cao gần **4 mét**, nhưng ăn mặc rất giản dị:

- áo đạo sĩ, **chân trần, tóc xõa**;
- tay trái giơ lên **bắt ấn trừ tà**;
- tay phải chống kiếm.

### Rắn và rùa

Quanh thanh kiếm có **con rắn** quấn, mũi kiếm chống trên lưng **con rùa**. Theo truyền thuyết Đạo giáo, đó là hai con yêu quái đã bị thần thu phục.

### Ai đã làm ra pho tượng?

Năm **1677**, chúa Trịnh Tạc cho tu sửa ngôi đền và thay tượng gỗ bằng tượng đồng. Người chỉ huy việc đúc là quan **Vũ Công Chấn**. Ngay trong đền còn một pho tượng đá nhỏ mà các nhà nghiên cứu cho là chân dung của ông. Hiếm khi ta được thấy mặt người làm ra một báu vật từ hơn 300 năm trước.

### "Đồng đen" là gì?

Tượng được đúc bằng đồng rồi **hun khói** cho lên màu đen bóng, chứ không phải một kim loại đặc biệt.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Đền Quán Thánh, Hà Nội**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- Tuổi Trẻ: *Bí ẩn người làm bảo vật quốc gia – Kỳ 1: Vị ''công công'' làm hai bảo vật*
- Znews: *Thần thiêng đền Quán Thánh*
- Vietnamtourism.com: *Đền Quán Thánh Hà Nội: lịch sử, tượng đồng đen và cách tham quan*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-VN-0011',
   (SELECT id FROM zones WHERE code = 'VN'),
   'Ấn vàng Đại Việt quốc Nguyễn chúa vĩnh trấn chi bảo',
   'Ngày 6 tháng 12 năm Vĩnh Thịnh thứ 5 (1709), đời vua Lê Dụ Tông',
   'Vàng',
   'Cao 6,3 cm; mặt ấn 10,84 × 10,84 cm; dày 1,1 cm; nặng 2,35 kg',
   'Báu vật của các chúa Nguyễn, sau là của triều Nguyễn; chuyển giao cho Nhà nước năm 1945',
   '',
   'Bản gốc: Bảo tàng Lịch sử Quốc gia, Hà Nội',
   'Ấn vuông, núm là tượng nghê vờn ngọc, đầu ngẩng quay sang trái. Mặt ấn đúc chữ triện nghĩa là vật báu của chúa Nguyễn nước Đại Việt trấn giữ lâu dài. Lưng ấn khắc tuổi vàng, trọng lượng và ngày chế tạo; cạnh dưới ghi tên quan giám sát là Qua Tuệ Thư. Ấn làm thời chúa Nguyễn Phúc Chu, là ấn có niên đại sớm nhất liên quan đến họ Nguyễn, và được vua Gia Long chọn làm báu vật truyền ngôi.

Bảo vật quốc gia: Quyết định số 2496/QĐ-TTg ngày 22/12/2016 (đợt 5).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Chiếc ấn vàng năm 1709 của chúa Nguyễn Phúc Chu, về sau thành báu vật truyền ngôi của triều Nguyễn.',
   '## Chiếc ấn vàng của chúa Nguyễn

Năm 1709, đất nước có vua Lê ở Thăng Long, nhưng phía nam do **các chúa Nguyễn** cai quản. Năm ấy, chúa **Nguyễn Phúc Chu** cho đúc một chiếc ấn bằng vàng.

### Đọc chiếc ấn

Mặt ấn khắc chữ triện: *Đại Việt quốc Nguyễn chúa vĩnh trấn chi bảo*, nghĩa là **"Vật báu của chúa Nguyễn nước Đại Việt, trấn giữ lâu dài"**.

Lưng ấn ghi rất cẩn thận, giống một "giấy khai sinh":

- vàng 8 tuổi, nặng hơn 64 lạng (**2,35 kg**);
- chế tạo ngày 6 tháng 12 năm Vĩnh Thịnh thứ 5;
- tên vị quan trông coi việc đúc.

Ngày tháng ghi theo niên hiệu vua Lê, cho thấy chúa Nguyễn vẫn thừa nhận nhà Lê.

### Con nghê trên núm ấn

Núm ấn là một con **nghê đang vờn viên ngọc**, đầu ngẩng cao quay sang bên. Nghê là con vật thiêng quen thuộc của đình chùa Việt Nam.

### Từ chúa đến vua

Gần 100 năm sau, Nguyễn Ánh thống nhất đất nước, lên ngôi thành vua **Gia Long**. Ông chọn chiếc ấn cũ của tổ tiên làm **báu vật truyền ngôi**. Năm 1945, ấn được triều Nguyễn bàn giao cho chính quyền cách mạng.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Bảo tàng Lịch sử Quốc gia, Hà Nội**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- VnExpress: *Những chiếc ấn bảo vật quốc gia*
- Bảo tàng Lịch sử Quốc gia: *Introduce our new book: Royal Seals of the Nguyen dynasty in Vietnam*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-VN-0012',
   (SELECT id FROM zones WHERE code = 'VN'),
   'Đại hồng chung chùa Thiên Mụ',
   'Năm 1710, thời chúa Nguyễn Phúc Chu',
   'Đồng',
   'Cao 2,5 m cả quai (thân 1,88 m); đường kính miệng 1,4 m; nặng khoảng 2 tấn',
   'Chùa Thiên Mụ, thành phố Huế (tại chỗ)',
   '',
   'Bản gốc: Chùa Thiên Mụ, Huế',
   'Chuông do chúa Nguyễn Phúc Chu, đệ tử đời thứ 30 dòng thiền Tào Động, cho đúc năm 1710 để cúng dường Tam bảo. Quai chuông là con bồ lao hai đầu, lưng có bông sen. Vai chuông trang trí xen kẽ bốn rồng, bốn phụng; thân chuông có tám chữ Thọ viết theo tám kiểu khác nhau cùng bài minh. Các đề tài kết hợp biểu tượng của Phật giáo, Nho giáo và Đạo giáo, tiêu biểu cho nghệ thuật đúc đồng Đàng Trong đầu thế kỷ 18.

Bảo vật quốc gia: Quyết định số 2599/QĐ-TTg ngày 30/12/2013 (đợt 2).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Quả chuông nặng khoảng 2 tấn do chúa Nguyễn Phúc Chu cho đúc năm 1710, tiêu biểu cho nghề đúc đồng xứ Huế.',
   '## Tiếng chuông Thiên Mụ

*"Gió đưa cành trúc la đà, tiếng chuông Thiên Mụ, canh gà Thọ Xương"*. Câu ca dao quen thuộc nhắc đến tiếng chuông của ngôi chùa cổ bên sông Hương.

### Món quà của một vị chúa

Năm **1710**, chúa **Nguyễn Phúc Chu** cho đúc quả chuông lớn này để dâng cúng chùa. Ông là người rất sùng đạo Phật, có pháp danh riêng. Năm năm sau, ông còn cho dựng tấm bia lớn trên lưng rùa kể lại việc trùng tu chùa.

### Hai tấn đồng

Chuông cao **2,5 mét** tính cả quai, miệng rộng 1,4 mét, nặng khoảng **2 tấn**. Đúc một khối đồng lớn như vậy mà hoa văn vẫn sắc nét là thử thách lớn với người thợ thế kỷ 18.

### Tìm gì trên quả chuông?

- **Quai chuông** hình con bồ lao hai đầu. Theo truyền thuyết, bồ lao thích gầm to, nên được đặt trên chuông để tiếng vang xa.
- **Vai chuông** có bốn rồng xen bốn phụng.
- **Tám chữ Thọ**, mỗi chữ viết một kiểu.

Rồng phụng, chữ Thọ và hoa sen cùng xuất hiện cho thấy ba dòng tư tưởng **Phật, Nho, Lão** hòa vào nhau trong đời sống người Việt.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Chùa Thiên Mụ, Huế**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- VietnamPlus (TTXVN): *Về cố đô Huế, chiêm ngưỡng 2 Bảo vật Quốc gia ở chùa Thiên Mụ*
- Kiến Thức: *Chiêm ngưỡng quả chuông cổ đẹp nhất Việt Nam*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now())
ON CONFLICT (code) DO NOTHING;
UPDATE zones SET next_seq = GREATEST(next_seq, 12) WHERE code = 'VN';

-- ===== HT – Hoàng triều =====
INSERT INTO artifacts (code, zone_id, name, dating, material, dimensions, discovery_place,
  conservation_status, storage_location, expert_description, status, created_by, summary,
  public_description, editor_id, submitted_at, published_at) VALUES
  ('DCSV-HT-0008',
   (SELECT id FROM zones WHERE code = 'HT'),
   'Ấn vàng Sắc mệnh chi bảo',
   'Năm Minh Mạng thứ 8 (1827)',
   'Vàng',
   'Mặt ấn khoảng 14 × 14 cm, cao 11 cm; nặng khoảng 8,3 kg',
   'Hoàng cung Huế; triều Nguyễn chuyển giao cho Nhà nước năm 1945',
   '',
   'Bản gốc: Bảo tàng Lịch sử Quốc gia, Hà Nội',
   'Ấn vàng quai hình rồng, đúc năm 1827 cùng thời với ấn Hoàng đế tôn thân chi bảo. Sách Đại Nam thực lục chép ấn Sắc mệnh chi bảo vuông 3 tấc 2 phân, dày 3 phân 2 ly, quai hình rồng cuộn, đúc bằng vàng mười tuổi. Ấn dùng đóng trên các văn bản ban cấp cho quan văn, võ và phong tặng thần dân, trong đó có sắc phong; dấu ấn này còn thấy trên nhiều sắc phong lưu ở các đình, đền, dòng họ.

Bảo vật quốc gia: Quyết định số 2382/QĐ-TTg ngày 25/12/2015 (đợt 4).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Ấn vàng nặng khoảng 8,3 kg đúc năm 1827, dùng đóng lên các sắc phong của vua triều Nguyễn.',
   '## Sắc mệnh chi bảo – con dấu trên những tờ sắc phong

Nhiều đình làng, đền thờ, nhà thờ họ ở Việt Nam còn giữ những **tờ sắc phong** giấy vàng có dấu son đỏ vuông vức. Với sắc phong triều Nguyễn, dấu son ấy thường chính là của chiếc ấn này.

### Sắc mệnh nghĩa là gì?

"Sắc mệnh" là **mệnh lệnh của nhà vua**. Ấn được đóng khi vua ban chức tước cho quan lại, phong tặng cho người có công hoặc phong cho thần thành hoàng của làng.

### Hơn 8 kg vàng

Ấn được đúc năm **1827**, đời vua Minh Mạng, nặng khoảng 8,3 kg. Quai ấn là một con **rồng cuộn**, loài vật tượng trưng cho hoàng đế. Sách *Đại Nam thực lục* của triều Nguyễn có ghi lại việc đúc ấn cùng kích thước từng chiều.

### Vì sao vua cần nhiều ấn?

Triều Nguyễn có nhiều ấn vàng, ấn ngọc, **mỗi chiếc dùng cho một loại văn bản**. Cách làm này giúp phân biệt giấy tờ và chống giả mạo, giống như ngày nay mỗi cơ quan có con dấu riêng.

### Từ Huế ra Hà Nội

Năm 1945, vua Bảo Đại thoái vị, các báu vật hoàng cung được bàn giao cho chính quyền cách mạng. Trong nhiều thập niên, bộ sưu tập được cất trong kho ngân hàng, đến năm 2007 mới trở lại bảo tàng.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Bảo tàng Lịch sử Quốc gia, Hà Nội**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- VietNamNet: *New national treasures: King Minh Mang''s roughly 9kg gold seal*
- Báo Lai Châu: *11 chiếc ấn rồng vàng tinh xảo của triều Nguyễn*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-HT-0009',
   (SELECT id FROM zones WHERE code = 'HT'),
   'Bia Khiêm Cung Ký',
   'Bài văn soạn năm 1871, bia dựng năm 1875, đời vua Tự Đức',
   'Đá',
   'Nặng khoảng 20 tấn (ước tính)',
   'Nhà bia trong lăng Tự Đức, thành phố Huế (tại chỗ)',
   '',
   'Bản gốc: Lăng Tự Đức, thuộc Trung tâm Bảo tồn Di tích Cố đô Huế',
   'Bia khắc bài Khiêm Cung Ký do chính vua Tự Đức soạn khi còn sống, khác với bia ở các lăng vua trước. Hai mặt bia có 4.935 chữ Hán, là bia nhiều chữ nhất Việt Nam và lớn nhất trong các bia cùng loại ở lăng vua Nguyễn. Nội dung kể việc xây lăng, tả cảnh lăng, đồng thời bày tỏ nỗi lòng của vua với đất nước và những việc riêng, không theo khuôn mẫu văn bia cung đình.

Bảo vật quốc gia: Quyết định số 2382/QĐ-TTg ngày 25/12/2015 (đợt 4).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Tấm bia vua Tự Đức tự viết về đời mình, 4.935 chữ Hán khắc kín hai mặt, nhiều chữ nhất Việt Nam.',
   '## Khiêm Cung Ký – lời tự thú khắc trên đá

Ở lăng các vua Nguyễn, tấm bia lớn thường do **vua con viết để ca ngợi vua cha**. Vua **Tự Đức** không có con nối dõi, nên ông tự viết cho mình. Kết quả là một tấm bia không giống bất kỳ bia hoàng cung nào khác.

### Vua viết gì về mình?

Trong gần **5.000 chữ Hán**, nhà vua kể:

- chuyện xây lăng và cảnh đẹp quanh lăng;
- sức khỏe yếu, nỗi buồn không có con;
- **nỗi day dứt vì để mất đất vào tay người Pháp**.

Ông trị vì 36 năm (1847–1883), lâu nhất triều Nguyễn, đúng vào giai đoạn nước ta mất dần chủ quyền.

### Chữ "Khiêm"

"Khiêm" nghĩa là khiêm nhường. Khu lăng lúc đầu tên Vạn Niên Cơ, sau đổi thành **Khiêm Cung**, và nhiều công trình trong lăng đều mang chữ Khiêm. Sinh thời, vua thường đến đây nghỉ ngơi, làm thơ, đọc sách.

### Tấm bia khổng lồ

Bia nặng khoảng **20 tấn**, đặt trong nhà bia hai tầng mái. Đá lớn như vậy phải vận chuyển đường dài về Huế bằng sức người, một công việc vô cùng vất vả ở thế kỷ 19.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Lăng Tự Đức, thuộc Trung tâm Bảo tồn Di tích Cố đô Huế**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- Kiến Thức: *Chiêm ngưỡng loạt bia đá cổ khắc ''lời vàng'' của vua chúa nhà Nguyễn*
- Khám phá Huế (khamphahue.com.vn): *Khiem Cung Ky Stele*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-HT-0010',
   (SELECT id FROM zones WHERE code = 'HT'),
   'Bảo kiếm An Dân',
   'Đời vua Khải Định (1916–1925)',
   'Sắt, vàng, ngọc, đồi mồi',
   'Dài khoảng 90 cm',
   'Hoàng cung Huế; triều Nguyễn chuyển giao cho Nhà nước tháng 8/1945',
   '',
   'Bản gốc: Bảo tàng Lịch sử Quốc gia, Hà Nội',
   'Kiếm có kiểu dáng gần với kiếm Pháp và phương Tây thế kỷ 18–19 nhưng trang trí theo mỹ thuật cung đình Nguyễn: rồng năm móng, mặt trời, hoa cúc dây, tản vân, hồi văn chữ S. Vua Khải Định đeo kiếm này trong nhiều sự kiện, từ ảnh chân dung năm 1916, chuyến ra Bắc năm 1918 đến lễ mừng kết thúc Thế chiến thứ nhất ở Huế năm 1919. Theo TS Phạm Quốc Quân, đây là thanh kiếm duy nhất có tên riêng trong bộ sưu tập bảo vật hoàng cung của bảo tàng.

Bảo vật quốc gia: Quyết định số 73/QĐ-TTg ngày 18/01/2024 (đợt 12).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Thanh kiếm của vua Khải Định, dáng kiếm Tây, trang trí rồng năm móng, làm từ sắt, vàng, ngọc và đồi mồi.',
   '## An Dân bảo kiếm – nơi Đông gặp Tây

**An Dân** nghĩa là "làm cho dân được yên". Đó là tên thanh kiếm của **vua Khải Định**, vị vua thứ 12 của triều Nguyễn.

### Dáng Tây, hồn Việt

Nhìn hình dáng, bạn sẽ thấy kiếm giống những thanh kiếm sĩ quan **Pháp**. Nhưng hãy nhìn gần hoa văn:

- **rồng năm móng**, chỉ vua mới được dùng;
- mặt trời, mây, hoa cúc dây;
- vỏ bọc **đồi mồi**, điểm vàng và ngọc.

Nhà vua lấy cảm hứng từ kiếm Pháp rồi cho nghệ nhân cung đình làm lại theo ý mình.

### Thanh kiếm trong những bức ảnh

Thời Khải Định đã có máy ảnh, nên ta biết chính xác vua dùng kiếm khi nào: ảnh chân dung năm **1916**, chuyến ra Bắc năm **1918**, lễ mừng Thế chiến thứ nhất kết thúc tại Huế năm **1919**.

### Biểu tượng của một thời

Đầu thế kỷ 20, triều đình Huế vẫn còn nghi lễ và cung điện, nhưng quyền lực thật nằm trong tay người Pháp. Thanh kiếm đẹp và sang trọng này vì thế cũng khiến người xem suy nghĩ về **khoảng cách giữa cái tên "An Dân" và thực tế** của đất nước khi đó.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Bảo tàng Lịch sử Quốc gia, Hà Nội**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- VietNamNet: *National treasure: Precious An Dan Sword*
- Kiến Thức: *Điều bất ngờ về thanh bảo kiếm vừa trở thành Bảo vật quốc gia*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-HT-0011',
   (SELECT id FROM zones WHERE code = 'HT'),
   'Tác phẩm Đường Kách mệnh',
   'Năm 1927',
   'Giấy, in thạch',
   '101 trang',
   'Xuất bản tại Quảng Châu, Trung Quốc',
   '',
   'Bản gốc: Bảo tàng Lịch sử Quốc gia, Hà Nội (số hiệu BTCM 6696)',
   'Sách tập hợp các bài giảng của Nguyễn Ái Quốc tại những lớp huấn luyện cán bộ của Hội Việt Nam Cách mạng Thanh niên ở Quảng Châu giai đoạn 1925–1927, do Bộ Tuyên truyền của Hội Liên hiệp các dân tộc bị áp bức xuất bản. Nội dung trình bày lý luận, phương pháp tổ chức và đạo đức người cách mạng bằng chữ quốc ngữ. Sách được bí mật đưa về nước theo đường Lạng Sơn và đường biển Quảng Châu – Hải Phòng. Bản của bảo tàng là một trong số ít bản gốc năm 1927 còn lại.

Bảo vật quốc gia: Quyết định số 1426/QĐ-TTg ngày 01/10/2012 (đợt 1).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Cuốn sách in năm 1927 tập hợp bài giảng của Nguyễn Ái Quốc, được bí mật mang về nước để chuẩn bị cách mạng.',
   '## Đường Kách mệnh – cuốn sách đi trong bóng tối

Những năm 1920, đất nước vẫn có vua triều Nguyễn trên ngai vàng, nhưng quyền hành thuộc về thực dân Pháp. Ở **Quảng Châu** (Trung Quốc), một người Việt Nam lấy tên **Nguyễn Ái Quốc** mở lớp dạy cho thanh niên yêu nước.

### Từ bài giảng thành sách

Năm **1927**, các bài giảng được tập hợp và in thành cuốn sách hơn 100 trang bằng cách **in thạch**, tức viết chữ rồi in từ khuôn đá. Vì vậy chữ trong sách trông giống chữ viết tay.

### "Kách mệnh" viết sai chính tả?

Không hẳn. Tác giả thường dùng chữ **K** thay cho chữ C trong một số từ, một cách viết riêng của Người thời đó.

### Mang sách về nước

Cuốn sách bị cấm, nên phải đưa về bí mật:

- **đường bộ** qua Lạng Sơn;
- **đường biển** từ Quảng Châu về Hải Phòng, do ông Nguyễn Lương Bằng làm việc trên tàu mang theo.

### Vì sao cuốn sách quan trọng?

Sách dùng lời lẽ dễ hiểu, trả lời các câu hỏi: vì sao phải làm cách mạng, làm như thế nào, và **người cách mạng cần đạo đức ra sao**. Những học trò của lớp học ấy đã góp phần chuẩn bị cho sự ra đời của Đảng Cộng sản Việt Nam năm 1930.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Bảo tàng Lịch sử Quốc gia, Hà Nội (số hiệu BTCM 6696)**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- Bảo tàng Lịch sử Quốc gia: *The Revolutionary road “Đường Kách Mệnh”*
- Sài Gòn Giải Phóng: *Công bố bản gốc Bảo vật Quốc gia “Đường Kách mệnh”*
- Báo Hà Tĩnh: *“Đường Kách Mệnh”: Kim chỉ nam cho cách mạng Việt Nam*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-HT-0012',
   (SELECT id FROM zones WHERE code = 'HT'),
   'Ngục trung nhật ký (Nhật ký trong tù)',
   'Từ tháng 8/1942 đến tháng 9/1943',
   'Sổ tay giấy, viết chữ Hán',
   '9,5 × 12,5 cm',
   'Viết trong các nhà giam ở Quảng Tây, Trung Quốc; Chủ tịch Hồ Chí Minh trao cho ban tổ chức triển lãm tại Hà Nội ngày 14/9/1955',
   'Bìa xanh đã bạc màu',
   'Bản gốc: Bảo tàng Lịch sử Quốc gia, Hà Nội (số hiệu BTCM 6698)',
   'Cuốn sổ tay nhỏ ghi 133 bài thơ chữ Hán, phần lớn theo thể thất ngôn tứ tuyệt, cùng một số ghi chép. Bìa ghi bốn chữ Ngục trung nhật ký, bốn câu thơ và hình hai nắm tay bị xích. Thơ được viết khi Hồ Chí Minh bị chính quyền Tưởng Giới Thạch bắt và giải qua 18 nhà giam ở 13 huyện của Quảng Tây. Năm 1955, Người trao cuốn sổ cho triển lãm ở phố Bích Câu, Hà Nội, sau đó hiện vật được đưa về Bảo tàng Cách mạng Việt Nam.

Bảo vật quốc gia: Quyết định số 1426/QĐ-TTg ngày 01/10/2012 (đợt 1).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Cuốn sổ tay nhỏ ghi 133 bài thơ chữ Hán của Hồ Chí Minh, viết trong hơn một năm bị giam ở Quảng Tây.',
   '## Cuốn sổ nhỏ hơn bàn tay

Chỉ **9,5 × 12,5 cm**, cuốn sổ này có thể bỏ gọn vào túi áo. Bên trong là **133 bài thơ** của Hồ Chí Minh, viết khi bị giam ở Quảng Tây (Trung Quốc) từ tháng 8/1942 đến tháng 9/1943.

### Mười tám nhà giam

Trong hơn một năm, Người bị giải qua **18 nhà giam ở 13 huyện**, nhiều khi đi bộ, tay bị trói. Thơ được viết bằng chữ Hán, phần lớn chỉ bốn câu, ghi lại cảnh nhà tù, bạn tù, ánh trăng qua cửa sổ.

### Hai nắm tay trên bìa

Ngoài bìa có bốn chữ *Ngục trung nhật ký*, bốn câu thơ và hình vẽ **hai nắm tay bị xích** đang giơ lên. Bốn câu thơ nói rằng thân thể ở trong tù nhưng tinh thần ở ngoài.

### Cuốn sổ đến bảo tàng thế nào?

Ngày **14/9/1955**, khi đến xem trước một triển lãm ở Hà Nội, Chủ tịch Hồ Chí Minh lấy cuốn sổ ra và nói đại ý rằng Người còn giữ quyển sổ từ mười mấy năm trước, xem có dùng được thì dùng. Từ hôm đó, cuốn sổ được trưng bày và lưu giữ tại bảo tàng.

### Giữ gìn trang giấy cũ

Giấy và mực rất sợ ánh sáng, vì vậy hiện vật được bảo quản ở nhiệt độ, độ ẩm ổn định và **hạn chế tối đa ánh sáng**.

### Bản gốc đang ở đâu?

Hiện vật gốc thuộc **Bảo tàng Lịch sử Quốc gia, Hà Nội (số hiệu BTCM 6698)**. Hiện vật đã được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu và ảnh chụp.

### Nguồn tham khảo

- Bảo tàng Lịch sử Quốc gia: *The original prison diary (Nhật Ký Trong Tù)*
- Báo Lào Cai: *Hành trình sưu tầm, bảo quản “Nhật ký trong tù”*
- VnExpress: *Bảo vật Quốc gia độc đáo*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now())
ON CONFLICT (code) DO NOTHING;
UPDATE zones SET next_seq = GREATEST(next_seq, 12) WHERE code = 'HT';

COMMIT;
