-- Bộ dữ liệu hiện vật có thật cho 5 khu trưng bày, đã qua duyệt (Đã xuất bản).
-- Sinh tự động từ dữ liệu nghiên cứu; nguồn, ảnh và giấy phép từng hiện vật:
-- docs/du-lieu/nguon-hien-vat.md. Chạy sau 03_seed.sql (cần sẵn 5 khu và
-- ít nhất một tài khoản Chuyên viên sưu tập và một Biên tập viên).

-- ===== KN – Khởi nguồn =====
UPDATE zones SET description = 'Khu Khởi nguồn đưa khách về chặng dài nhất của lịch sử Việt Nam: từ những dấu vết đầu tiên của con người trên mảnh đất này, cách nay hàng chục vạn năm, cho tới khi nước Âu Lạc mất vào tay nhà Triệu năm 179 TCN. Phần lớn thời gian ấy chưa có chữ viết, nên những gì ta biết chủ yếu đến từ khảo cổ học: răng hóa thạch trong hang đá Lạng Sơn, công cụ ghè đẽo ở Núi Đọ (Thanh Hóa), Sơn Vi (Phú Thọ) và nhiều nơi khác.

Bước sang thời đá mới, khoảng 18.000–7.000 năm trước, cư dân các văn hóa Hòa Bình và Bắc Sơn sống trong hang động đá vôi, biết mài lưỡi rìu, làm gốm và bắt đầu trồng trọt bên cạnh săn bắt, hái lượm. Đến cuối thời đá mới và sơ kỳ kim khí, khoảng 5.000–3.000 năm trước, con người đã định cư thành làng, nhiều nhóm lấy trồng lúa nước làm nghề chính. Các văn hóa Phùng Nguyên, Đồng Đậu, Gò Mun tiếp nối nhau ở lưu vực sông Hồng, đặt nền cho những nhà nước đầu tiên.

Khoảng 2.500–2.000 năm trước, trên đất Việt Nam hình thành ba trung tâm văn hóa lớn: Đông Sơn ở phía Bắc, Sa Huỳnh ở miền Trung và Đồng Nai ở phía Nam. Gắn với văn hóa Đông Sơn là nhà nước Văn Lang của các Vua Hùng và sau đó là nước Âu Lạc của An Dương Vương, đóng đô ở Cổ Loa. Trống đồng Ngọc Lũ, Hoàng Hạ, thạp Đào Thịnh hay pho tượng nhỏ hai người cõng nhau thổi khèn cho thấy một xã hội trồng lúa, ở nhà sàn, đi thuyền, có lễ hội và nghề đúc đồng rất phát triển. Ở miền Trung, những món trang sức vàng trong mộ chum Lai Nghi cho thấy cư dân Sa Huỳnh đã giao lưu rộng với bên ngoài.

Cổ Loa là điểm kết của khu trưng bày. Kho mũi tên đồng Cầu Vực và những khuôn đúc mũi tên tìm thấy ở đền Thượng biến truyền thuyết nỏ thần thành câu chuyện có bằng chứng: Âu Lạc từng có xưởng đúc vũ khí do nhà nước tổ chức. Dù vậy, sau nhiều lần đánh không được, Triệu Đà dùng kế chia rẽ, và năm 179 TCN Âu Lạc rơi vào ách đô hộ, mở đầu thời Bắc thuộc kéo dài hơn một nghìn năm.

Ý nghĩa lớn nhất của khu Khởi nguồn là cho thấy những gì người Việt cổ đã tạo dựng trước khi bị đô hộ: nghề trồng lúa nước, kỹ thuật đúc đồng đỉnh cao, tín ngưỡng phồn thực, lễ hội và ý thức về một cộng đồng có nhà nước riêng. Đó là nền tảng giúp cộng đồng giữ được bản sắc qua thời kỳ Bắc thuộc tiếp theo, được kể ở khu Giao thoa.'
  WHERE code = 'KN';

INSERT INTO artifacts (code, zone_id, name, dating, material, dimensions, discovery_place,
  conservation_status, storage_location, expert_description, status, created_by, summary,
  public_description, editor_id, submitted_at, published_at) VALUES
  ('DCSV-KN-0001',
   (SELECT id FROM zones WHERE code = 'KN'),
   'Rìu tay đá Núi Đọ',
   'Bảo tàng ghi khoảng 400.000–300.000 năm cách ngày nay (sơ kỳ thời đại đá cũ); niên đại này đang bị một số nhà khoa học đặt lại vấn đề',
   'Đá bazan',
   '',
   'Di chỉ Núi Đọ (núi Quy Sơn), vùng Thiệu Khánh, huyện Thiệu Hóa (nay một phần thuộc thành phố Thanh Hóa), tỉnh Thanh Hóa; phát hiện năm 1960',
   '',
   'Bản gốc: Bảo tàng Lịch sử Quốc gia, Hà Nội (phần trưng bày Việt Nam thời tiền sử)',
   'Rìu tay được ghè đẽo thô từ khối đá bazan, cả hai mặt đều có vết ghè, dáng cân đối. Bảo tàng xếp đây vào loại công cụ tiêu biểu người nguyên thủy dùng khi kiếm thức ăn. Núi Đọ là khối bazan nằm bên bờ phải sông Chu, các mảnh đá vỡ trên sườn núi là nguồn nguyên liệu tại chỗ; ngay từ những năm đầu nghiên cứu, người ta đã thu thập khoảng 1.500 hiện vật đá, phần lớn là mảnh tước, cùng một số rìu tay và công cụ chặt. Nhà khảo cổ Liên Xô P. I. Boriskovsky xếp di chỉ vào sơ kỳ đá cũ, nhưng năm 1986 các nhà khảo cổ Việt Nam phát hiện tại Núi Đọ một xưởng chế tác đá thời đồng thau, nên niên đại của các rìu dạng này đang được xem xét lại.',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Chiếc rìu đá ghè thô ở Núi Đọ (Thanh Hóa) được bảo tàng giới thiệu là dấu vết sớm của người nguyên thủy trên đất Việt Nam, dù niên đại còn tranh luận.',
   '## Rìu tay Núi Đọ – câu chuyện mở đầu và một dấu hỏi lớn

Phần trưng bày **Việt Nam thời tiền sử** ở Bảo tàng Lịch sử Quốc gia mở đầu bằng những vật trông rất giản dị: vài chiếc răng hóa thạch và những khối đá được ghè đẽo thô. Trong số đó có **rìu tay Núi Đọ** – một trong những hiện vật quen thuộc nhất khi nói về buổi đầu có con người trên đất Việt Nam.

### Núi Đọ ở đâu?

Núi Đọ là một ngọn núi đá bazan nhỏ bên bờ sông Chu, gần thành phố Thanh Hóa ngày nay. Đá ở đây rất rắn, các mảnh vỡ trên sườn núi là nguồn nguyên liệu sẵn có để làm công cụ. Năm 1960, khi khảo sát vùng này, các nhà khảo cổ nhận thấy nhiều mảnh đá có dấu ghè đẽo nằm rải rác trên sườn núi. Những năm sau đó, họ thu thập được khoảng 1.500 hiện vật đá. Năm 1962, Núi Đọ được xếp hạng di tích quốc gia ngay trong đợt đầu tiên.

### Chiếc rìu được làm thế nào?

Người xưa chọn một khối bazan, dùng hòn đá khác ghè vỡ dần **cả hai mặt** cho đến khi được một công cụ có dáng cân đối. Rìu không có cán, không được mài, chỉ cầm trực tiếp trong tay. Bảo tàng xem đây là công cụ tiêu biểu của người nguyên thủy khi họ tìm kiếm thức ăn.

### Bao nhiêu tuổi? Một câu hỏi còn mở

Nhãn hiện vật của bảo tàng ghi niên đại **khoảng 400.000–300.000 năm** cách ngày nay, thuộc sơ kỳ thời đại đá cũ. Đây là kết luận của nhà khảo cổ Liên Xô P. I. Boriskovsky, người nghiên cứu Núi Đọ nhiều mùa từ những năm 1960.

Tuy vậy, khoa học luôn tự kiểm tra lại mình. Năm 1986, các nhà khảo cổ Việt Nam tìm thấy ở Núi Đọ một **xưởng chế tác đá thời đồng thau**. Một nghiên cứu công bố năm 2018 của các nhà khảo cổ Nga và Việt Nam cho rằng nhiều công cụ trông "rất cổ" ở đây có thể được làm muộn hơn nhiều, vì ở Đông Nam Á, kiểu rìu ghè thô được dùng suốt hàng chục vạn năm.

Vì thế, khi ngắm chiếc rìu này, bạn đang nhìn vào cả một cuộc tranh luận khoa học: hiện vật thì có thật, nhưng tuổi của nó vẫn cần thêm bằng chứng như đo niên đại tuyệt đối hay tìm lớp đất chứa công cụ.

### Bản gốc đang ở đâu?

Rìu tay Núi Đọ được giới thiệu trong phần trưng bày **Việt Nam thời tiền sử** tại **Bảo tàng Lịch sử Quốc gia**, Hà Nội. Hiện vật này không phải Bảo vật quốc gia. Di chỉ Núi Đọ vẫn nằm ở Thanh Hóa, là di tích quốc gia được xếp hạng từ năm 1962.

### Nguồn tham khảo

- Bảo tàng Lịch sử Quốc gia: *Hand-axe*
- Bảo tàng Lịch sử Quốc gia: *Paleolithic Period*
- Báo Văn hóa: *Di tích quốc gia Núi Đọ bị ''xâu xé'' nghiêm trọng*
- Viện Khảo cổ học và Dân tộc học, Viện Hàn lâm Khoa học Nga (Chi nhánh Siberia): *Derevianko A.P., Nguyen Khac Su và cộng sự (2018), Archaeology, Ethnology and Anthropology of Eurasia 46/3, tr. 3–21*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-KN-0002',
   (SELECT id FROM zones WHERE code = 'KN'),
   'Trống đồng Ngọc Lũ',
   'Văn hóa Đông Sơn, khoảng thế kỷ 3–2 TCN (cách nay khoảng 2.500 năm)',
   'Đồng',
   'Cao 63 cm, đường kính mặt 79,3 cm, đường kính chân 80 cm',
   'Phát hiện năm 1893–1894 khi đắp đê ở vùng Như Trác – Ngọc Lũ (tỉnh Hà Nam), sau được thờ ở đình làng Ngọc Lũ (huyện Bình Lục); năm 1903 Viện Viễn Đông Bác Cổ đưa về Hà Nội',
   'Còn khá nguyên vẹn, dáng cân đối, hoa văn rõ nét',
   'Bản gốc: Bảo tàng Lịch sử Quốc gia, Hà Nội (số hiệu LSb.5722)',
   'Trống gồm bốn phần: mặt, tang phình, thân hình trụ và chân choãi hình nón cụt; màu đồng xanh xám. Giữa mặt trống là ngôi sao 14 cánh nổi, bao quanh là 16 vành hoa văn gồm họa tiết hình học, vòng tròn tiếp tuyến có chấm giữa và các cảnh sinh hoạt: người đánh trống, giã gạo, đoàn người hóa trang, nhà sàn, hươu và chim bay ngược chiều kim đồng hồ. Tang trống khắc sáu chiếc thuyền chở người cầm vũ khí xen chim thú; thân trống có hình người hóa trang nhảy múa. Hoa văn đúc nổi sắc nét, bố cục chặt chẽ, cho thấy kỹ thuật luyện kim Đông Sơn đã đạt đến đỉnh cao.

Bảo vật quốc gia: Quyết định số 1426/QĐ-TTg ngày 01/10/2012 của Thủ tướng Chính phủ (đợt 1).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Chiếc trống đồng Đông Sơn đẹp và tiêu biểu nhất từng tìm thấy, mặt trống ghi lại đời sống, lễ hội của cư dân Việt cổ cách nay khoảng 2.500 năm.',
   '## Trống đồng Ngọc Lũ – tấm gương soi đời sống người Việt cổ

Nếu chỉ được chọn một hiện vật để kể về thời dựng nước, nhiều nhà nghiên cứu sẽ chọn **trống đồng Ngọc Lũ**. Đây là chiếc trống Đông Sơn có dáng cân đối và hoa văn tinh xảo bậc nhất mà các nhà khảo cổ từng biết, được đúc cách nay khoảng 2.500 năm, vào khoảng thế kỷ 3–2 TCN.

### Một cuộc phát hiện tình cờ

Cuối thế kỷ 19, khoảng năm 1893–1894, người dân vùng Như Trác – Ngọc Lũ (nay thuộc tỉnh Hà Nam) đào đất đắp đê thì bắt gặp chiếc trống. Dân làng đưa trống về thờ ở đình Ngọc Lũ, và cái tên của làng gắn với trống từ đó. Năm 1903, Viện Viễn Đông Bác Cổ của Pháp thu nhận trống và đưa về bảo tàng ở Hà Nội.

### Đọc hoa văn trên mặt trống

Trống cao 63 cm, mặt rộng gần 80 cm, gồm bốn phần: mặt, tang phình, thân và chân. Giữa mặt trống là **ngôi sao 14 cánh** – nhiều người cho là hình mặt trời. Quanh ngôi sao là 16 vòng hoa văn, trong đó đáng chú ý nhất là các cảnh sinh hoạt:

- người giã gạo, người đánh trống, đoàn người đội mũ lông chim nhảy múa;
- những ngôi nhà sàn mái cong;
- đàn hươu và chim bay quanh mặt trống theo chiều ngược kim đồng hồ.

Trên tang trống có **sáu chiếc thuyền** chở người cầm vũ khí, còn thân trống khắc người hóa trang đang múa.

### Vì sao trống Ngọc Lũ quan trọng?

Người Đông Sơn không để lại chữ viết. Vì vậy những hình khắc trên trống chính là một kiểu "sử liệu bằng hình": chúng cho ta biết người Việt cổ trồng lúa nước, ở nhà sàn, đi thuyền, tổ chức lễ hội và có tầng lớp chiến binh. Trống cũng cho thấy thợ đúc thời ấy đã đạt tới đỉnh cao của nghề đúc đồng, đủ sức tạo ra một khối đồng lớn mà hoa văn vẫn sắc nét.

Ngày nay trống Ngọc Lũ được xem là một biểu tượng trung tâm của văn hóa Việt Nam, và hình mặt trống quen thuộc với hầu hết học sinh qua sách giáo khoa lịch sử.

### Bản gốc đang ở đâu?

Bản gốc trống đồng Ngọc Lũ đang được lưu giữ và trưng bày tại **Bảo tàng Lịch sử Quốc gia** ở Hà Nội, mang số hiệu LSb.5722. Năm 2012, trống nằm trong đợt đầu tiên được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia** (Quyết định số 1426/QĐ-TTg ngày 01/10/2012). Hiện vật trong khu Khởi nguồn của DCSV chỉ là phần giới thiệu số; muốn ngắm tận mắt, bạn hãy ghé Bảo tàng Lịch sử Quốc gia.

### Nguồn tham khảo

- Cổng Thông tin điện tử Chính phủ (vanban.chinhphu.vn): *Quyết định số 1426/QĐ-TTg về việc công nhận bảo vật quốc gia*
- Bảo tàng Lịch sử Quốc gia: *The Ngoc Lu drum (LSb.5722)*
- Bảo tàng Lịch sử Quốc gia: *National Treasures: The Ngọc Lũ drum*
- VnExpress: *Bảo vật Quốc gia độc đáo*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-KN-0003',
   (SELECT id FROM zones WHERE code = 'KN'),
   'Trống đồng Hoàng Hạ',
   'Văn hóa Đông Sơn, khoảng thế kỷ 3–2 TCN',
   'Đồng',
   'Cao 61,5 cm, đường kính mặt 78,5 cm, đường kính chân 79,9 cm',
   'Làng Hoàng Hạ, xã Văn Hoàng, huyện Phú Xuyên, Hà Nội; tìm thấy ngày 13/7/1937 ở độ sâu khoảng 1,5 m khi đào mương',
   '',
   'Bản gốc: Bảo tàng Lịch sử Quốc gia, Hà Nội (số hiệu LSb.5723)',
   'Trống gồm bốn phần: mặt, tang, thân và chân; mặt trống chờm ra ngoài tang. Giữa mặt là ngôi sao 16 cánh nổi, bao quanh bởi 15 vành hoa văn; vành chính khắc nhà sàn mái cong có chim đậu, người đánh trống đồng, đôi nam nữ giã gạo, người hóa trang cầm giáo, rìu, khèn và 14 con chim mỏ dài bay ngược chiều kim đồng hồ. Tang trống có sáu thuyền hai tầng, trên thuyền có người bắn cung, chiến binh đội mũ lông và cảnh xử tù binh, giữa các thuyền là chim mỏ dài, dưới thuyền là cá. Thân trống trang trí họa tiết hình học và chiến binh hóa trang cầm rìu; chân hình nón cụt hơi choãi. Trống được xếp cùng nhóm đẹp nhất với các trống Ngọc Lũ, Sông Đà và Cổ Loa.

Bảo vật quốc gia: Quyết định số 1426/QĐ-TTg ngày 01/10/2012 của Thủ tướng Chính phủ (đợt 1).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Trống đồng Đông Sơn đẹp chỉ sau Ngọc Lũ, tìm thấy năm 1937 ở Phú Xuyên (Hà Nội), nổi tiếng với cảnh nhà sàn, lễ hội và đoàn thuyền chiến.',
   '## Trống đồng Hoàng Hạ – "á hậu" của làng trống Đông Sơn

Trong thế giới trống đồng, các nhà nghiên cứu thường ví **trống Hoàng Hạ** là chiếc đẹp thứ hai, chỉ đứng sau trống Ngọc Lũ. Trống cao 61,5 cm, mặt rộng 78,5 cm, được đúc vào khoảng thế kỷ 3–2 TCN, thời kỳ Văn Lang – Âu Lạc.

### Tìm thấy dưới lòng ruộng Phú Xuyên

Ngày 13/7/1937, người dân làng Hoàng Hạ (nay thuộc huyện Phú Xuyên, Hà Nội) đào mương dẫn nước và gặp chiếc trống ở độ sâu khoảng 1,5 m. Việc trống nằm sẵn trong lòng đất, cộng thêm mảnh khuôn đúc trống tìm thấy về sau trong vùng, khiến giới khảo cổ tin rằng chủ nhân của trống là cư dân tại chỗ chứ không phải trống từ nơi khác mang tới.

Phát hiện này còn giúp hiểu thêm về vùng đất trũng phía nam Hà Nội: phải đến thời Đông Sơn, khi phù sa bồi đắp đủ cao, con người mới đến khai phá vùng này và biến nó thành cánh đồng lúa.

### Một ngày hội khắc trên đồng

Giữa mặt trống là **ngôi sao 16 cánh**, quanh đó có 15 vòng hoa văn. Vòng chính kể lại một ngày hội:

- những ngôi nhà sàn mái cong có chim đậu trên nóc;
- trong nhà, người ta đánh trống, một đôi nam nữ giã gạo;
- đoàn người đội mũ lông chim, cầm giáo, rìu, khèn đi quanh mặt trống;
- 14 con chim mỏ dài sải cánh bay theo chiều ngược kim đồng hồ.

Trên tang trống là **sáu chiếc thuyền hai tầng**: có người giương cung, có chiến binh cầm giáo, có cả cảnh xử tù binh mà nhiều nhà nghiên cứu cho là gắn với nghi lễ cầu mưa. Dưới thuyền có cá bơi, giữa các thuyền có chim.

### Trống có phải là cuốn lịch?

Nhà nghiên cứu Bùi Huy Hồng từng đặt một cây cọc ở tâm mặt trống Hoàng Hạ để đo bóng nắng, và cho rằng các vòng hoa văn có thể giúp xác định ngày xuân phân, thu phân, đông chí, hạ chí. Ý kiến này đến nay vẫn còn tranh luận, nhưng nó cho thấy hoa văn trống đồng chứa nhiều tầng nghĩa mà người xưa gửi gắm.

### Bản gốc đang ở đâu?

Trống đồng Hoàng Hạ hiện được lưu giữ và trưng bày tại **Bảo tàng Lịch sử Quốc gia**, Hà Nội, số hiệu LSb.5723. Trống là một trong những hiện vật đầu tiên được công nhận **Bảo vật quốc gia**, theo Quyết định số 1426/QĐ-TTg ngày 01/10/2012 của Thủ tướng Chính phủ.

### Nguồn tham khảo

- Cổng Thông tin điện tử Chính phủ (vanban.chinhphu.vn): *Quyết định số 1426/QĐ-TTg về việc công nhận bảo vật quốc gia*
- Bảo tàng Lịch sử Quốc gia: *National Treasures: The Hoàng Hạ drum*
- Bảo tàng Lịch sử Quốc gia: *The Hoang Ha drum (LSb.5723)*
- Bảo tàng Lịch sử Quốc gia: *National treasure: Hoang Ha bronze drum (PGS. Trịnh Sinh)*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-KN-0004',
   (SELECT id FROM zones WHERE code = 'KN'),
   'Thạp đồng Đào Thịnh',
   'Văn hóa Đông Sơn, khoảng thế kỷ 3–2 TCN',
   'Đồng',
   'Cao 98 cm (kể cả nắp), đường kính miệng 61 cm, đường kính đáy 60 cm',
   'Bờ sông Hồng, làng Đào Thịnh, huyện Trấn Yên, tỉnh Yên Bái; một người dân phát hiện tháng 9/1961 ở chỗ bờ sông sạt lở',
   'Theo lời kể của người dân, lúc mới đào lên giữa nắp có thể còn một tượng thứ năm, nay đã gãy mất; bốn cặp tượng trên nắp còn nguyên',
   'Bản gốc: Bảo tàng Lịch sử Quốc gia, Hà Nội (số hiệu LSb.32967)',
   'Thạp hình trụ, thon dần về đáy, có nắp hình nón cụt. Giữa nắp là ngôi sao 12 cánh, quanh đó 11 vành hoa văn (răng cưa, vòng tròn tiếp tuyến, chim mỏ dài bay ngược chiều kim đồng hồ); trên nắp gắn bốn khối tượng tròn, mỗi khối là một đôi nam nữ đang giao hoan, người nam xõa tóc, đóng khố, đeo dao găm bên hông, người nữ mặc váy ngắn. Thân thạp có 25 vành hoa văn, vành giữa khắc sáu thuyền chở chiến binh cầm cung, lao, giáo, rìu, xen chim Lạc bay. Khi phát hiện, bên trong có tro, một chiếc răng người, một thạp đồng nhỏ có nắp gỗ và đồ tùy táng, cho thấy thạp từng được dùng làm quan tài. Đây là thạp đồng Đông Sơn lớn nhất từng biết.

Bảo vật quốc gia: Quyết định số 1426/QĐ-TTg ngày 01/10/2012 của Thủ tướng Chính phủ (đợt 1).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Thạp đồng lớn nhất từng tìm thấy của văn hóa Đông Sơn, nắp gắn bốn đôi tượng nam nữ giao hoan thể hiện ước vọng phồn thực, sinh sôi của người Việt cổ.',
   '## Thạp đồng Đào Thịnh – chiếc thạp khổng lồ bên bờ sông Hồng

Thạp là loại đồ đựng hình ống, có nắp, người Đông Sơn dùng để chứa lúa giống hoặc đồ quý. Trong hàng chục chiếc thạp đã tìm thấy ở Việt Nam, **thạp Đào Thịnh** là chiếc lớn nhất: cao gần 1 m, miệng rộng 61 cm, được làm vào khoảng thế kỷ 3–2 TCN.

### Hiện ra sau một trận sạt lở

Tháng 9/1961, một người dân làng Đào Thịnh (huyện Trấn Yên, tỉnh Yên Bái) đi đánh cá trên sông Hồng thì thấy chiếc thạp lộ ra ở chỗ bờ sông vừa bị sạt. Lòng sông nơi đó nay đã đổi dòng, chỗ phát hiện xưa giờ nằm giữa sông. Ven sông Hồng thuộc Yên Bái từng cho ra hàng chục chiếc thạp đồng, nhưng không chiếc nào sánh được với Đào Thịnh về kích thước.

### Bốn đôi tượng trên nắp thạp

Điều làm thạp Đào Thịnh nổi tiếng là **bốn khối tượng nhỏ gắn trên nắp**, mỗi khối là một đôi nam nữ đang ôm nhau giao hoan. Người nam xõa tóc, đóng khố, đeo dao bên hông; người nữ mặc váy ngắn. Với người Đông Sơn, đây không phải chuyện khiếm nhã mà là lời cầu mong **phồn thực**: lúa giống trong thạp nảy mầm nhiều, con người và muôn loài sinh sôi.

Ngoài các đôi tượng, thạp còn có:

- ngôi sao 12 cánh ở giữa nắp, giống mặt trời trên trống đồng;
- đàn chim mỏ dài bay vòng quanh nắp;
- 25 vành hoa văn trên thân, trong đó nổi bật là sáu chiếc thuyền chở chiến binh cầm cung, giáo, rìu.

### Vừa là đồ đựng, vừa là quan tài

Khi được tìm thấy, trong lòng thạp có tro, một chiếc răng người và một chiếc thạp đồng nhỏ có nắp gỗ. Điều đó cho thấy thạp đã được dùng làm nơi chôn cất người chết. Người Đông Sơn thường chôn người trong quan tài thân cây khoét rỗng, nên việc dùng một chiếc thạp đồng lớn như thế gợi ý chủ nhân có địa vị rất cao.

### Bản gốc đang ở đâu?

Thạp đồng Đào Thịnh đang được trưng bày tại **Bảo tàng Lịch sử Quốc gia**, Hà Nội, cạnh các trống đồng Đông Sơn nổi tiếng, với số hiệu LSb.32967. Thạp được công nhận **Bảo vật quốc gia** ngay đợt đầu tiên theo Quyết định số 1426/QĐ-TTg ngày 01/10/2012 của Thủ tướng Chính phủ.

### Nguồn tham khảo

- Cổng Thông tin điện tử Chính phủ (vanban.chinhphu.vn): *Quyết định số 1426/QĐ-TTg về việc công nhận bảo vật quốc gia*
- Bảo tàng Lịch sử Quốc gia: *The Dao Thinh jar (LSb.32967)*
- Bảo tàng Lịch sử Quốc gia: *National Treasures: The Đào Thịnh Jar*
- Bảo tàng Lịch sử Quốc gia: *National treasure: Dao Thinh bronze jar (PGS. Trịnh Sinh)*
- VnExpress: *Bảo vật Quốc gia độc đáo*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-KN-0005',
   (SELECT id FROM zones WHERE code = 'KN'),
   'Tượng đồng hai người cõng nhau thổi khèn',
   'Văn hóa Đông Sơn, khoảng thế kỷ 3–2 TCN (cách nay khoảng 2.500–2.000 năm)',
   'Đồng',
   'Cao 8,5 cm, rộng 9,5 cm, dày 9,5 cm',
   'Xã Lạch Trường, huyện Hoằng Hóa, tỉnh Thanh Hóa; nhà khảo cổ Thụy Điển Olov Janse tìm thấy khi khai quật một ngôi mộ gạch, đưa về bảo tàng năm 1935',
   '',
   'Bản gốc: Bảo tàng Lịch sử Quốc gia, Hà Nội (số hiệu LSb.1219)',
   'Tượng tròn đúc liền một khối bằng khuôn đất, không ghép từ nhiều phần. Người cõng đứng, một chân nhấc cao như đang nhún nhảy, hai tay ôm chặt người ngồi trên lưng; vạt khố dài chạm đất tạo thành điểm tựa thứ ba giúp tượng đứng vững. Người ngồi trên lưng hai tay cầm khèn, chăm chú thổi. Cả hai búi tóc tròn, đeo khuyên tai lớn, quấn khăn; mắt, mũi, miệng được thể hiện rõ. Tượng có thể từng được gắn trên nắp hoặc cán một đồ vật; đến nay chưa tìm thấy tượng thứ hai cùng loại.

Bảo vật quốc gia: Quyết định số 1426/QĐ-TTg ngày 01/10/2012 của Thủ tướng Chính phủ (đợt 1).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Pho tượng đồng nhỏ chỉ cao 8,5 cm nhưng sống động bậc nhất của người Đông Sơn: một người cõng bạn nhún nhảy, người trên lưng say sưa thổi khèn.',
   '## Tượng hai người cõng nhau thổi khèn – điệu múa đúc bằng đồng

Đứng trước tủ kính, nhiều khách tham quan bất ngờ vì pho tượng **chỉ cao 8,5 cm**, vừa lọt lòng bàn tay. Vậy mà đây là một trong bốn hiện vật Đông Sơn đầu tiên được công nhận Bảo vật quốc gia, ngang hàng với những chiếc trống đồng lớn nhất.

### Một khoảnh khắc vui chơi

Tượng thể hiện hai người đàn ông. Người bên dưới cõng bạn trên lưng, hai tay ôm chặt, **một chân nhấc lên** như đang nhún theo nhịp nhạc. Người ngồi trên lưng cầm cây khèn và chăm chú thổi. Cả hai búi tóc tròn, đeo khuyên tai to, quấn khăn và đóng khố; nét mắt, mũi, miệng được đúc rõ ràng.

Đa số tượng người và thú thời Đông Sơn ở tư thế đứng yên. Pho tượng này thì khác: nó bắt được một khoảnh khắc chuyển động, như một bức ảnh chụp nhanh về ngày hội của người Việt cổ.

### Bí quyết của người thợ đúc

Nhìn kỹ sẽ thấy **vạt khố của người cõng buông dài chạm đất**. Đó không chỉ là chi tiết trang phục mà còn là "chân thứ ba" giúp pho tượng đứng vững. Cả tượng được đúc liền một khối trong khuôn đất, không ghép mảnh. Để kim loại nóng chảy chảy được vào những chi tiết nhỏ như ngón tay, khuyên tai, người thợ phải làm khuôn rất tinh.

### Cây khèn kể chuyện gì?

Khèn là nhạc cụ quen thuộc thời Đông Sơn, xuất hiện cả trên trống đồng, rìu và muôi đồng. Cùng với trống, chuông và các chuỗi lục lạc đeo ở tay chân khi nhảy múa, khèn cho thấy âm nhạc và múa hát giữ vị trí quan trọng trong các dịp lễ, Tết, cưới hỏi, mừng mùa. Ngày nay khèn vẫn là nhạc cụ của nhiều dân tộc như Mông, Ba Na, Ê Đê.

### Bản gốc đang ở đâu?

Tượng được nhà khảo cổ Thụy Điển Olov Janse tìm thấy khi khai quật một ngôi mộ ở xã Lạch Trường (Hoằng Hóa, Thanh Hóa) và được đưa về bảo tàng năm 1935. Bản gốc hiện trưng bày tại **Bảo tàng Lịch sử Quốc gia**, Hà Nội, số hiệu LSb.1219. Tượng được công nhận **Bảo vật quốc gia** theo Quyết định số 1426/QĐ-TTg ngày 01/10/2012 của Thủ tướng Chính phủ.

### Nguồn tham khảo

- Cổng Thông tin điện tử Chính phủ (vanban.chinhphu.vn): *Quyết định số 1426/QĐ-TTg về việc công nhận bảo vật quốc gia*
- Bảo tàng Lịch sử Quốc gia: *Statue of a panpipe-playing couple piggybacking (LSb.1219)*
- Bảo tàng Lịch sử Quốc gia: *Statue of a Pan pipe-playing Couple Piggybacking*
- Bảo tàng Lịch sử Quốc gia: *National treasure: Statue of two men, one of them plays pipe sitting on the back of other (PGS. Trịnh Sinh)*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-KN-0006',
   (SELECT id FROM zones WHERE code = 'KN'),
   'Bộ sưu tập trang sức vàng Lai Nghi',
   'Văn hóa Sa Huỳnh, từ thế kỷ 3 TCN đến giữa thế kỷ 1',
   'Vàng',
   '108 hiện vật: 4 khuyên tai vàng và 104 hạt chuỗi vàng; nguồn đã đọc không ghi kích thước',
   'Khu mộ táng (mộ chum) Lai Nghi, phường Điện Nam Đông, thị xã Điện Bàn, tỉnh Quảng Nam; di tích phát hiện năm 2000, khai quật năm 2002–2004',
   '108 hiện vật còn nguyên vẹn (Báo Văn hóa, VietNamNet)',
   'Bản gốc: Bảo tàng Quảng Nam',
   'Sưu tập gồm 4 khuyên tai và 104 hạt chuỗi bằng vàng, chôn theo người chết trong các mộ chum của văn hóa Sa Huỳnh ở Lai Nghi. Bốn khuyên tai có dáng và kích thước gần giống nhau, tiết diện tròn, làm từ sợi vàng, toàn thân có ren xoắn, có khe hở ở thân; quan sát kỹ thấy ba chiếc có gờ nổi rõ hơn chiếc thứ tư, trên vài gờ có dấu vết khắc. Hạt chuỗi có dáng hai hình nón cụt úp vào nhau, giữa thân thành gờ, hai đầu phẳng, có lỗ xuyên dọc; có thể được làm rỗng ruột bằng cách dập khuôn. Các nhà khảo cổ Việt Nam và Đức cho rằng bốn chiếc được làm bằng hai kỹ thuật khác nhau, thuộc hai truyền thống chế tác: kiểu làm tại chỗ đã mô phỏng kiểu khuyên tai nhập từ bên ngoài. Đây là những khuyên tai vàng đầu tiên tìm thấy trong văn hóa Sa Huỳnh ở Việt Nam, và Lai Nghi là nơi cho số hạt chuỗi vàng nhiều nhất trong các di tích Sa Huỳnh từng biết.

Bảo vật quốc gia: Quyết định số 1712/QĐ-TTg ngày 31/12/2024 của Thủ tướng Chính phủ (đợt 13).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   '108 món trang sức vàng chôn trong mộ chum Sa Huỳnh ở Lai Nghi (Quảng Nam), gồm những khuyên tai vàng đầu tiên từng tìm thấy của văn hóa này.',
   '## Trang sức vàng Lai Nghi – ánh vàng của cư dân Sa Huỳnh

Cùng thời với người Đông Sơn ở miền Bắc, dải đất miền Trung là quê hương của **văn hóa Sa Huỳnh**. Người Sa Huỳnh có tục chôn người chết trong những chiếc **chum gốm lớn**. Trong các mộ chum ấy, họ đặt theo đồ dùng và đồ trang sức quý. Bộ sưu tập vàng ở Lai Nghi là một trong những phát hiện đẹp nhất về nền văn hóa này.

### Khu mộ chum Lai Nghi

Khu mộ táng Lai Nghi nằm ở thị xã Điện Bàn, tỉnh Quảng Nam, được phát hiện năm 2000. Từ năm 2002 đến 2004, Bảo tàng Quảng Nam cùng các nhà khảo cổ của Trường Đại học Khoa học Xã hội và Nhân văn (Đại học Quốc gia Hà Nội) và Viện Khảo cổ học quốc gia Đức đã khai quật nơi này. Giới chuyên môn đánh giá mỗi chum ở Lai Nghi chứa nhiều đồ chôn theo hơn bất kỳ địa điểm Sa Huỳnh nào khác ở Việt Nam.

### Có gì trong bộ sưu tập?

Bộ sưu tập gồm **108 hiện vật bằng vàng**:

- **4 chiếc khuyên tai** hình vòng, thân xoắn như sợi dây, có khe hở để đeo vào tai;
- **104 hạt chuỗi** nhỏ, mỗi hạt như hai chiếc nón cụt úp vào nhau, có lỗ xuyên để xâu dây.

Điều đặc biệt là trước Lai Nghi, các nhà khảo cổ **chưa từng tìm được khuyên tai vàng** nào của văn hóa Sa Huỳnh ở Việt Nam. Nhìn qua, bốn chiếc khuyên tai gần như giống hệt nhau; nhưng nghiên cứu kỹ cho thấy chúng được làm bằng hai cách khác nhau. Có lẽ người thợ Sa Huỳnh đã nhận được những chiếc khuyên tai từ nơi khác qua trao đổi buôn bán, rồi tự làm theo mẫu đó.

### Một nền văn hóa mở

Vì vậy, những món trang sức nhỏ bé này kể một câu chuyện lớn: cư dân Sa Huỳnh không sống khép kín mà giao lưu rộng với các nền văn hóa trong khu vực và xa hơn nữa. Vàng cũng cho thấy trong xã hội đã có người giàu, người có địa vị, được chôn cất cùng của cải quý. Cùng với văn hóa Đông Sơn ở phía Bắc và văn hóa Đồng Nai ở phía Nam, Sa Huỳnh là một trong ba nền văn hóa lớn góp phần làm nên văn hóa Việt Nam đa dạng ngày nay.

### Bản gốc đang ở đâu?

Bộ sưu tập trang sức vàng Lai Nghi được lưu giữ tại **Bảo tàng Quảng Nam**. Ngày 31/12/2024, bộ sưu tập được công nhận **Bảo vật quốc gia** theo Quyết định số 1712/QĐ-TTg (đợt 13). Cùng đợt này, hai hạt chuỗi mã não hình chim nước và hình hổ cũng tìm thấy ở Lai Nghi được công nhận là một Bảo vật quốc gia riêng.

### Nguồn tham khảo

- CaseLaw Việt Nam (bản văn bản quyết định): *Quyết định số 1712/QĐ-TTg ngày 31/12/2024 công nhận bảo vật quốc gia (đợt 13)*
- Báo Đầu tư: *Công nhận thêm 33 bảo vật quốc gia*
- VietNamNet: *Bí ẩn bộ sưu tập trang sức vàng ngàn năm trong mộ táng*
- VietNamNet (bản tiếng Anh): *Dong Son bronze artifacts and Sa Huynh gold jewelry earn national acclaim*
- Báo Luật sư Việt Nam: *Công nhận 33 bảo vật quốc gia*
- Báo Văn hóa: *Đề nghị công nhận bảo vật quốc gia hiện vật bộ trang sức văn hóa Sa Huỳnh*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-KN-0007',
   (SELECT id FROM zones WHERE code = 'KN'),
   'Sưu tập khuôn đúc Cổ Loa',
   'Văn hóa Đông Sơn, giai đoạn Cổ Loa, khoảng thế kỷ 3–2 TCN (cách nay khoảng 2.300–2.200 năm), thời An Dương Vương và nước Âu Lạc',
   'Đá sa thạch',
   'Sưu tập 11 khuôn, gồm loại hai mang và chủ yếu là loại ba mang; nguồn đã đọc không ghi kích thước từng khuôn',
   'Khu vực đền Thượng (góc tây nam thành Nội), Khu di tích quốc gia đặc biệt Cổ Loa, huyện Đông Anh, Hà Nội; khai quật trong các năm 2004–2007',
   '',
   'Bản gốc: Khu di tích Cổ Loa (Trung tâm Bảo tồn Di sản Thăng Long – Hà Nội), xã Cổ Loa, huyện Đông Anh, Hà Nội',
   'Sưu tập gồm 11 khuôn đúc bằng đá sa thạch, phần lớn là khuôn ba mang: ba mang ghép lại thành một khối trụ đứng, lòng khuôn ở giữa là hình mũi tên, mỗi mang tạo nên một cạnh nên sản phẩm là mũi tên ba cạnh có mặt cắt hình tam giác – đúng loại mũi tên đặc trưng gọi là ''mũi tên đồng Cổ Loa''. Khuôn được tìm thấy trong địa tầng ổn định, cùng với dấu tích nhiều lò đúc (hố đất bị nung đỏ, đường dẫn gió, than tro), mảnh nồi nấu đồng, xỉ đồng, mang khuôn vỡ, phác vật và đá nguyên liệu làm khuôn. Tổ hợp di tích này cho thấy ngay trong thành Nội Cổ Loa từng có một xưởng đúc vũ khí quy mô lớn do nhà nước quản lý.

Bảo vật quốc gia: Quyết định số 2283/QĐ-TTg ngày 31/12/2020 của Thủ tướng Chính phủ (đợt 9).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Những khuôn đá dùng đúc mũi tên đồng ba cạnh, tìm thấy cạnh dấu tích lò đúc ở đền Thượng – bằng chứng vật chất cho xưởng vũ khí của An Dương Vương tại Cổ Loa.',
   '## Khuôn đúc mũi tên Cổ Loa – từ truyền thuyết nỏ thần đến bằng chứng khảo cổ

Ai cũng nhớ truyền thuyết **An Dương Vương và nỏ thần**: tướng Cao Lỗ chế được chiếc nỏ có sức mạnh kỳ diệu, giúp nước Âu Lạc giữ thành Cổ Loa. Câu chuyện nghe như cổ tích, nhưng khảo cổ học đã tìm được những dấu vết rất thật đằng sau nó. Một trong số đó là **sưu tập khuôn đúc mũi tên đồng** tìm thấy ngay trong thành Cổ Loa.

### Kho mũi tên ở Cầu Vực

Tháng 6/1959, công nhân làm đường qua khu Cầu Vực (Cổ Loa) đào trúng một hố chứa **khoảng 93 kg mũi tên đồng**, ước gần một vạn chiếc. Phần lớn mũi tên còn nguyên dấu vết vừa ra khuôn, chưa được mài giũa. Các nhà khảo cổ cho rằng đây là kho mũi tên mới đúc, được chôn giấu khi có biến cố. Nhưng một câu hỏi vẫn còn: những mũi tên ấy có thật sự được làm tại Cổ Loa không?

### Câu trả lời dưới nền đền Thượng

Từ năm 2004 đến 2007, các đợt khai quật ở khu vực đền Thượng – góc tây nam thành Nội, gần nơi đặt cung điện xưa – đã làm lộ ra **dấu tích nhiều lò đúc**: những hố đất bị nung đỏ như gạch, đường dẫn gió, lớp than tro dày. Quanh các lò là hàng trăm mang khuôn bằng đá, mảnh nồi nấu đồng, xỉ đồng và cả những tảng đá còn đang chế dở thành khuôn.

### Khuôn ba mang hoạt động thế nào?

Mỗi khuôn gồm **ba mảnh đá** (gọi là mang) ghép lại thành một khối trụ. Ở giữa là lòng khuôn hình mũi tên. Mỗi mang tạo một cạnh, nên khi rót đồng nóng chảy vào, ta thu được mũi tên **ba cạnh**, giống hệt loại mũi tên ở Cầu Vực. Thời ấy, mũi tên đồng là loại vũ khí tân tiến và lợi hại.

Vì vậy giới nghiên cứu xem xưởng đúc ở đền Thượng là một "quan xưởng" do nhà nước Âu Lạc tổ chức, và việc đặt nó sát cung điện cho thấy chế tạo mũi tên từng là bí mật quân sự quan trọng.

### Bản gốc đang ở đâu?

Sưu tập gồm 11 khuôn đá sa thạch, hiện được lưu giữ tại **Khu di tích Cổ Loa**, xã Cổ Loa, huyện Đông Anh, Hà Nội. Sưu tập được công nhận **Bảo vật quốc gia** theo Quyết định số 2283/QĐ-TTg ngày 31/12/2020 của Thủ tướng Chính phủ. Khi đến Cổ Loa, bạn có thể kết hợp thăm đền Thượng, nơi các khuôn được tìm thấy, và những vòng thành đất còn lại của kinh đô Âu Lạc.

### Nguồn tham khảo

- Cục Di sản văn hóa (dsvh.gov.vn): *Danh sách Bảo vật quốc gia*
- Báo Nhân Dân (special.nhandan.vn): *Những bảo vật quốc gia của Hà Nội*
- Báo Nhân Dân: *Mũi tên đồng Cổ Loa: Từ huyền thoại đến lịch sử*
- Thời báo Tài chính Việt Nam: *Công nhận thêm 24 bảo vật quốc gia*
- VietnamPlus (TTXVN): *Co Loa arrowhead mould collection recognised as national treasure*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now());
UPDATE zones SET next_seq = 7 WHERE code = 'KN';

-- ===== GT – Giao thoa =====
UPDATE zones SET description = 'Năm 179 TCN, Triệu Đà đánh chiếm Âu Lạc, mở đầu hơn một nghìn năm phương Bắc đô hộ, thường gọi là thời Bắc thuộc. Các triều Hán, Ngô, Tấn, Nam triều, Tùy, Đường lần lượt đặt quận, châu, cử quan lại cai trị và thu cống nạp, ngày càng siết chặt bộ máy, có lúc với luật lệ rất hà khắc. Thế nhưng người Việt không bị đồng hóa: làng xóm, tiếng nói và phong tục vẫn được giữ, và tinh thần quật khởi chưa bao giờ tắt.

Ngọn lửa ấy bùng lên qua nhiều cuộc khởi nghĩa. Hai Bà Trưng nổi dậy chống nhà Đông Hán năm 40 và giữ được quyền tự chủ đến năm 43. Năm 248, Bà Triệu cùng anh là Triệu Quốc Đạt khởi binh ở quận Cửu Chân chống quân Ngô. Năm 542, Lý Bí đánh đuổi quân Lương, rồi dựng nước Vạn Xuân. Đầu thế kỷ 8, Mai Thúc Loan phất cờ ở Hoan Châu, xưng Mai Hắc Đế; năm 791, Phùng Hưng ở Đường Lâm vây đánh thành Tống Bình, vào phủ Đô hộ coi việc nước, được dân tôn là Bố Cái Đại Vương. Năm 905, nhân nhà Đường suy yếu, Khúc Thừa Dụ chiếm phủ Tống Bình, tự xưng Tiết độ sứ, đặt nền tự chủ. Đến năm 938, chiến thắng Bạch Đằng của Ngô Quyền chấm dứt hẳn thời kỳ này.

Cũng trong mười thế kỷ ấy, dải đất Việt Nam ngày nay là nơi các dòng văn hóa gặp nhau. Ở phía Bắc, kiểu mộ gạch, chữ Hán và đạo Phật từ phương Bắc, từ Ấn Độ đến hòa với nền đúc đồng bản địa hậu Đông Sơn; vùng Luy Lâu (Bắc Ninh) trở thành trung tâm Phật giáo sớm. Ở miền Trung, các tiểu quốc dùng chữ Phạn rồi hợp thành vương quốc Champa, xây thánh địa Mỹ Sơn và Phật viện Đồng Dương. Ở đồng bằng sông Cửu Long, vương quốc Phù Nam với văn hóa Óc Eo buôn bán bằng đường biển, thờ thần Vishnu và tạc tượng Phật.

Khu Giao thoa giới thiệu những hiện vật có thật cho thấy cả hai mặt đó: cây đèn đồng Lạch Trường, tấm bia năm 601, quả chuông năm 798 ở phía Bắc; bia Võ Cạnh, tượng Phật Đồng Dương, đài thờ Mỹ Sơn E1 của Champa; tượng Vishnu và tượng Phật gỗ Lợi Mỹ của Óc Eo. Chúng cho thấy người xưa vừa bền bỉ giữ gìn bản sắc, vừa biết tiếp nhận cái mới để làm giàu văn hóa của mình, chuẩn bị cho kỷ nguyên độc lập sau năm 938.'
  WHERE code = 'GT';

INSERT INTO artifacts (code, zone_id, name, dating, material, dimensions, discovery_place,
  conservation_status, storage_location, expert_description, status, created_by, summary,
  public_description, editor_id, submitted_at, published_at) VALUES
  ('DCSV-GT-0001',
   (SELECT id FROM zones WHERE code = 'GT'),
   'Cây đèn đồng hình người quỳ (Lạch Trường)',
   'Khoảng 2.000–1.700 năm cách ngày nay (những thế kỷ đầu Công nguyên, giai đoạn Hậu Đông Sơn)',
   'Đồng',
   'Cao 40 cm, dài 30 cm, rộng 27 cm; nặng khoảng 1,9 kg',
   'Mộ gạch ở Lạch Trường, huyện Hoằng Hóa, tỉnh Thanh Hóa; do Olov Janse khai quật (1934–1935), chuyển về bảo tàng năm 1935',
   'Bảo quản trong phòng riêng, chỉ đưa ra trong các đợt trưng bày chuyên đề (theo VnExpress); bảo tàng có bản ảnh 3D trên website.',
   'Bản gốc: Bảo tàng Lịch sử Quốc gia, Hà Nội',
   'Đèn đúc liền thành tượng một người đàn ông cởi trần, đóng khố, quỳ gối, hai tay nâng đĩa đèn trước ngực. Từ hai vai và sau lưng vươn ra ba nhánh cong hình chữ S, mỗi nhánh đỡ một đĩa đèn và mang một hình người nhỏ; trên đùi và phía sau còn bốn nhạc công nhỏ cũng quỳ, hai người thổi sáo. Tượng có tóc cuộn xoắn, đầu đội vành khăn hoặc vương miện, mắt to, mũi cao, tai đeo khuyên lớn, cổ tay đeo vòng, vai và bụng trang trí chuỗi hoa sen. Những nét nhân chủng và trang sức này khiến giới nghiên cứu nghĩ đến ảnh hưởng Ấn Độ, bên cạnh yếu tố Hán, trên nền kỹ thuật đúc đồng bản địa Hậu Đông Sơn. Đây là cây đèn hình người lớn nhất trong số ít đèn cùng loại còn biết đến, là ví dụ tiêu biểu cho nghệ thuật đúc tượng tròn thời kỳ này.

Bảo vật quốc gia: Quyết định số 1426/QĐ-TTg ngày 01/10/2012 (đợt 1).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Cây đèn đồng tạc người quỳ đỡ ba nhánh đèn, tìm trong mộ gạch Lạch Trường (Thanh Hóa), mang dấu ấn giao lưu Hán – Ấn trên nền Hậu Đông Sơn.',
   '## Cây đèn đồng hình người quỳ

Hãy hình dung một ngọn đèn dầu được thắp lên trong căn mộ gạch cách đây gần hai nghìn năm. Người thợ đúc đã không làm một cái đèn bình thường, mà biến nó thành **một pho tượng nhỏ**: một người đàn ông quỳ gối, hai tay dâng đĩa đèn, trên vai và lưng lại mọc ra thêm ba nhánh đèn uốn cong như cành cây.

### Một ngọn đèn kể chuyện

Nhìn kỹ, khách sẽ thấy rất nhiều chi tiết thú vị:

- Người đàn ông có **tóc xoăn, mắt to, mũi cao**, tai đeo khuyên lớn, cổ tay đeo vòng, trông không giống người Việt cổ trên trống đồng.
- Ba nhánh chữ S trên vai và lưng, mỗi nhánh đỡ một đĩa đèn và có một hình người tí hon.
- Trên đùi và sau lưng tượng còn có **bốn nhạc công** đang quỳ, hai người thổi sáo, như thể cả một dàn nhạc đang biểu diễn quanh ngọn lửa.

### Bí ẩn về người quỳ

Người tìm ra cây đèn là nhà khảo cổ Thụy Điển **Olov Janse**, khi đào các mộ gạch ở vùng cửa biển Lạch Trường (Hoằng Hóa, Thanh Hóa) giữa thập niên 1930. Từ đó đến nay, các nhà nghiên cứu vẫn tranh luận: người quỳ là một vị thần, một quý tộc, hay một người hầu đến từ phương xa? Có người thấy bóng dáng nghệ thuật Ấn Độ, có người nghĩ đến ảnh hưởng phương Tây, có người cho rằng đây là sản phẩm của người Việt cổ sau thời Đông Sơn.

Dù câu trả lời là gì, cây đèn cho thấy một điều rõ ràng: vào những thế kỷ đầu Công nguyên, vùng ven biển Thanh Hóa là nơi **các dòng văn hóa gặp nhau**. Kỹ thuật đúc đồng bản địa kết hợp với kiểu mộ gạch phương Bắc và những hình mẫu từ Ấn Độ đến theo đường biển. Đó chính là tinh thần của khu *Giao thoa*.

### Vì sao là Bảo vật quốc gia?

Đây là cây đèn hình người lớn nhất trong số rất ít đèn cùng loại còn được biết đến, cao khoảng 40 cm. Nó được công nhận Bảo vật quốc gia ngay trong **đợt đầu tiên năm 2012**, cùng với trống đồng Ngọc Lũ và nhiều hiện vật nổi tiếng khác.

### Bản gốc đang ở đâu?

Bản gốc thuộc sưu tập của **Bảo tàng Lịch sử Quốc gia** tại Hà Nội. Vì quá quý, hiện vật thường được bảo quản riêng và chỉ xuất hiện trong một số đợt trưng bày chuyên đề. Những gì khách thấy tại DCSV là phần giới thiệu và hình ảnh, không phải hiện vật thật.

### Nguồn tham khảo

- Cục Di sản văn hóa (dsvh.gov.vn): *Cây đèn đồng hình người quỳ*
- Cục Di sản văn hóa (dsvh.gov.vn): *Danh sách Bảo vật quốc gia*
- LuatVietnam (bản dịch văn bản): *Decision No. 1426/QD-TTg dated October 01, 2012 on recognization of national precious objects*
- Bảo tàng Lịch sử Quốc gia: *Cây đèn hình người quỳ*
- Bảo tàng Lịch sử Quốc gia: *Bảo vật Quốc gia ở cửa biển Lạch Trường*
- VnExpress: *Cây đèn hình người quỳ - bảo vật từ ngôi mộ cổ*
- Tiền Phong: *Ngắm đèn cổ nghìn tuổi*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-GT-0002',
   (SELECT id FROM zones WHERE code = 'GT'),
   'Bia “Xá lợi tháp minh”',
   'Năm 601 (niên hiệu Nhân Thọ năm thứ nhất nhà Tùy), đầu thế kỷ 7',
   'Đá xám (thân và nắp bia)',
   'Bia 43,5 × 45 × 8,5 cm; nắp đậy dày 4 cm. Đi kèm hộp đá 47 × 44,5 cm, sâu 26 cm và phiến đá lót dài 98 cm',
   'Sau chùa làng Xuân Quan, xã Trí Quả, huyện Thuận Thành (nay phường Trí Quả), tỉnh Bắc Ninh; người dân đào được cuối năm 2004, Bảo tàng Bắc Ninh sưu tầm tháng 8/2012',
   'Mép nắp bị sứt vài mảnh nhỏ khi đào, không ảnh hưởng phần chữ; hiện trưng bày tại Bảo tàng Bắc Ninh.',
   'Bản gốc: Bảo tàng tỉnh Bắc Ninh',
   'Bộ hiện vật gồm ba phần: tấm bia khắc chữ có nắp đậy, một hộp đá có nắp và một phiến đá lót bên dưới, nằm ở độ sâu hơn 2 m. Thân bia gần vuông, mài nhẵn các cạnh; nắp có gờ nổi ở mặt dưới để úp khít vào phần chữ, mặt trên vát chéo. Mặt bia khắc 133 chữ Hán trong 13 dòng, mở đầu bằng bốn chữ “Xá lợi minh tháp”, dòng thứ hai ghi ngày 15 tháng 10 năm Tân Dậu, niên hiệu Nhân Thọ thứ nhất của nhà Tùy, tức năm 601. Văn bia chép việc Tùy Văn Đế sai dựng tháp đặt xá lợi Phật tại chùa Thiền Chúng, huyện Long Biên, Giao Châu, khớp với ghi chép trong Thiền uyển tập anh. Hộp đá còn chút tạp chất màu đen, được đoán là tro cốt. Đây được xem là văn bia có niên đại sớm nhất hiện biết ở Việt Nam.

Bảo vật quốc gia: Quyết định số 2599/QĐ-TTg ngày 30/12/2013 (đợt 2).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Tấm bia đá năm 601 ghi việc dựng tháp đặt xá lợi Phật ở chùa Thiền Chúng, Giao Châu; được coi là văn bia cổ nhất hiện biết ở Việt Nam.',
   '## Bia “Xá lợi tháp minh”: văn bia cổ nhất Việt Nam

Cuối năm 2004, một người dân ở làng Xuân Quan (Thuận Thành, Bắc Ninh) dùng máy xúc đất làm gạch phía sau chùa làng. Ở độ sâu hơn hai mét, gầu xúc chạm vào mấy phiến đá vuông úp khít vào nhau. Không ai ngờ rằng bên trong là **dòng chữ đã nằm im dưới đất hơn 1.400 năm**.

### Một hộp thư gửi từ năm 601

Bộ hiện vật gồm ba phần: một tấm bia nhỏ có nắp đậy, một hộp đá có nắp và một phiến đá lót bên dưới. Tấm bia chỉ rộng chừng 45 cm, nhỏ hơn một chiếc bàn học, nhưng mặt bia khắc tới **133 chữ Hán** chia thành 13 dòng.

Dòng đầu ghi bốn chữ *Xá lợi minh tháp*. Dòng thứ hai cho biết ngày tháng rất cụ thể: năm Tân Dậu, niên hiệu Nhân Thọ thứ nhất của nhà Tùy, tức **năm 601**. Nội dung kể rằng hoàng đế nhà Tùy cho dựng tháp để đặt *xá lợi* (di cốt của Đức Phật) tại chùa Thiền Chúng, thuộc huyện Long Biên, vùng Giao Châu xưa.

### Vì sao tấm bia nhỏ lại quan trọng?

- Đây là **văn bia có niên đại sớm nhất** được biết đến ở Việt Nam cho đến nay.
- Nó xác nhận địa danh **Long Biên** và ngôi chùa Thiền Chúng từng có thật thời Bắc thuộc, đúng như sách *Thiền uyển tập anh* chép lại.
- Nó cho thấy vùng **Luy Lâu – Dâu** ở Bắc Ninh là một trung tâm Phật giáo lớn từ rất sớm, nơi đạo Phật từ Ấn Độ và Trung Hoa gặp gỡ rồi bén rễ trong làng quê Việt.

Tấm bia ra đời vào lúc nước Vạn Xuân do nhà Tiền Lý dựng lên đang ở những năm cuối, ngay trước khi quân Tùy kéo sang. Vì thế, nó cũng là tư liệu hiếm để hiểu chuyện chính trị và ngoại giao giữa Giao Châu với phương Bắc thời ấy.

### Bản gốc đang ở đâu?

Bia được **Bảo tàng tỉnh Bắc Ninh** đưa về lưu giữ từ tháng 8 năm 2012 và hiện được trưng bày tại đây. Năm 2013, bia được công nhận **Bảo vật quốc gia** (đợt 2). Tại DCSV, khách xem phần giới thiệu và hình ảnh; muốn tận mắt thấy những nét chữ năm 601, hãy ghé Bảo tàng Bắc Ninh.

### Nguồn tham khảo

- Báo Bắc Ninh (cơ quan báo chí của tỉnh): *Bia đá “Xá lợi tháp minh”*
- Nhân Dân: *Phát hiện cổ vật bằng đá từ năm 601 tại Thuận Thành, Bắc Ninh*
- Cục Di sản văn hóa (dsvh.gov.vn): *Danh sách Bảo vật quốc gia*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-GT-0003',
   (SELECT id FROM zones WHERE code = 'GT'),
   'Chuông Thanh Mai',
   'Năm 798 (niên hiệu Trinh Nguyên thứ 14 nhà Đường), cuối thế kỷ 8',
   'Đồng',
   'Cao 60 cm, đường kính miệng 36,5 cm, nặng 35,5 kg',
   'Khu Bãi Rồng, xóm Phú An, thôn My Dương, xã Thanh Mai, huyện Thanh Oai (Hà Tây cũ, nay thuộc Hà Nội); người dân phát hiện năm 1986 ở độ sâu khoảng 3,5 m',
   'Còn tương đối nguyên vẹn khi phát hiện, chữ khắc rõ nét; đang trưng bày tại Bảo tàng Hà Nội. Bảo tàng Lịch sử Quốc gia trưng bày một phiên bản.',
   'Bản gốc: Bảo tàng Hà Nội',
   'Chuông dáng hình trụ, miệng thẳng không loe, đúc bằng khuôn hai mang. Quai là đôi rồng quay lưng vào nhau, thân trơn không vảy, miệng tì xuống đỉnh chuông; đỉnh hình chỏm cầu viền cánh sen, trang trí mây xoắn xen hình đồng tiền. Thân chia bốn khoang bằng ba gờ nổi, mỗi khoang hai ô (trên hình thang, dưới hình chữ nhật); hai núm gõ hình tròn đặt trên nền cánh sen. Tám ô khắc tổng cộng 1.530 chữ Hán, cho biết chuông do Hội Tùy Hỉ đúc năm Mậu Dần, niên hiệu Trinh Nguyên 14, kèm danh sách người công đức, nhiều chức quan và địa danh hành chính thời Đường ở An Nam. Dòng chữ ghi chuông nặng “90 cân Nam”, giúp suy ra đơn vị khối lượng thời đó. Đây là quả chuông đồng có niên đại sớm nhất hiện biết ở Việt Nam.

Bảo vật quốc gia: Quyết định số 53/QĐ-TTg ngày 14/01/2015 (đợt 3).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Quả chuông đồng đúc năm 798 thời thuộc Đường, khắc 1.530 chữ Hán, là chuông cổ nhất hiện biết ở Việt Nam; phát hiện năm 1986 ở Thanh Oai, Hà Nội.',
   '## Chuông Thanh Mai: tiếng chuông từ năm 798

Năm 1986, một người dân đang làm đồng ở xã Thanh Mai (huyện Thanh Oai, nay thuộc Hà Nội) đào trúng một vật bằng đồng nằm nghiêng sâu dưới đất khoảng 3,5 mét. Đó là một quả chuông nhỏ, cao chừng 60 cm, gần như còn nguyên vẹn. Khi đọc được chữ trên thân, các nhà nghiên cứu nhận ra đây là **quả chuông đồng cổ nhất từng tìm thấy ở Việt Nam**.

### Một quả chuông "biết nói"

Điều quý nhất của chuông Thanh Mai là **1.530 chữ Hán** khắc trong tám ô trên thân. Nhờ chúng, ta biết:

- Chuông được đúc năm Mậu Dần, niên hiệu *Trinh Nguyên* thứ 14 của nhà Đường, tức **năm 798**.
- Người đứng ra đúc là **Hội Tùy Hỉ**, một hội của những người theo đạo Phật thời ấy.
- Danh sách người góp công có cả nhiều quan chức, kèm theo tên các huyện, châu, phủ thời Đường ở vùng đất nay là Việt Nam.
- Chuông nặng "90 cân Nam". Đem so với khối lượng thật, các nhà nghiên cứu lần đầu biết được đơn vị đo khối lượng mà người Việt dùng hơn một nghìn năm trước.

### Dáng vẻ giản dị mà tinh tế

Quai chuông là **hai con rồng quay lưng vào nhau**, thân trơn, chưa có vảy như rồng các đời sau. Đỉnh chuông viền cánh sen, điểm hoa văn mây và hình đồng tiền. Miệng chuông thẳng, không loe. Những nét ấy về sau còn gặp lại, cầu kỳ hơn, trên chuông thời Trần như chuông Vân Bản.

### Vì sao chuông này đặc biệt?

Thế kỷ 8 là thời nước ta còn bị nhà Đường cai trị, và cũng là thế kỷ của những cuộc nổi dậy lớn do **Mai Thúc Loan** rồi **Phùng Hưng** lãnh đạo. Trong hoàn cảnh ấy, quả chuông cho thấy đạo Phật đã gắn bó sâu với đời sống người dân, và người Việt vẫn giữ những cách đo đếm, cách gọi riêng của mình. Đây là *chứng cứ bằng đồng* hiếm hoi về xã hội thời Bắc thuộc.

### Bản gốc đang ở đâu?

Chuông từng được giữ ở Bảo tàng Hà Tây, rồi từ năm 2010 chuyển về **Bảo tàng Hà Nội** (đường Phạm Hùng), nơi đang trưng bày bản gốc. Năm 2015, chuông được công nhận **Bảo vật quốc gia**. Bảo tàng Lịch sử Quốc gia có trưng bày một phiên bản để khách tham khảo.

### Nguồn tham khảo

- Cục Di sản văn hóa (dsvh.gov.vn): *Danh sách Bảo vật quốc gia*
- Hànộimới: *Trưng bày 4 nhóm bảo vật quốc gia tại Bảo tàng Hà Nội*
- Hànộimới (Nhịp sống Hà Nội): *Độc đáo chuông Thanh Mai*
- Báo Pháp luật Việt Nam: *Bức tranh lịch sử trên thân chuông đồng bảo vật Việt Nam*
- Giác Ngộ: *Chuông cổ ''hé mở'' lịch sử VN 1.300 năm trước*
- Báo Đầu tư: *Chính thức công nhận 12 bảo vật quốc gia*
- VnExpress: *12 bảo vật quốc gia mới*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-GT-0004',
   (SELECT id FROM zones WHERE code = 'GT'),
   'Bia Võ Cạnh',
   'Thế kỷ 2–3, văn hóa Champa (giai đoạn sớm)',
   'Đá sa thạch',
   'Cao 270 cm, dày 110 cm × 80 cm (theo hồ sơ Cục Di sản văn hóa)',
   'Gần một tháp gạch ở làng Võ Cạnh (nay thuộc xã Vĩnh Trung, Nha Trang), tỉnh Khánh Hòa; được Aymonier dập thác bản năm 1885, Viện Viễn Đông Bác Cổ đưa về năm 1910',
   'Bia bị mòn nhiều, chữ khó đọc, có vết sứt nhỏ; năm dòng đầu gần như đã mất.',
   'Bản gốc: Bảo tàng Lịch sử Quốc gia, Hà Nội (số đăng ký LSb.32864)',
   'Bia là một khối đá hình trụ đứng, khắc chữ Phạn (Sanskrit) cổ, mỗi dòng chạy liền từ mặt này sang mặt khác. Văn bia có khoảng 15 dòng, phần khắc chữ cao chừng 1,4 m, năm dòng đầu đã mòn. Nội dung nhắc tới Sri Mara, người được cho là lập ra vương triều đầu tiên của tiểu quốc phía Nam (vùng Panduranga, Phan Rang), cùng hậu duệ của ông, và đề cao lòng bố thí, khoan dung mang tinh thần Phật giáo. Một phần minh văn viết theo thể thơ vasantatilaka, phần còn lại là văn xuôi; các bản đọc của Bergaigne, Finot và Filliozat (1969) vẫn còn khác nhau. Đây được xem là bia cổ nhất của Champa và là một trong những minh văn tiếng Phạn sớm nhất ở Đông Nam Á, minh chứng cho việc văn minh Ấn Độ và Phật giáo đến vùng ven biển miền Trung từ rất sớm.

Bảo vật quốc gia: Quyết định số 2599/QĐ-TTg ngày 30/12/2013 (đợt 2).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Khối bia đá khắc chữ Phạn, thế kỷ 2–3, tìm ở Võ Cạnh (Nha Trang): bia cổ nhất của Champa, dấu vết sớm của văn minh Ấn Độ ở Đông Nam Á.',
   '## Bia Võ Cạnh: lời nhắn bằng chữ Phạn gần hai nghìn năm tuổi

Trong khi miền Bắc đang trải qua thời Bắc thuộc, ở vùng ven biển Nha Trang ngày nay đã có một nhóm cư dân dựng lên một khối đá lớn và khắc lên đó những dòng chữ **Phạn (Sanskrit)**, thứ chữ đến từ Ấn Độ. Khối đá ấy chính là bia Võ Cạnh, mang tên ngôi làng nơi nó được tìm thấy.

### Một khối đá cao hơn người lớn

Bia là một khối đá hình trụ đứng, cao khoảng **2,7 mét**. Chữ được khắc vòng quanh thân, mỗi dòng chạy liền từ mặt này sang mặt kia. Có khoảng 15 dòng chữ, nhưng gió mưa nhiều thế kỷ đã làm mòn gần hết năm dòng đầu.

### Văn bia nói gì?

Dù chưa đọc được trọn vẹn, các học giả đồng ý ở mấy điểm chính:

- Văn bia nhắc đến **Sri Mara**, người được coi là lập ra vương triều đầu tiên của một tiểu quốc ở phía Nam, vùng Panduranga (Phan Rang ngày nay).
- Lời văn đề cao lòng **bố thí và khoan dung**, mang tinh thần của đạo Phật.
- Một phần được viết bằng thơ theo luật thơ Ấn Độ, phần còn lại là văn xuôi.

Về sau, tiểu quốc phía Nam này cùng tiểu quốc phía Bắc (mà sử Trung Hoa gọi là *Lâm Ấp*, đóng đô ở vùng Trà Kiệu, Quảng Nam) hợp lại thành **vương quốc Champa**.

### Vì sao bia quý?

Bia Võ Cạnh được xem là **tấm bia cổ nhất của Champa** và là một trong những bia chữ Phạn sớm nhất ở cả Đông Nam Á. Nó cho thấy chữ viết, tôn giáo và cách tổ chức vương quyền từ Ấn Độ đã đến dải đất miền Trung từ rất sớm, theo những con thuyền buôn trên biển. Đặt cạnh cây đèn Lạch Trường hay tấm bia Xá lợi tháp minh, bia Võ Cạnh giúp ta thấy rằng trên đất Việt Nam ngày nay, *nhiều nền văn hóa cùng lúc giao thoa*: phương Bắc với chữ Hán, phương Nam với chữ Phạn.

Câu chuyện nghiên cứu bia cũng dài hơn một thế kỷ: nhà nghiên cứu Pháp Aymonier dập bản chữ năm 1885, sau đó Bergaigne, Finot rồi Filliozat lần lượt đưa ra cách đọc, và đến nay vẫn còn những đoạn chưa giải được.

### Bản gốc đang ở đâu?

Bia được Viện Viễn Đông Bác Cổ đưa ra Hà Nội năm 1910. Bản gốc hiện thuộc **Bảo tàng Lịch sử Quốc gia** (Hà Nội) và được công nhận Bảo vật quốc gia năm 2013. Ở Bảo tàng Khánh Hòa, khách sẽ thấy một phiên bản đặt gần cổng vào.

### Nguồn tham khảo

- Cục Di sản văn hóa (dsvh.gov.vn): *Bia Võ Cạnh*
- Cục Di sản văn hóa (dsvh.gov.vn): *Danh sách Bảo vật quốc gia*
- Bảo tàng Lịch sử Quốc gia: *Giới thiệu Bảo vật quốc gia - Bia Võ Cạnh, những ẩn số chưa được giải đáp*
- Bảo tàng Lịch sử Quốc gia: *Bia Võ Cạnh – tấm bia Champa cổ nhất*
- Báo Khánh Hòa: *Cổ vật của Khánh Hòa đang ở đâu?*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-GT-0005',
   (SELECT id FROM zones WHERE code = 'GT'),
   'Tượng thần Vishnu bằng đồng (Óc Eo)',
   'Thế kỷ 3–5, văn hóa Óc Eo',
   'Đồng',
   'Cao 23 cm, rộng 11 cm',
   'Tân Hội, Rạch Giá (tỉnh Kiên Giang cũ, nay thuộc tỉnh An Giang); tìm thấy năm 1936 theo VnExpress',
   'Bông sen ở một tay sau đã mất (theo Bảo tàng Lịch sử TP.HCM).',
   'Bản gốc: Bảo tàng Lịch sử Thành phố Hồ Chí Minh (số đăng ký BTLS.1585)',
   'Tượng đúc đồng, thần đứng thẳng trên bệ, đầu đội mũ hình trụ, thân quấn dhoti dài. Thần có bốn tay mang các biểu tượng quen thuộc: tay sau cầm vỏ ốc (shankha) tượng trưng cho nguồn gốc sự sống và một bông sen (padma, nay đã mất); hai tay trước, một tay cầm quả cầu (bhu) tượng trưng trái đất, tay kia tì lên cây chùy (gada). Bố cục cân đối, tỉ lệ hài hòa dù kích thước nhỏ, thể hiện trình độ đúc đồng điển hình của cư dân Óc Eo. Vishnu là thần bảo tồn trong bộ ba thần chính của Ấn Độ giáo, được cư dân Phù Nam thờ phụng rộng rãi; tượng đã nhiều lần được các bảo tàng nước ngoài mượn để giới thiệu văn hóa Óc Eo.

Bảo vật quốc gia: Quyết định số 1426/QĐ-TTg ngày 01/10/2012 (đợt 1).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Tượng đồng nhỏ cao 23 cm, thần Vishnu bốn tay cầm vỏ ốc, quả cầu, chùy; tác phẩm tiêu biểu của văn hóa Óc Eo – Phù Nam thế kỷ 3–5.',
   '## Tượng thần Vishnu: vị thần Ấn Độ trên đất Phù Nam

Pho tượng này nhỏ thôi, chỉ cao khoảng **23 cm**, vừa trong lòng bàn tay người lớn. Nhưng nó kể một câu chuyện rất lớn: cách đây khoảng 1.500 đến 1.800 năm, ở vùng đồng bằng sông Cửu Long đã có một vương quốc giàu có, buôn bán bằng đường biển với Ấn Độ và nhiều vùng xa hơn, và người dân ở đó thờ các vị thần đến từ Ấn Độ.

### Vishnu là ai?

Trong Ấn Độ giáo có ba vị thần chính: **Brahma** (sáng tạo), **Vishnu** (bảo tồn) và **Shiva** (hủy diệt). Vishnu là vị thần hiền hậu, giữ cho thế giới được yên ổn và diệt trừ quỷ dữ. Vì thế ông rất được cư dân vương quốc **Phù Nam**, chủ nhân của văn hóa Óc Eo, tôn thờ.

### Đọc tượng qua bốn bàn tay

Vishnu thường được tạc với bốn tay, mỗi tay cầm một biểu tượng:

- **Vỏ ốc**: tượng trưng cho nguồn gốc của sự sống.
- **Bông sen**: tượng trưng cho trí tuệ. Ở pho tượng này, bông sen đã bị mất.
- **Quả cầu**: tượng trưng cho trái đất.
- **Cây chùy**: vũ khí để trừ cái ác.

Thần đội mũ hình trụ, quấn một tấm vải dài quanh hông theo kiểu Ấn Độ. Dáng đứng thẳng, cân đối, cho thấy người thợ Óc Eo đã đúc đồng rất khéo.

### Giao thoa ở phương Nam

Cùng thời với những thế kỷ Bắc thuộc ở miền Bắc, miền Nam là nơi gặp gỡ của **văn hóa Ấn Độ** đến theo đường biển. Thương thuyền đưa tới chữ viết, tôn giáo, cách làm tượng; người bản địa tiếp nhận và tạo ra phong cách riêng. Tượng Vishnu Óc Eo là một ví dụ điển hình, và đã nhiều lần được các bảo tàng nước ngoài mượn để giới thiệu về văn hóa Óc Eo.

Tượng được tìm thấy ở vùng Tân Hội, Rạch Giá (Kiên Giang cũ), nơi có nhiều di tích Óc Eo.

### Bản gốc đang ở đâu?

Bản gốc thuộc **Bảo tàng Lịch sử Thành phố Hồ Chí Minh** và được công nhận **Bảo vật quốc gia** ngay trong đợt đầu tiên năm 2012. Tại DCSV, khách xem phần giới thiệu này; muốn ngắm tận mắt, hãy tới bảo tàng ở TP.HCM.

### Nguồn tham khảo

- Cục Di sản văn hóa (dsvh.gov.vn): *Tượng Thần Vishnu*
- Bảo tàng Lịch sử TP. Hồ Chí Minh: *Vishnu God*
- LuatVietnam (bản dịch văn bản): *Decision No. 1426/QD-TTg dated October 01, 2012 on recognization of national precious objects*
- VnExpress: *Những bảo vật quốc gia*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-GT-0006',
   (SELECT id FROM zones WHERE code = 'GT'),
   'Tượng Phật Đồng Dương',
   'Thế kỷ 8–9, văn hóa Chăm Pa',
   'Đồng',
   'Cao 120 cm, rộng 38 cm; nặng khoảng 120 kg (theo VnExpress)',
   'Phật viện Đồng Dương, xã Bình Định Bắc, huyện Thăng Bình, tỉnh Quảng Nam (nay thuộc TP Đà Nẵng); L. Finot khai quật và công bố năm 1901',
   '',
   'Bản gốc: Bảo tàng Lịch sử Thành phố Hồ Chí Minh (số đăng ký BTLS.4419)',
   'Tượng Phật đứng, đúc đồng, kích thước lớn, đặt trên bệ hai cấp (hoặc tòa sen). Tượng có tóc kết lọn xoắn ốc, gương mặt tròn, tai dài, chấm ūrṇā nổi giữa trán, lông mày cong, mũi thon, cổ có ba ngấn – một trong các tướng tốt của Phật. Áo cà sa để trần một vai, nhiều nếp gấp mềm; hai tay đưa ra trước theo ấn thuyết pháp (vitarka mudrā), một tay nắm nhẹ vạt áo. Tượng theo phong cách nghệ thuật Amaravati của Ấn Độ, cho thấy kỹ thuật đúc đồng trình độ cao và dấu ấn giao lưu với Ấn Độ rất rõ. Hiện vật gắn với thời kỳ Phật giáo hưng thịnh nhất ở Champa dưới triều Indravarman II, gọi là “vương triều Đồng Dương”.

Bảo vật quốc gia: Quyết định số 1426/QĐ-TTg ngày 01/10/2012 (đợt 1).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Pho tượng Phật đứng bằng đồng cao 120 cm, phong cách Amaravati, gắn với Phật viện Đồng Dương – trung tâm Phật giáo lớn nhất của Champa thế kỷ 9.',
   '## Tượng Phật Đồng Dương: ánh sáng Phật giáo của Champa

Ở vùng đồng bằng Thăng Bình (Quảng Nam), vào thế kỷ 9 từng có một **Phật viện lớn** do vua Champa Indravarman II cho xây dựng năm 875, nay gọi là Đồng Dương. Năm 1901, nhà nghiên cứu Pháp Louis Finot khai quật nơi này và công bố hơn hai trăm hiện vật, nổi bật nhất là pho tượng Phật bằng đồng cao hơn một mét. Từ đó, pho tượng trở thành một trong những tác phẩm nổi tiếng nhất của nghệ thuật Champa.

### Ngắm pho tượng

Đức Phật đứng thẳng, dáng uy nghiêm mà hiền hòa:

- **Mái tóc** kết thành những lọn xoắn ốc; gương mặt tròn, đôi tai dài, và một chấm tròn nổi nhẹ ở giữa trán.
- Cổ có **ba ngấn**, một dấu hiệu của tướng tốt theo quan niệm Phật giáo.
- Áo cà sa mỏng, để trần một vai, nếp áo rơi xuống mềm mại như vải thật.
- Hai tay đưa ra phía trước theo **ấn thuyết pháp**, như đang giảng đạo cho người nghe.

Để đúc được một pho tượng đồng lớn như vậy, cao khoảng 1,2 mét, mà nếp áo vẫn mềm và các đường nét vẫn sắc, người thợ phải có tay nghề rất cao.

### Dấu chân Ấn Độ trên đất Champa

Các nhà nghiên cứu nhận ra pho tượng mang **phong cách Amaravati**, một trường phái điêu khắc Phật giáo nổi tiếng ở miền Nam Ấn Độ. Điều đó cho thấy Champa không chỉ đón nhận đạo Phật mà còn học hỏi cả nghệ thuật tạc tượng từ Ấn Độ, rồi tạo nên phong cách riêng gọi là *phong cách Đồng Dương*.

Thời vua Indravarman II được gọi là **“vương triều Phật giáo”**, lúc đạo Phật ở Champa phát triển mạnh nhất. Trong khi đó, ở miền Bắc, thế kỷ 9 là những năm cuối thời thuộc Đường, chỉ ít lâu trước khi họ Khúc giành quyền tự chủ. Đặt các hiện vật ấy cạnh nhau, ta thấy dải đất Việt Nam ngày nay từng là nơi gặp gỡ của nhiều nền văn hóa.

### Bản gốc đang ở đâu?

Bản gốc thuộc **Bảo tàng Lịch sử Thành phố Hồ Chí Minh** và được công nhận **Bảo vật quốc gia** đợt đầu năm 2012. Pho tượng đã nhiều lần được đưa đi triển lãm ở nước ngoài, và luôn là điểm nhấn khi giới thiệu văn hóa Việt Nam với thế giới.

### Nguồn tham khảo

- Cục Di sản văn hóa (dsvh.gov.vn): *Tượng Phật Đồng Dương*
- Cục Di sản văn hóa (dsvh.gov.vn): *Di tích khảo cổ và kiến trúc nghệ thuật Phật viện Đồng Dương*
- Bảo tàng Lịch sử TP. Hồ Chí Minh: *Buddha (Đồng Dương)*
- LuatVietnam (bản dịch văn bản): *Decision No. 1426/QD-TTg dated October 01, 2012 on recognization of national precious objects*
- VnExpress: *Những bảo vật quốc gia*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-GT-0007',
   (SELECT id FROM zones WHERE code = 'GT'),
   'Đài thờ Mỹ Sơn E1',
   'Thế kỷ 7–8, văn hóa Chăm Pa',
   'Đá sa thạch',
   'Cao 65 cm, dài 353 cm (kể cả bậc cấp), rộng 271 cm',
   'Trong phế tích tháp E1, khu đền tháp Mỹ Sơn (xã Duy Phú, huyện Duy Xuyên, tỉnh Quảng Nam cũ); phát hiện năm 1903, đưa về bảo tàng năm 1918',
   'Đang trưng bày tại Bảo tàng Điêu khắc Chăm; hai khối đá ở một mặt đã thất lạc, chiếc linga đặt giữa đài không được mang về bảo tàng.',
   'Bản gốc: Bảo tàng Điêu khắc Chăm, Đà Nẵng',
   'Đài thờ ghép từ nhiều khối sa thạch thành một vành đai hình vuông mỗi cạnh 271 cm, cao 65 cm, mặt trước có bậc cấp nhô ra 82 cm; mặt trên các khối có ký tự Sanskrit đánh số thứ tự lắp ghép. Bốn mặt đài chạm các vòm cửa, trụ áp tường như một ngôi tháp thu nhỏ; trong các ô lõm là cảnh núi rừng, hang động với tu sĩ Bà-la-môn đang tu tập, giảng dạy, chơi nhạc, xen hình động vật, lá dương xỉ, hoa sen. Ở giữa đài vốn đặt linga, biểu tượng thần Shiva, ứng với quan niệm tháp là ngọn núi thiêng nơi thần ngự. Nghệ thuật chạm khắc ở đây được gọi là phong cách Mỹ Sơn E1, mở đầu xu hướng bản địa hóa các yếu tố tiếp thu từ Ấn Độ; giới nghiên cứu còn thấy mối liên hệ với nghệ thuật Gupta, tiền Angkor của Khmer và Môn Dvaravati. Đây là đài thờ Champa duy nhất được biết có khắc họa nhiều nhân vật và cảnh sinh hoạt như vậy.

Bảo vật quốc gia: Quyết định số 1426/QĐ-TTg ngày 01/10/2012 (đợt 1).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Đài thờ sa thạch thế kỷ 7–8 ở tháp Mỹ Sơn E1, chạm cảnh tu sĩ, nhạc công giữa núi rừng; mở đầu phong cách điêu khắc Champa bản địa hóa.',
   '## Đài thờ Mỹ Sơn E1: một ngọn núi thiêng thu nhỏ

Mỹ Sơn (Quảng Nam) là thánh địa của các vua Champa, nơi các đền tháp được xây dựng liên tục trong nhiều thế kỷ. Năm 1903, khi dọn khối đổ nát của ngôi tháp được đặt tên là **E1**, các nhà nghiên cứu Pháp tìm thấy những khối đá chạm khắc tinh xảo. Ghép chúng lại, họ có một đài thờ hình vuông, mỗi cạnh dài gần 2,7 mét.

### Đài thờ dùng để làm gì?

Trong ngôi tháp Ấn Độ giáo của người Chăm, đài thờ là **trái tim của cả công trình**. Ở giữa đài từng đặt một *linga*, biểu tượng của thần **Shiva**, vị thần tối cao. Người Chăm quan niệm ngôi tháp là một ngọn núi thiêng, đỉnh núi là nơi thần linh ngự. Vì thế, quanh đài thờ, nghệ nhân chạm cả một khung cảnh núi rừng.

### Những bức tranh khắc trên đá

Đi một vòng quanh đài, khách sẽ thấy:

- Những **vòm cửa nhỏ** và trụ tường, khiến đài trông như một ngôi tháp thu nhỏ.
- Trong các ô lõm là **tu sĩ** đang giảng giải cho môn đệ; có người ôm đàn dạo nhạc, có người thổi sáo, đánh trống.
- Xen giữa là **thú rừng** như con khỉ leo cành, lá dương xỉ, hoa sen, gợi cảnh hang động nơi các tu sĩ ẩn tu.

Đây là đài thờ Champa duy nhất được biết đến có khắc họa nhiều nhân vật và cảnh đời thường như vậy. Nhờ đó, nó như một cuốn sách ảnh về đời sống tâm linh của người Chăm hơn một nghìn năm trước, và về các loại nhạc cụ họ dùng.

### Từ Ấn Độ đến Champa

Các nhà nghiên cứu thấy ở đài thờ này hơi thở của nghệ thuật **Gupta** Ấn Độ, đồng thời có nét gần với nghệ thuật Khmer và Môn ở các vùng lân cận. Nhưng nghệ nhân Chăm không chép lại, mà đã biến các yếu tố ấy thành phong cách riêng, được gọi là **phong cách Mỹ Sơn E1**. Đây là bước mở đầu cho quá trình *bản địa hóa* nghệ thuật Ấn Độ ở Champa, một ví dụ đẹp về giao thoa văn hóa.

### Bản gốc đang ở đâu?

Đài thờ được đưa về bảo tàng từ năm 1918 và hiện trưng bày tại **Bảo tàng Điêu khắc Chăm Đà Nẵng**. Năm 2012, đài được công nhận **Bảo vật quốc gia** trong đợt đầu tiên. Chiếc linga ở giữa không được mang về, còn hai khối đá của đài đã bị thất lạc.

### Nguồn tham khảo

- Cục Di sản văn hóa (dsvh.gov.vn): *Đài thờ Mỹ Sơn E1*
- Cục Di sản văn hóa (dsvh.gov.vn): *Về Bảo vật quốc gia Đài thờ Mỹ Sơn E1 (Võ Văn Thắng, Tạp chí Di sản văn hóa số 45, 2013)*
- LuatVietnam (bản dịch văn bản): *Decision No. 1426/QD-TTg dated October 01, 2012 on recognization of national precious objects*
- Cục Di sản văn hóa (dsvh.gov.vn): *Danh sách Bảo vật quốc gia*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-GT-0008',
   (SELECT id FROM zones WHERE code = 'GT'),
   'Tượng Phật Lợi Mỹ',
   'Thế kỷ 4–6, văn hóa Óc Eo',
   'Gỗ trai (tạc từ một thân cây)',
   'Cao 200 cm, rộng 50 cm, đường kính bệ 41 cm',
   'Lợi Mỹ, tỉnh Đồng Tháp',
   'Còn tương đối nguyên vẹn đến nay (theo Cục Di sản văn hóa và Bảo tàng Lịch sử TP.HCM).',
   'Bản gốc: Bảo tàng Lịch sử Thành phố Hồ Chí Minh (số đăng ký BTLS.1617)',
   'Tượng Phật đứng tạc từ một khối gỗ trai nguyên thân, đặt trên tòa sen nhiều lớp. Dáng người thanh mảnh, vai xuôi, đầu đội mũ tròn có chóp nhọn trên đỉnh (có thể là nhục kế – uṣṇīṣa), tai dài chấm vai. Hai tay giơ ngang ngực trong tư thế bắt ấn; áo choàng dài phủ tới chân, vạt dưới tạo thành đường vòng cung. Với chiều cao khoảng 2 m, đây là một trong những tượng gỗ lớn và nguyên vẹn hiếm hoi của điêu khắc Phật giáo sớm ở Đông Nam Á, tiêu biểu cho văn hóa Óc Eo. Việc gỗ còn giữ được hơn 1.400 năm trong môi trường đồng bằng ngập nước là điều rất đáng chú ý.

Bảo vật quốc gia: Quyết định số 1426/QĐ-TTg ngày 01/10/2012 (đợt 1).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Tượng Phật đứng cao 2 m tạc từ một thân gỗ trai, thế kỷ 4–6, tìm ở Lợi Mỹ (Đồng Tháp); hiếm có tượng gỗ Óc Eo nào còn nguyên vẹn như vậy.',
   '## Tượng Phật Lợi Mỹ: pho tượng gỗ vượt qua mười lăm thế kỷ

Gỗ vốn là chất liệu rất dễ hỏng: mối mọt, ẩm ướt, lửa cháy đều có thể phá hủy nó. Vậy mà ở vùng Đồng Tháp ngập nước, một pho tượng Phật bằng gỗ cao tới **2 mét** đã tồn tại từ khoảng thế kỷ 4–6 đến ngày nay, gần như còn nguyên vẹn. Đó là tượng Phật Lợi Mỹ, mang tên nơi tìm thấy.

### Tạc từ một thân cây

Điều đặc biệt nhất là pho tượng được tạc từ **một thân cây gỗ trai duy nhất**. Người thợ không ghép nhiều mảnh, mà đẽo gọt cả khối gỗ thành hình Đức Phật đứng trên tòa sen. Gỗ trai rất cứng và bền, có lẽ vì vậy mà tượng còn giữ được đến hôm nay.

### Ngắm dáng tượng

- Dáng người **thanh mảnh**, vai xuôi, đứng thẳng trên tòa sen nhiều lớp.
- Đầu có phần mũ tròn với chóp nhọn ở đỉnh, tai dài chấm vai, dấu hiệu quen thuộc của tượng Phật.
- Hai tay giơ ngang ngực, như đang bắt ấn.
- Áo choàng dài phủ tới chân, vạt áo uốn thành hình vòng cung mềm mại.

Khác với tượng Phật ở miền Bắc về sau, tượng Lợi Mỹ mang vẻ đẹp của **điêu khắc Phật giáo sớm ở Đông Nam Á**, chịu ảnh hưởng từ Ấn Độ qua con đường biển.

### Óc Eo: nơi đạo Phật đến bằng thuyền buôn

Văn hóa Óc Eo thuộc vương quốc **Phù Nam**, từng là một trung tâm buôn bán lớn bên bờ vịnh Thái Lan. Thương nhân và tăng sĩ từ Ấn Độ đã mang tới đây cả Ấn Độ giáo lẫn đạo Phật. Ở cùng một vùng đất, người Phù Nam vừa thờ thần Vishnu, vừa tạc tượng Phật. Đó là bức tranh giao thoa sống động ở phương Nam trong cùng thời kỳ với những thế kỷ Bắc thuộc ở phương Bắc.

### Bản gốc đang ở đâu?

Bản gốc thuộc **Bảo tàng Lịch sử Thành phố Hồ Chí Minh** và được công nhận **Bảo vật quốc gia** đợt đầu năm 2012. Pho tượng đã nhiều lần được bảo tàng nước ngoài mượn để giới thiệu văn hóa Óc Eo với thế giới.

### Nguồn tham khảo

- Cục Di sản văn hóa (dsvh.gov.vn): *Tượng Phật Lợi Mỹ*
- Bảo tàng Lịch sử TP. Hồ Chí Minh: *Buddha (Lợi Mỹ)*
- LuatVietnam (bản dịch văn bản): *Decision No. 1426/QD-TTg dated October 01, 2012 on recognization of national precious objects*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now());
UPDATE zones SET next_seq = 8 WHERE code = 'GT';

-- ===== RB – Rồng bay =====
UPDATE zones SET description = 'Năm 938, Ngô Quyền cho đóng cọc gỗ bịt sắt ở cửa sông Bạch Đằng, nhử thủy quân Nam Hán vào lúc nước lên rồi đánh úp khi triều rút. Thái tử Lưu Hoằng Tháo tử trận, hơn một nghìn năm Bắc thuộc khép lại. Năm sau, Ngô Quyền xưng vương, đóng đô ở Cổ Loa, mở ra thời kỳ độc lập lâu dài. Khu Rồng bay kể về gần năm thế kỷ người Việt tự xây nhà nước của mình, từ Ngô, Đinh, Tiền Lê đến Lý, Trần và Hồ.

Sau khi Ngô Quyền mất, đất nước bị chia cắt bởi các thủ lĩnh cát cứ, gọi là loạn 12 sứ quân. Đinh Bộ Lĩnh dẹp yên các sứ quân, năm 968 lên ngôi hoàng đế, đặt quốc hiệu Đại Cồ Việt và đóng đô ở Hoa Lư. Kế tục nhà Đinh, vua Lê Đại Hành lãnh đạo cuộc kháng chiến đánh lui quân Tống năm 981. Những cột đá khắc kinh Phật ở Hoa Lư là dấu tích chữ viết hiếm hoi của thời kỳ này.

Năm 1010, vua Lý Thái Tổ ban Chiếu dời đô, chuyển kinh đô từ Hoa Lư ra thành Đại La và đổi tên là Thăng Long. Dưới triều Lý, Phật giáo cực thịnh, chùa tháp, tượng và bia đá được dựng ở nhiều nơi. Khi nhà Tống chuẩn bị xâm lược, Lý Thường Kiệt chủ động đánh sang các châu Khâm, Liêm, Ung năm 1075, rồi lập phòng tuyến sông Như Nguyệt chặn đại quân Tống; đến tháng 3 năm 1077 quân Tống phải rút.

Thế kỷ 13, nhà Trần ba lần đánh bại quân Nguyên Mông vào các năm 1258, 1285 và 1288 dưới sự chỉ huy của Trần Hưng Đạo và các vua Trần. Trận Bạch Đằng năm 1288 lặp lại thế trận bãi cọc: hơn bốn vạn quân Nguyên bị loại khỏi vòng chiến, tướng Ô Mã Nhi bị bắt, khoảng 400 chiến thuyền bị thu. Bộ máy nhà nước thời Trần được tổ chức chặt chẽ, gốm hoa nâu và nghệ thuật đúc đồng phát triển rực rỡ.

Cuối thế kỷ 14, Hồ Quý Ly tiến hành nhiều cải cách như phát hành tiền giấy, hạn chế ruộng tư và nô tỳ, xây thành Tây Đô năm 1397. Năm 1400 ông lập nhà Hồ, đặt quốc hiệu Đại Ngu. Không lâu sau, quân Minh lấy cớ khôi phục nhà Trần để kéo sang xâm lược; năm 1407 nhà Hồ thất bại, đất nước rơi vào ách đô hộ. Khu trưng bày khép lại ở mốc này, trước khi cuộc khởi nghĩa Lam Sơn mở ra một chương mới.'
  WHERE code = 'RB';

INSERT INTO artifacts (code, zone_id, name, dating, material, dimensions, discovery_place,
  conservation_status, storage_location, expert_description, status, created_by, summary,
  public_description, editor_id, submitted_at, published_at) VALUES
  ('DCSV-RB-0001',
   (SELECT id FROM zones WHERE code = 'RB'),
   'Sưu tập cột kinh Phật thời Đinh (Hoa Lư)',
   'Thời Đinh, thế kỷ 10 (dựng từ năm 973, hoàn tất trong năm Kỷ Mão 979)',
   'Đá xanh',
   'Mỗi cột cao khoảng 1,4 m, nặng gần 120 kg; thân cột bát giác cao 50–69 cm, đường kính 15–19 cm',
   'Ven bờ sông Hoàng Long và vùng quanh cố đô Hoa Lư (xã Trường Yên, huyện Hoa Lư, tỉnh Ninh Bình); phát hiện lần đầu năm 1963, tiếp theo các năm 1964 và 1995',
   'Nhiều chữ khắc đã mờ, chỉ đọc được từng phần; đây là bộ cột kinh thời Đinh duy nhất còn tương đối đầy đủ',
   'Bản gốc: Bảo tàng tỉnh Ninh Bình (49 đơn vị hiện vật, 29 số kiểm kê)',
   'Mỗi cột gồm sáu bộ phận lắp ghép bằng mộng, không dùng chất kết dính: tấm đế, chân đế, thân cột tám cạnh, khối đệm, đài sen và búp sen trên đỉnh. Trên các mặt thân cột khắc chữ Hán, mỗi cột khoảng 545–563 chữ, gồm phần kinh ''Phật đỉnh tôn thắng đà la ni'' (thần chú phiên âm từ tiếng Phạn) và phần bài ký ghi tên tước người dựng, lý do và thời gian dựng. Người dựng là Nam Việt vương Đinh Liễn (Đinh Khuông Liễn), con trưởng vua Đinh Tiên Hoàng; bài ký cho biết ông dựng cột để cầu siêu cho người em đã chết và cầu thọ cho vua cha. Theo các bài viết, Đinh Liễn cho dựng tổng cộng 100 cột.

Bảo vật quốc gia: Quyết định số 73/QĐ-TTg ngày 18/01/2024 (đợt 12, năm 2023).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Những cột đá tám cạnh khắc kinh Phật do Nam Việt vương Đinh Liễn dựng ở Hoa Lư năm 973–979, tư liệu chữ viết hiếm hoi còn lại từ thời Đinh.',
   '## Cột kinh Phật Hoa Lư: những trang kinh bằng đá thời Đinh

Sau khi Đinh Bộ Lĩnh dẹp loạn 12 sứ quân và lên ngôi hoàng đế năm 968, kinh đô của nước Đại Cồ Việt đặt ở **Hoa Lư** (Ninh Bình). Từ vùng đất ấy, các nhà khảo cổ đã tìm được một nhóm hiện vật rất đặc biệt: những **cột đá khắc kinh Phật** do chính người trong hoàng tộc nhà Đinh cho dựng.

### Ai dựng, dựng để làm gì?

Người dựng là **Nam Việt vương Đinh Liễn**, con trưởng của vua Đinh Tiên Hoàng. Bài ký khắc trên cột cho biết ông bắt đầu cho dựng từ **năm 973** và hoàn tất trong năm Kỷ Mão (**979**). Mục đích là cầu siêu cho người em đã mất và cầu cho vua cha sống lâu. Sách và báo chí thường kể rằng Đinh Liễn dựng các cột này để sám hối sau khi giết em là Đinh Hạng Lang. Theo các bài viết, tổng cộng có khoảng **100 cột** đã được dựng.

### Cột kinh trông như thế nào?

Mỗi cột cao chừng **1,4 m**, nặng gần **120 kg**, ghép từ **sáu phần** bằng mộng đá mà không cần vữa hay keo:

1. tấm đế phẳng;
2. chân đế;
3. thân cột tám cạnh, nơi khắc chữ;
4. khối đệm;
5. đài hoa sen;
6. búp sen trên đỉnh.

Trên tám mặt thân cột là khoảng **550 chữ Hán**. Phần lớn là bài thần chú *Phật đỉnh tôn thắng đà la ni*, được phiên âm từ tiếng Phạn; phần còn lại là bài ký ghi tên, tước hiệu người dựng và ngày tháng.

### Tìm thấy ở đâu?

Cột kinh đầu tiên được phát hiện năm **1963** ở vùng ven sông Hoàng Long, gần cố đô Hoa Lư. Năm 1964, khi đào đắp đê, người ta tìm thêm một cột; đến năm 1995 lại có cột được tìm thấy ở chân núi trước đền vua Đinh. Dần dần, các nhà nghiên cứu gom được 29 cột và bộ phận cột.

### Vì sao quý?

Thời Đinh chỉ kéo dài khoảng 12 năm và để lại rất ít văn bản. Những cột kinh này vì thế là **tư liệu chữ viết trực tiếp hiếm hoi** cho biết tên tước, niềm tin và cách thể hiện quyền lực của hoàng tộc Đinh. Chúng cũng cho thấy Phật giáo đã có chỗ đứng quan trọng ngay từ những năm đầu của nền độc lập. Năm 2024, sưu tập được công nhận là **Bảo vật quốc gia**.

### Bản gốc đang ở đâu?

Sưu tập gồm 49 đơn vị hiện vật hiện được bảo quản và trưng bày tại **Bảo tàng tỉnh Ninh Bình**.

### Nguồn tham khảo

- Cổng Thông tin điện tử Chính phủ (xaydungchinhsach.chinhphu.vn): *Danh sách 357 bảo vật quốc gia*
- Báo Nhân Dân: *Công nhận thêm 29 bảo vật quốc gia*
- VietNamNet: *A thousand-year-old Buddhist scripture pillar and a prince''s repentance*
- Người Quan Sát: *Chiêm ngưỡng bộ sưu tập Cột kinh Phật có niên đại hơn 1.000 năm tuổi*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-RB-0002',
   (SELECT id FROM zones WHERE code = 'RB'),
   'Lá đề chim phượng Hoàng thành Thăng Long',
   'Thời Lý, thế kỷ 11',
   'Đất nung',
   'Thân lá đề cao 77 cm, chỗ rộng nhất 74 cm; bệ dài 65,5 cm, rộng 34 cm, cao 13 cm',
   'Hố A20, khu di tích khảo cổ học 18 Hoàng Diệu, quận Ba Đình, Hà Nội (Hoàng thành Thăng Long), phát lộ khoảng năm 2002–2003',
   'Khi phát lộ, bệ bị vỡ và mất một số mảnh, thân nứt do đất đè; đã được phục chế',
   'Bản gốc: Trung tâm Bảo tồn Di sản Thăng Long – Hà Nội; trưng bày trong không gian di vật khảo cổ thời Lý tại Khu di tích Hoàng thành Thăng Long',
   'Hiện vật gồm hai phần: thân hình lá đề (lá bồ đề) và bệ. Cả hai mặt thân đều đắp nổi một đôi chim phượng múa, chầu vào giữa. Bệ có mặt cắt cong lõm ở giữa (sâu khoảng 8 cm), được cho là để ốp khít lên một loại ngói bò trên bờ nóc. Lá đề là loại ngói trang trí lớn đặt giữa bờ nóc mái cung điện thời Lý. Theo các bài viết, đây là chiếc duy nhất cùng loại được tìm thấy còn tương đối đầy đủ.

Bảo vật quốc gia: Quyết định số 2198/QĐ-TTg ngày 25/12/2021 (đợt 10).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Chiếc ngói trang trí hình lá bồ đề có đôi chim phượng múa, từng đặt giữa nóc mái cung điện thời Lý, khai quật tại 18 Hoàng Diệu, Hà Nội.',
   '## Lá đề chim phượng: món trang sức trên nóc cung điện thời Lý

Năm 1010, vua Lý Thái Tổ dời đô từ Hoa Lư ra thành Đại La và đặt tên là **Thăng Long**. Gần một nghìn năm sau, khi khai quật khu đất số **18 Hoàng Diệu** (Ba Đình, Hà Nội) vào đầu những năm 2000, các nhà khảo cổ tìm được dấu vết móng cung điện cùng rất nhiều gạch ngói, đồ trang trí của kinh thành xưa. Trong số đó có một hiện vật nổi bật: **lá đề trang trí đôi chim phượng**.

### Lá đề là gì?

"Lá đề" ở đây là một loại **ngói trang trí lớn** có hình lá bồ đề, đặt ở giữa bờ nóc mái của cung điện, chùa tháp. Thời Lý, đạo Phật rất thịnh nên hình lá bồ đề, cây gắn với sự giác ngộ của Đức Phật, được dùng nhiều trong kiến trúc. Còn chim phượng là biểu tượng của sự cao quý và thái bình.

### Hiện vật trông như thế nào?

- Hiện vật bằng **đất nung**, gồm **thân** hình lá đề và **bệ** đỡ bên dưới.
- Phần thân cao **77 cm**, chỗ rộng nhất **74 cm**.
- Ở **cả hai mặt** là một đôi chim phượng đang múa, hướng vào nhau.
- Bệ dài khoảng 65 cm, mặt dưới cong lõm để ốp lên viên ngói trên bờ nóc.

Thử hình dung: giữa nóc một tòa điện lợp ngói, chiếc lá đề cao gần 1 m nổi bật trên nền trời, hai mặt đều có hình phượng để nhìn từ phía nào cũng thấy.

### Từ những mảnh vỡ đến bảo vật

Khi được tìm thấy trong hố khai quật A20, bệ của lá đề bị vỡ và mất một số mảnh, phần thân bị nứt vì đất đè lên suốt nhiều thế kỷ. Các nhà chuyên môn đã ghép và phục chế lại. Hiện vật được đánh giá là chiếc lá đề chim phượng hiếm hoi còn tương đối đầy đủ, giúp các nhà nghiên cứu hình dung lại **bộ mái cung điện thời Lý**, điều mà sử sách hầu như không mô tả.

Cuối năm 2021, hiện vật được công nhận là **Bảo vật quốc gia** (đợt 10).

### Bản gốc đang ở đâu?

Lá đề do **Trung tâm Bảo tồn Di sản Thăng Long – Hà Nội** quản lý và được trưng bày trong khu giới thiệu di vật khảo cổ thời Lý tại **Khu di tích Hoàng thành Thăng Long**, Hà Nội. Khu di tích này đã được UNESCO ghi danh là Di sản thế giới.

### Nguồn tham khảo

- Cổng Thông tin điện tử Chính phủ (xaydungchinhsach.chinhphu.vn): *Danh sách 357 bảo vật quốc gia*
- VietNamNet: *The secrets of Thang Long Imperial Citadel''s treasures*
- VietnamPlus (TTXVN): *National treasure: the special ''la de chim phuong'' roof tile and its special meanings*
- Kiến Thức: *Soi bảo vật lá đề chim phượng đẹp nhất thành Thăng Long thời Lý*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-RB-0003',
   (SELECT id FROM zones WHERE code = 'RB'),
   'Tượng Phật A Di Đà chùa Phật Tích',
   'Thời Lý, năm 1057 (niên hiệu Long Thụy Thái Bình thứ 4, đời vua Lý Thánh Tông)',
   'Đá xanh nguyên khối',
   'Tượng cao khoảng 1,85 m; tính cả bệ khoảng 2,7 m',
   'Chùa Phật Tích (Vạn Phúc tự), sườn nam núi Phật Tích, huyện Tiên Du, tỉnh Bắc Ninh; tượng gắn với ngôi chùa từ thời Lý, không phải hiện vật khai quật',
   'Bị hư hại trong kháng chiến chống Pháp, đầu và cổ từng bị gãy rồi được gắn lại; bản gốc không còn nguyên vẹn hoàn toàn',
   'Bản gốc: Bản gốc ở chùa Phật Tích, Tiên Du, Bắc Ninh (không thuộc bảo tàng). Bản đúc lại trưng bày tại Bảo tàng Lịch sử quốc gia và Bảo tàng Mỹ thuật Việt Nam',
   'Tượng A Di Đà tạc từ một khối đá xanh, ngồi kiết già, tay trái đặt lên lòng bàn tay phải theo thế thiền định. Tóc kết thành các búp xoắn ốc, trán rộng, gương mặt hiền và cân đối. Áo pháp rộng phủ kín thân, các nếp áo mảnh, chạy như gân lá sen. Theo bia ''Vạn Phúc Đại Thiền tự bi'' dựng năm 1687, tượng được lập năm Long Thụy Thái Bình thứ 4 (1057) và bia ghi tượng ''cao sáu xích''. Giới nghiên cứu xem đây là pho A Di Đà thời Lý cổ và hoàn chỉnh nhất còn lại, mang ảnh hưởng Ấn Độ và Lục Triều nhưng đã được Việt hóa.

Bảo vật quốc gia: Quyết định số 1426/QĐ-TTg ngày 01/10/2012 (đợt 1).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Pho tượng A Di Đà bằng đá xanh tạc năm 1057 thời Lý, được xem là chuẩn mực điêu khắc Phật giáo Đại Việt, nay vẫn thờ tại chùa Phật Tích (Bắc Ninh).',
   '## Tượng A Di Đà chùa Phật Tích: nụ cười đá gần nghìn năm

Trên sườn núi Phật Tích ở huyện Tiên Du (Bắc Ninh) có một ngôi chùa lớn từ thời Lý. Trong chùa có một pho tượng Phật bằng đá được nhiều nhà nghiên cứu gọi là **chuẩn mực của điêu khắc thời Lý**: tượng Phật A Di Đà.

### Tượng được tạc khi nào?

Một tấm bia dựng ở chùa năm 1687 chép lại rằng pho tượng được lập vào năm **Long Thụy Thái Bình thứ 4**, tức **năm 1057**, dưới triều vua thứ ba của nhà Lý là Lý Thánh Tông. Như vậy pho tượng ra đời chưa đầy nửa thế kỷ sau khi nhà Lý dời đô về Thăng Long, đúng lúc đạo Phật đang rất thịnh.

### Pho tượng trông như thế nào?

- Tượng tạc từ **một khối đá xanh**, cao khoảng **1,85 m**, tính cả bệ khoảng **2,7 m**.
- Phật ngồi **kiết già**, hai tay đặt trong lòng, tay trái trên lòng bàn tay phải.
- Tóc kết thành những búp xoắn ốc, trán rộng, nét mặt hiền và cân đối.
- Tấm áo pháp phủ kín thân, những nếp áo nhỏ và đều như gân của lá sen.

Các chuyên gia nhận xét pho tượng có nét ảnh hưởng của nghệ thuật Ấn Độ và Trung Hoa thời Lục Triều, nhưng tỉ lệ, gương mặt và cách tạo nếp áo đã mang dáng vẻ riêng của người Việt.

### Một pho tượng từng bị thương

Trong kháng chiến chống Pháp, khu chùa bị tàn phá và pho tượng bị hư hại, phần đầu và cổ bị gãy. Theo lời kể, một cụ già trong làng đã cất giấu phần đầu tượng, đến khi hòa bình mới đem nộp lại để gắn vào thân. Những năm 1950–1960, các nhà chuyên môn làm khuôn và đúc lại pho tượng, dựa cả vào ảnh chụp cũ, để có những bản sao phục vụ trưng bày và nghiên cứu.

### Vì sao là bảo vật?

Đây là một trong những pho tượng Phật bằng đá lớn và hoàn chỉnh nhất còn lại từ thời Lý. Nó cho thấy trình độ tạc đá cao của thợ Đại Việt thế kỷ 11 và vị trí của Phật giáo trong đời sống triều Lý. Năm 2012, tượng được công nhận là **Bảo vật quốc gia** ngay trong đợt đầu tiên.

### Bản gốc đang ở đâu?

Bản gốc vẫn được **thờ tại chùa Phật Tích**, xã Phật Tích, huyện Tiên Du, tỉnh Bắc Ninh. Khách đến Hà Nội có thể xem hai **bản đúc lại** tại **Bảo tàng Lịch sử quốc gia** và **Bảo tàng Mỹ thuật Việt Nam**.

### Nguồn tham khảo

- LuatVietnam (bản dịch văn bản pháp luật): *Decision No. 1426/QD-TTg dated October 01, 2012 on recognization of national precious objects*
- Cục Di sản văn hóa (dsvh.gov.vn): *Bảo vật quốc gia (danh mục)*
- Cổng Thông tin điện tử Chính phủ (xaydungchinhsach.chinhphu.vn): *Danh sách 357 bảo vật quốc gia*
- Báo Nhân Dân: *Chuyện về "Bảo tượng" A Di Đà chùa Phật Tích*
- VnExpress: *Những câu chuyện bí ẩn về bảo vật quốc gia*
- VietnamPlus (TTXVN): *Tìm hiểu về giá trị của chùa Phật Tích*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-RB-0004',
   (SELECT id FROM zones WHERE code = 'RB'),
   'Bia Sùng Thiện Diên Linh',
   'Thời Lý, năm 1121 (đời vua Lý Nhân Tông)',
   'Đá xanh nguyên khối',
   'Cao 2,88 m, rộng 1,40 m (theo Bảo tàng Lịch sử quốc gia)',
   'Chùa Long Đọi Sơn trên núi Đọi, xã Đọi Sơn, huyện Duy Tiên, tỉnh Hà Nam (nay là thị xã Duy Tiên); bia đứng tại chỗ từ khi dựng, từng bị đổ và được dựng lại năm 1551',
   'Còn đứng tại chùa; bia từng đổ và được một viên quan thời Mạc cho dựng lại năm 1551',
   'Bản gốc: Chùa Long Đọi Sơn, Duy Tiên, Hà Nam (bia đặt tại di tích, không thuộc bảo tàng)',
   'Bia tạc từ một khối đá xanh lớn, thuộc loại lớn nhất trong các bia thời Lý còn lại. Hai mặt bia đều khắc chữ. Bia được trang trí bằng các đường chạm mảnh hình rồng, mây và sóng nước, tiêu biểu cho mỹ thuật thời Lý. Văn bia (tên đầy đủ có cụm ''Sùng Thiện Diên Linh tháp bi'') ghi việc vua Lý Nhân Tông dựng chùa và tháp Sùng Thiện Diên Linh trên núi Đọi trong những năm 1118–1121, tả cảnh núi sông và nhắc tới các nghi lễ ở kinh thành Thăng Long như hội đèn Quảng Chiếu. Mặt sau còn có bài thơ của vua Lê Thánh Tông đề năm Quang Thuận thứ 8 (1467).

Bảo vật quốc gia: Quyết định số 2599/QĐ-TTg ngày 30/12/2013 (đợt 2).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Tấm bia đá lớn dựng năm 1121 ở chùa Long Đọi Sơn (Hà Nam), ghi việc vua Lý Nhân Tông xây tháp Sùng Thiện Diên Linh và cảnh thịnh trị của Đại Việt.',
   '## Bia Sùng Thiện Diên Linh: trang sử đá của triều Lý

Trên núi Đọi ở Duy Tiên (Hà Nam), ngay trước chùa Long Đọi Sơn, có một tấm bia đá đã đứng đó **hơn 900 năm**. Đó là bia **Sùng Thiện Diên Linh**, dựng năm **1121** dưới triều vua **Lý Nhân Tông**.

### Vì sao có tấm bia này?

Từ năm 1118 đến năm 1121, vua Lý Nhân Tông cho mở rộng chùa trên núi Đọi và xây một ngọn bảo tháp lớn mang tên **Sùng Thiện Diên Linh**. Khi tháp hoàn thành, nhà vua về dự lễ khánh thành, và một tấm bia được dựng để ghi lại sự kiện. Ngọn tháp tồn tại khoảng ba trăm năm, đến khi quân Minh xâm lược thì bị phá đổ. Tấm bia thì may mắn còn lại.

### Tấm bia trông như thế nào?

- Bia làm từ **một khối đá xanh**, cao gần **2,9 m**, rộng khoảng **1,4 m**, thuộc loại lớn nhất trong các bia thời Lý còn biết.
- Cả **hai mặt** đều khắc chữ Hán.
- Bia được chạm những đường mảnh hình **rồng, mây và sóng nước**, nét chạm mềm mại đặc trưng của nghệ thuật thời Lý.

### Bia kể chuyện gì?

Nội dung văn bia ca ngợi việc xây chùa, dựng tháp, tả cảnh sông núi quanh núi Đọi và nhắc tới các nghi lễ lớn ở kinh thành **Thăng Long**, trong đó có hội đèn Quảng Chiếu. Nhờ vậy, đây là một trong những nguồn tư liệu quý hiếm cho biết đời sống tôn giáo, lễ hội và hình ảnh của nhà nước Đại Việt thời Lý, hơn một thế kỷ sau khi dời đô về Thăng Long.

Gần 350 năm sau, vua **Lê Thánh Tông** lên núi Đọi và để lại một bài thơ, được khắc ở mặt sau bia (năm 1467). Vì vậy, một tấm bia mang dấu ấn của hai triều đại.

### Những lần thăng trầm

Bia từng bị đổ, đến năm **1551** dưới thời Mạc mới được một viên quan cho dựng lại. Chùa còn được trùng tu nhiều lần sau đó, bị hư hại trong kháng chiến chống Pháp và được xây lại vào cuối những năm 1950. Năm 2013, bia được công nhận là **Bảo vật quốc gia**.

### Bản gốc đang ở đâu?

Bia không nằm trong bảo tàng mà vẫn đứng **tại chùa Long Đọi Sơn**, xã Đọi Sơn, Duy Tiên, Hà Nam. Cùng chùa còn có bộ sáu tượng Kim Cương thời Lý, cũng là Bảo vật quốc gia.

### Nguồn tham khảo

- Bảo tàng Lịch sử quốc gia: *The pagoda and the tower Sung Thien Dien Linh of the Ly*
- Báo Tiền Phong: *Khám phá ngôi chùa nghìn năm tuổi lưu giữ 2 bảo vật quốc gia*
- Cục Di sản văn hóa (dsvh.gov.vn): *Bảo vật quốc gia (danh mục)*
- Cổng Thông tin điện tử Chính phủ (xaydungchinhsach.chinhphu.vn): *Danh sách 357 bảo vật quốc gia*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-RB-0005',
   (SELECT id FROM zones WHERE code = 'RB'),
   'Chum gốm hoa nâu Hiệp An',
   'Thời Trần, thế kỷ 13–14',
   'Gốm: xương đất sét trắng, men vàng ngà, vẽ hoa văn men nâu',
   'Cao 45 cm, nặng khoảng 20 kg',
   'Nghĩa trang xã Hiệp An (nay là phường Hiệp An, thị xã Kinh Môn), tỉnh Hải Dương; người dân đào mộ phát hiện ngày 6/12/1981',
   'Gần như nguyên vẹn về dáng và hoa văn; ba quai bị vỡ khi đào lên',
   'Bản gốc: Bảo tàng tỉnh Hải Dương',
   'Chum miệng hơi loe, cổ thấp, thân phình rồi thu dần về đáy, dáng được đánh giá là hiếm gặp. Xương gốm màu xám nhạt; mặt ngoài phủ men vàng ngà, rồi chia thành các băng và ô bằng đường kẻ, cạo bỏ lớp men nền ở phần hoa văn và tô men nâu vào, kết hợp khắc vạch và đắp nổi. Đề tài chủ đạo là hoa sen, lá sen, cuống sen dày đặc, gắn với Phật giáo thời Trần. Đây là kỹ thuật ''hoa nâu'' đặc trưng của gốm Lý – Trần, hoa văn nâu nổi trên nền men ngà.

Bảo vật quốc gia: Quyết định số 73/QĐ-TTg ngày 18/01/2024 (đợt 12, năm 2023).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Chiếc chum gốm men ngà vẽ hoa sen màu nâu thời Trần, tìm thấy ở Hiệp An (Kinh Môn, Hải Dương) năm 1981, tiêu biểu cho dòng gốm hoa nâu Đại Việt.',
   '## Chum gốm hoa nâu Hiệp An: vẻ đẹp mộc mạc của gốm thời Trần

Ngày **6/12/1981**, người dân xã Hiệp An (nay thuộc thị xã Kinh Môn, Hải Dương) đang đào huyệt trong nghĩa trang thì gặp một chiếc chum gốm cổ. Vì không có hiểu biết về khảo cổ, khi đào lên họ đã làm vỡ ba chiếc quai. Dù vậy, phần còn lại của chiếc chum vẫn gần như nguyên vẹn, và về sau nó trở thành một **Bảo vật quốc gia**.

### Gốm hoa nâu là gì?

Thời Lý – Trần (thế kỷ 11–14), thợ gốm Đại Việt làm ra một dòng gốm rất riêng gọi là **gốm hoa nâu**. Cách làm đại khái như sau:

1. phủ lên thân đồ gốm một lớp men màu trắng ngà;
2. vẽ bố cục các băng, các ô hoa văn;
3. cạo bỏ lớp men nền ở chỗ cần trang trí;
4. tô men màu nâu vào phần hoa văn rồi đem nung.

Kết quả là những họa tiết màu nâu nổi bật trên nền ngà, giản dị mà khỏe khoắn. Đây là một trong những dòng gốm tiêu biểu nhất của người Việt thời độc lập tự chủ.

### Chiếc chum trông như thế nào?

- Chum cao **45 cm**, nặng khoảng **20 kg**.
- Miệng hơi loe, cổ thấp, thân tròn phình rồi thu nhỏ dần xuống đáy.
- Xương gốm màu xám nhạt, mặt ngoài men vàng ngà vẽ men nâu.
- Hoa văn chủ yếu là **hoa sen, lá sen và cuống sen**, phủ kín thân chum.

Hoa sen là biểu tượng quen thuộc của Phật giáo, tôn giáo rất thịnh dưới thời Trần. Trên chiếc chum này, thợ gốm còn kết hợp nhiều kỹ thuật: vẽ men, cạo men, khắc vạch và đắp nổi.

### Vì sao chum quý?

Chum là hiện vật gốc, độc bản, có dáng hiếm gặp và hoa văn còn rõ nét. Nó giúp người xem hiểu trình độ làm gốm của người Việt thời Trần và cho thấy đời sống tín ngưỡng của thời ấy. Chum được công nhận là Bảo vật quốc gia theo quyết định ký ngày 18/01/2024; năm 2024 tỉnh Hải Dương tổ chức trao quyết định.

### Bản gốc đang ở đâu?

Chum hiện được lưu giữ và trưng bày tại **Bảo tàng tỉnh Hải Dương**.

### Nguồn tham khảo

- Cổng Thông tin điện tử Chính phủ (xaydungchinhsach.chinhphu.vn): *Danh sách 357 bảo vật quốc gia*
- Báo Nhân Dân: *Công nhận thêm 29 bảo vật quốc gia*
- VietNamNet: *National treasure: Hiep An ceramic jar of the Tran Dynasty*
- Báo Hải Phòng (trước là Báo Hải Dương): *Quintessence of Hai Duong antiques on display*
- Bảo tàng Lịch sử quốc gia: *Brown pattern and brown ceramics of Ly – Tran dynasties (11th–14th century)*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-RB-0006',
   (SELECT id FROM zones WHERE code = 'RB'),
   'Chuông chùa Vân Bản',
   'Thời Trần, khoảng thế kỷ 13–14',
   'Đồng',
   'Cao 127 cm, đường kính miệng 80 cm, nặng khoảng 300 kg',
   'Vùng biển gần cảng Đồ Sơn, thành phố Hải Phòng; ngư dân kéo lưới vướng được vào mùa hè năm 1958',
   'Còn nguyên dáng; chữ khắc nhỏ và đã mòn nên nhiều chỗ khó đọc',
   'Bản gốc: Bảo tàng Lịch sử quốc gia, Hà Nội (khu trưng bày thời Trần), số đăng ký LSb.18165',
   'Chuông đúc bằng đồng, quai là đôi rồng chung thân, đầu ngẩng, miệng há rộng, thân phủ vảy, đỉnh quai đúc thành búp sen. Thân chuông được các gờ nổi chia thành tám ô: bốn ô trên hình thang (hai ô mang minh văn), bốn ô dưới hình chữ nhật để trơn. Sáu núm gõ tròn, mỗi núm nằm giữa một bông sen úp; quanh miệng chạy một vòng 52 cánh sen kép. Minh văn chữ Hán viết lối hành thư, khoảng 250 chữ trên 26 cột, nêu người cúng và các quan lại thời Trần. Chuông không ghi năm đúc; giới nghiên cứu xếp vào thời Trần dựa trên lối kiêng húy chữ ''Nam'' thành chữ ''Bình'', so sánh với chuông chùa Bình Lâm (1296) và tên chức quan trong minh văn.

Bảo vật quốc gia: Quyết định số 2599/QĐ-TTg ngày 30/12/2013 (đợt 2).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Quả chuông đồng thời Trần có quai đôi rồng, được ngư dân vớt dưới biển Đồ Sơn năm 1958; một trong những chuông cổ quý nhất của Việt Nam.',
   '## Chuông chùa Vân Bản: tiếng chuông trở về từ đáy biển

Một buổi sáng mùa hè năm 1958, ngư dân ở Đồ Sơn (Hải Phòng) kéo lưới thì thấy lưới mắc vào một vật rất nặng dưới đáy biển. Khi kéo được lên, đó là một quả chuông đồng lớn phủ đầy hà. Các nhà nghiên cứu sau đó xác định chuông vốn thuộc chùa Vân Bản, gắn với gác chuông Tường Long dựng trên núi Rồng ở Đồ Sơn. Dân địa phương còn truyền lại rằng chuông đã ba lần rơi xuống biển và lần thứ ba mới được tìm thấy.

### Hình dáng và trang trí

Chuông cao khoảng **127 cm**, miệng rộng khoảng **80 cm**, nặng chừng **300 kg**. Phần đẹp nhất là **quai chuông**: hai con rồng chung một thân, đầu ngẩng cao, miệng há rộng, mình phủ vảy, trên đỉnh có búp sen.

Thân chuông được chia ô bằng những gờ nổi:

- bốn ô phía trên hình thang, trong đó hai ô có khắc chữ Hán;
- bốn ô phía dưới để trơn;
- sáu **núm gõ** tròn, mỗi núm nằm giữa một bông sen;
- quanh miệng chuông là một vòng cánh sen kép.

Hoa sen xuất hiện khắp nơi trên chuông, cho thấy dấu ấn rất rõ của Phật giáo, tôn giáo được triều đình và dân chúng thời Lý – Trần coi trọng.

### Chuông có từ bao giờ?

Chuông không ghi năm đúc, nên niên đại từng gây tranh luận. Có học giả đọc một chữ trong minh văn thành năm Bính Thìn và cho rằng chuông thuộc thời Lý (năm 1076). Về sau, nhiều nhà nghiên cứu chỉ ra rằng chữ ấy là cách **kiêng húy** của nhà Trần, đồng thời so sánh dáng chuông, quai rồng và hoa sen với chuông chùa Bình Lâm đúc năm 1296. Vì vậy, ý kiến được chấp nhận rộng rãi hiện nay là chuông được đúc vào **thời Trần**, khoảng thế kỷ 13–14, có lẽ sau ba lần kháng chiến chống Nguyên Mông.

### Vì sao chuông quý?

Khoảng 250 chữ Hán trên thân chuông nhắc tới người cúng tiến và tên nhiều chức quan, nên đây là một tư liệu hiếm về bộ máy nhà nước và đời sống tôn giáo thời Trần. Chuông cũng là một trong số rất ít chuông đồng lớn còn lại từ thời ấy. Năm 2013, chuông chùa Vân Bản được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia** (đợt 2).

### Bản gốc đang ở đâu?

Bản gốc hiện thuộc **Bảo tàng Lịch sử quốc gia** ở Hà Nội và được trưng bày trong khu giới thiệu thời Trần. Chuông cũng từng được đưa đi giới thiệu trong một số triển lãm ở nước ngoài.

### Nguồn tham khảo

- Bảo tàng Lịch sử quốc gia: *Vietnam National Treasure: Bell of Van Ban Pagoda*
- Bảo tàng Lịch sử quốc gia: *Recognizing 37 more national treasures*
- Cổng Thông tin điện tử Chính phủ (xaydungchinhsach.chinhphu.vn): *Danh sách 357 bảo vật quốc gia*
- VietnamPlus (TTXVN): *Van Ban bell – a national treasure returned from the sea*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-RB-0007',
   (SELECT id FROM zones WHERE code = 'RB'),
   'Ấn đồng "Môn hạ sảnh ấn"',
   'Thời Trần, năm 1377 (ngày 23 tháng 5 năm Long Khánh thứ 5, đời vua Trần Duệ Tông)',
   'Đồng, đúc',
   'Cao 8,5 cm, mặt ấn 7,3 × 7,3 cm, nặng 1,4 kg',
   'Xã Hương Giang, huyện Hương Khê, tỉnh Hà Tĩnh (năm 1962)',
   '',
   'Bản gốc: Bảo tàng Lịch sử quốc gia, Hà Nội (số đăng ký LSb.25266); Bảo tàng Hà Tĩnh có bản phục chế',
   'Ấn đúc bằng đồng, thân gồm ba cấp vuông nhỏ dần lên trên, núm hình chữ nhật có đỉnh cong như dáng tấm bia. Mặt ấn vuông 7,3 cm, đúc nổi bốn chữ Hán kiểu chữ triện ''Môn hạ sảnh ấn''. Trên lưng ấn có hai dòng chữ Hán kiểu chữ chân: một bên ghi ''Môn hạ sảnh ấn'', bên kia ghi 11 chữ cho biết ấn được làm ngày 23 tháng 5 năm Long Khánh thứ 5 (1377). Môn hạ sảnh là một trong ba cơ quan đầu não của triều Trần (cùng Thượng thư sảnh và Trung thư sảnh), gần vua nhất, giữ ấn và nghi lễ, chuyển lệnh vua và thẩm tra các quyết định trước khi thi hành.

Bảo vật quốc gia: Quyết định số 1426/QĐ-TTg ngày 01/10/2012 (đợt 1).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Con dấu bằng đồng của Môn hạ sảnh, cơ quan đầu não triều Trần, đúc năm 1377; một trong rất ít ấn quan thời Trần còn lại có ghi rõ niên đại.',
   '## Ấn Môn hạ sảnh: con dấu của bộ máy nhà Trần

Một nhà nước muốn vận hành thì mệnh lệnh phải có dấu xác nhận. Ấn **"Môn hạ sảnh ấn"** là một con dấu thật như vậy, được dùng ở triều đình nhà Trần hơn 600 năm trước.

### Môn hạ sảnh là gì?

Dưới thời Trần, bộ máy trung ương có ba cơ quan quan trọng bậc nhất, gọi là ba **sảnh**: Thượng thư sảnh, Trung thư sảnh và **Môn hạ sảnh**. Trong đó Môn hạ sảnh làm việc gần nhà vua nhất: giữ ấn và lo nghi lễ, chuyển chiếu lệnh của vua tới các quan, và xem xét lại các quyết định trước khi đem thi hành. Con dấu của cơ quan này vì thế dùng để đóng lên những văn bản quan trọng của nhà nước.

### Con dấu trông như thế nào?

- Ấn được **đúc bằng đồng**, cao **8,5 cm**, mặt ấn vuông **7,3 cm** mỗi cạnh, nặng khoảng **1,4 kg**.
- Thân ấn làm thành **ba bậc vuông** nhỏ dần, phía trên là núm cầm hình chữ nhật, đỉnh cong như dáng một tấm bia đá.
- Mặt ấn có bốn chữ Hán viết kiểu **chữ triện**, đúc nổi: *Môn hạ sảnh ấn*.
- Trên lưng ấn có hai dòng chữ khắc kiểu **chữ chân** (chữ chân phương): một dòng nhắc lại tên ấn, dòng kia ghi ngày làm ấn.

### Ấn được làm khi nào?

Dòng chữ trên lưng ấn cho biết ấn được làm vào **ngày 23 tháng 5 năm Long Khánh thứ 5**, đời vua **Trần Duệ Tông**, tức năm **1377**. Đó là giai đoạn cuối của nhà Trần, khi triều đình đang phải đối phó với những cuộc chiến với Chăm Pa ở phía nam và nội bộ dần suy yếu, chỉ vài chục năm trước khi Hồ Quý Ly lập ra nhà Hồ.

### Tìm thấy ở đâu?

Điều thú vị là con dấu của một cơ quan trung ương lại được tìm thấy rất xa kinh đô: năm **1962**, ở xã Hương Giang, huyện **Hương Khê, Hà Tĩnh**. Vì sao ấn có mặt ở đó đến nay vẫn chưa có lời giải chắc chắn; các nhà nghiên cứu chỉ đưa ra giả thuyết, chẳng hạn liên quan đến các cuộc chiến với Chăm Pa cuối thế kỷ 14.

### Vì sao là bảo vật?

Ấn có ghi rõ niên đại, tên cơ quan, nên là bằng chứng trực tiếp về tổ chức nhà nước thời Trần, bổ sung cho những gì sử sách chép lại. Năm 2012, ấn được công nhận là **Bảo vật quốc gia** ngay trong đợt đầu tiên.

### Bản gốc đang ở đâu?

Bản gốc thuộc **Bảo tàng Lịch sử quốc gia** (Hà Nội), trưng bày trong khu giới thiệu thời Trần. Bảo tàng Hà Tĩnh, nơi gần chỗ tìm thấy ấn, có một bản phục chế.

### Nguồn tham khảo

- Bảo tàng Lịch sử quốc gia: *Vietnam National Treasure: Sảnh Môn Hạ Seal*
- VnExpress: *Những chiếc ấn bảo vật quốc gia*
- LuatVietnam (bản dịch văn bản pháp luật): *Decision No. 1426/QD-TTg dated October 01, 2012 on recognization of national precious objects*
- Cục Di sản văn hóa (dsvh.gov.vn): *Bảo vật quốc gia (danh mục)*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now());
UPDATE zones SET next_seq = 7 WHERE code = 'RB';

-- ===== VN – Vững nền =====
UPDATE zones SET description = 'Khu Vững nền kể chặng đường gần bốn thế kỷ, từ khi nhà Hồ thất bại trước quân Minh năm 1407 đến khi vương triều Tây Sơn kết thúc năm 1802. Trong hai mươi năm thuộc Minh, nhiều cuộc khởi nghĩa đã nổ ra, trong đó có các cuộc khởi nghĩa của nhà Hậu Trần. Sau mười năm kháng chiến (1418–1428) bắt đầu từ vùng núi Lam Sơn (Thanh Hóa), nghĩa quân của Lê Lợi đánh bại quân Minh. Lê Lợi lên ngôi, tức vua Lê Thái Tổ, mở ra triều Lê. Mùa xuân năm 1428, Nguyễn Trãi thay lời nhà vua viết Bình Ngô đại cáo, tuyên bố chấm dứt chiến tranh và khẳng định nền độc lập dựa trên tư tưởng nhân nghĩa, yên dân.

Thời Lê sơ, nhất là dưới triều Lê Thánh Tông, nhà nước quân chủ được tổ chức chặt chẽ. Khoa cử Nho học phát triển mạnh; năm 1484 nhà vua cho dựng những tấm bia tiến sĩ đầu tiên ở Văn Miếu. Bộ Quốc triều hình luật, quen gọi là luật Hồng Đức, được biên soạn và hoàn chỉnh dưới triều ông, có nhiều điều khoản tiến bộ bảo vệ phụ nữ, trẻ em và người yếu thế. Gốm hoa lam Chu Đậu theo thuyền buôn tới nhiều nước.

Năm 1527, Mạc Đăng Dung lập ra nhà Mạc. Đất nước rơi vào cảnh chia cắt khi các cựu thần nhà Lê nổi lên khôi phục triều Lê. Nhà Mạc tồn tại không lâu ở Thăng Long nhưng để lại dấu ấn rõ trong kinh tế, giáo dục, Phật giáo và nghệ thuật, như dòng gốm men lam xám của nghệ nhân Đặng Huyền Thông.

Sang thời Lê trung hưng, vua Lê chỉ còn hư vị, quyền lực nằm trong tay chúa Trịnh ở Đàng Ngoài và chúa Nguyễn ở Đàng Trong. Từ năm 1627 đến năm 1672, hai bên đánh nhau bảy lần lớn mà không phân thắng bại, rồi lấy sông Gianh làm ranh giới suốt hơn một thế kỷ. Dù vậy, đây là thời kỳ điêu khắc gỗ, đá đạt nhiều đỉnh cao, tiêu biểu là tượng Phật nghìn mắt nghìn tay chùa Bút Tháp (1656).

Mùa xuân năm 1771, ba anh em Nguyễn Nhạc, Nguyễn Huệ, Nguyễn Lữ khởi nghĩa ở ấp Tây Sơn (Bình Định). Năm 1788, nhân việc Lê Chiêu Thống cầu viện, nhà Thanh đem quân sang chiếm Đại Việt; Nguyễn Huệ lên ngôi ở Phú Xuân, lấy hiệu Quang Trung rồi thần tốc tiến ra Bắc. Trong dịp Tết Kỷ Dậu, quân Tây Sơn phá đồn Ngọc Hồi và Đống Đa; trưa mùng 5 Tết (30/1/1789), Quang Trung tiến vào Thăng Long. Chiến thắng ấy giữ vững nền độc lập và mở đường cho việc thống nhất đất nước sau hơn hai thế kỷ chia cắt.'
  WHERE code = 'VN';

INSERT INTO artifacts (code, zone_id, name, dating, material, dimensions, discovery_place,
  conservation_status, storage_location, expert_description, status, created_by, summary,
  public_description, editor_id, submitted_at, published_at) VALUES
  ('DCSV-VN-0001',
   (SELECT id FROM zones WHERE code = 'VN'),
   'Bia Vĩnh Lăng (Lam Kinh)',
   'Thế kỷ 15, thời Lê sơ (dựng sau khi vua Lê Thái Tổ mất năm 1433)',
   'Đá trầm tích nguyên khối',
   'Thân bia cao 2,79 m, rộng 1,94 m, dày 0,27 m; rùa đội bia dài 3,46 m, rộng 1,94 m, dày 0,9 m; nặng khoảng 18 tấn',
   'Tại chỗ: phía tây nam khu chính điện Lam Kinh, cách lăng vua Lê Thái Tổ khoảng 300 m (xã Xuân Lam, huyện Thọ Xuân, tỉnh Thanh Hóa)',
   'Còn nguyên khối thân bia và rùa đá; chữ và hoa văn vẫn đọc được, trên mặt đá còn vết vỏ nhuyễn thể tự nhiên của loại đá trầm tích.',
   'Bản gốc: Khu di tích lịch sử Lam Kinh, huyện Thọ Xuân, tỉnh Thanh Hóa (hiện vật đặt tại chỗ, ngoài trời trong nhà bia)',
   'Bia gồm hai khối: thân bia hình chữ nhật, trán cong hình vòng cung, dựng trên lưng một con rùa đá lớn. Giữa trán bia chạm nổi rồng uốn quanh mặt trời trong biểu tượng vòng tròn lồng hình vuông, hai bên là rồng chầu giữa mây nước; diềm bia trang trí 9 con rồng đặt trong các nửa lá đề xen hoa cúc dây, mang dấu ấn phong cách Lý – Trần. Mặt trước khắc khoảng 750 chữ Hán kiểu chân phương do Nguyễn Trãi soạn, kể thân thế, sự nghiệp của Lê Thái Tổ và mười năm kháng chiến chống Minh, nhấn mạnh việc tha cho hàng binh về nước. Rùa đá được tạc ở tư thế đang bơi, đầu ngẩng, đuôi cong, chân có sáu móng, là chi tiết hiếm gặp; toàn bộ được chế tác thủ công.

Bảo vật quốc gia: Quyết định số 2599/QĐ-TTg ngày 30/12/2013 (đợt 2).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Tấm bia đá nặng khoảng 18 tấn ở Lam Kinh, khắc văn do Nguyễn Trãi soạn ghi công vua Lê Thái Tổ và cuộc khởi nghĩa Lam Sơn.',
   '## Bia Vĩnh Lăng – "cuốn sử đá" của Lê Lợi

Năm 1433, vua Lê Thái Tổ (Lê Lợi) qua đời ở kinh thành Đông Kinh và được đưa về quê Lam Sơn an táng. Cùng với lăng mộ, triều đình cho dựng một tấm bia lớn để ghi lại cuộc đời và công lao của vị vua đã lãnh đạo mười năm kháng chiến chống quân Minh. Đó là **bia Vĩnh Lăng**, mang tên lăng của nhà vua.

### Một khối đá khổng lồ

Bia được tạc từ đá trầm tích nguyên khối, nặng khoảng **18 tấn**. Thân bia cao gần 2,8 m, rộng gần 2 m, đặt trên lưng một con rùa đá dài hơn 3,4 m. Nhìn kỹ bề mặt, khách có thể thấy dấu vỏ sò ốc hóa thạch nằm sẵn trong đá.

Con rùa được tạc như đang bơi: đầu vươn lên, lưng gồ cao, đuôi cong. Điều thú vị là chân rùa có **sáu móng**, khác với rùa đội bia thông thường.

### Rồng, lá đề và hoa cúc

- Trán bia cong như vầng trăng, chính giữa là con rồng uốn quanh mặt trời, tượng trưng cho nhà vua.
- Hai bên là rồng chầu, thân uốn giữa mây nước.
- Dọc diềm bia là chín con rồng nhỏ nằm trong những nửa lá đề, xen hoa cúc dây.

Lối trang trí này cho thấy nghệ nhân thời Lê sơ vẫn tiếp nối truyền thống điêu khắc đá của thời Lý – Trần.

### Lời văn của Nguyễn Trãi

Mặt bia khắc khoảng **750 chữ Hán** do *Nguyễn Trãi* soạn. Bài văn kể gốc gác dòng họ Lê ở Lam Sơn, những năm Lê Lợi nương náu và luyện binh, các trận đánh lớn, và việc nghĩa quân cấp thuyền, lương thực cho hàng vạn quân Minh bại trận về nước. Vì vậy, tấm bia vừa là tác phẩm nghệ thuật vừa là một tư liệu lịch sử gốc về khởi nghĩa Lam Sơn và tư tưởng nhân nghĩa của thời đại.

### Bản gốc đang ở đâu?

Bản gốc **vẫn đứng tại chỗ** trong Khu di tích lịch sử Lam Kinh (huyện Thọ Xuân, tỉnh Thanh Hóa), cách lăng vua Lê Thái Tổ khoảng 300 m. Bảo tàng Lịch sử Quốc gia ở Hà Nội trưng bày một bản phục chế. Năm 2013, bia được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV chỉ giới thiệu hiện vật qua hình ảnh và tư liệu.

### Nguồn tham khảo

- Cổng Thông tin điện tử Chính phủ (vanban.chinhphu.vn): *Quyết định số 2599/QĐ-TTg về việc công nhận bảo vật quốc gia*
- Cục Di sản văn hóa (dsvh.gov.vn): *Bảo vật quốc gia (bảng tra cứu)*
- Cổng Thông tin điện tử Chính phủ (xaydungchinhsach.chinhphu.vn): *Danh sách 357 bảo vật quốc gia*
- Báo Văn hóa: *Bí ẩn bia Vĩnh Lăng nặng 18 tấn ở Lam Kinh, bảo vật gần 600 năm tuổi*
- Bảo tàng Lịch sử Quốc gia (baotanglichsu.vn): *The stele Vinh Lang, a precious historical document*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-VN-0002',
   (SELECT id FROM zones WHERE code = 'VN'),
   'Bình gốm hoa lam vẽ thiên nga',
   'Thời Lê sơ, khoảng thế kỷ 15',
   'Gốm men trắng vẽ lam (hoa lam)',
   'Cao 56,5 cm, đường kính miệng 23,8 cm, đường kính đáy 25,8 cm',
   'Con tàu đắm ở vùng biển Cù Lao Chàm (Hội An, Quảng Nam), khai quật khảo cổ dưới nước cuối thập niên 1990',
   'Nguyên vẹn, đã được trưng bày nhiều lần trong và ngoài nước.',
   'Bản gốc: Bảo tàng Lịch sử Quốc gia, Hà Nội (số hiệu LSb.24539)',
   'Bình dáng búp sen: miệng tròn loe, vai phình rồi thuôn dần về đáy, toàn thân phủ men trắng và vẽ lam dưới men. Hoa văn xếp thành 7 băng từ miệng xuống chân, gồm hoa dây, cánh sen, mây hình khánh, sóng nước, cây cỏ và lá đề. Băng chính giữa thân vẽ bốn con thiên nga ở các tư thế bay, đậu, nghỉ giữa khóm tre, cây cỏ, một đề tài chưa thấy trên gốm Trung Hoa hay Nhật Bản cùng thời. Đây là chiếc bình lớn nhất trong số khoảng 240.000 hiện vật thu được từ con tàu đắm Cù Lao Chàm, phần lớn là gốm xuất khẩu của Hải Dương và Thăng Long. Đa số nhà nghiên cứu cho rằng bình làm ở trung tâm gốm Chu Đậu (Nam Sách, Hải Dương); cũng có ý kiến cho là gốm Thăng Long.

Bảo vật quốc gia: Quyết định số 1426/QĐ-TTg ngày 01/10/2012 (đợt 1).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Chiếc bình hoa lam lớn nhất vớt được từ tàu đắm Cù Lao Chàm, nổi tiếng với bốn con thiên nga vẽ giữa cảnh tre trúc làng quê.',
   '## Bình gốm hoa lam vẽ thiên nga

Cuối thập niên 1990, các nhà khảo cổ Việt Nam cùng đối tác nước ngoài khai quật một con tàu buôn chìm ở vùng biển **Cù Lao Chàm**, gần Hội An. Trong lòng tàu có khoảng **240.000 hiện vật**, phần lớn là đồ gốm Đại Việt đang trên đường xuất khẩu. Chiếc lớn nhất và đẹp nhất trong số đó là bình gốm hoa lam vẽ thiên nga.

### Gốm hoa lam là gì?

Gốm hoa lam là loại gốm men trắng, được vẽ trang trí bằng màu lam (xanh coban) trước khi tráng men và nung. Ở Việt Nam, dòng gốm này xuất hiện từ thời Trần và đạt đỉnh cao ở **thế kỷ 15**, thời Lê sơ. Gốm hoa lam Đại Việt khi ấy đã theo thuyền buôn tới Đông Nam Á, Nhật Bản và cả Trung Đông.

### Bốn con thiên nga giữa làng quê

Bình cao **56,5 cm**, miệng rộng gần 24 cm, dáng như búp sen: miệng loe, vai phình, thân thon dần xuống đáy. Hoa văn chia thành **7 băng** từ trên xuống:

- hoa dây và cánh sen ở phần miệng, vai;
- mây, sóng nước, lá đề ở phần chân;
- ở giữa là băng lớn nhất với **bốn con thiên nga** đang bay, đậu hoặc nghỉ giữa khóm tre, cây cỏ.

Cảnh vật trên bình gợi khung cảnh đồng bằng Bắc Bộ. Người thợ không chép mẫu Trung Hoa mà vẽ phóng khoáng, tự do, mang đậm tinh thần dân gian. Theo Bảo tàng Lịch sử Quốc gia, chưa tìm thấy hiện vật cùng thời nào có đề tài tương tự.

### Ai đã làm ra chiếc bình?

Phần lớn các nhà nghiên cứu cho rằng bình được làm ở **Chu Đậu** (huyện Nam Sách, Hải Dương), trung tâm gốm lớn nhất Đại Việt thế kỷ 15–16. Một số ý kiến khác lại nghiêng về các lò gốm ở Thăng Long. Dù thuộc lò nào, chiếc bình vẫn là bằng chứng sống động cho tay nghề của thợ gốm và cho hoạt động buôn bán trên biển sôi động của Đại Việt.

### Bản gốc đang ở đâu?

Bản gốc đang được lưu giữ và trưng bày tại **Bảo tàng Lịch sử Quốc gia** (Hà Nội). Năm 2012, bình nằm trong đợt đầu tiên được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu hiện vật này qua hình ảnh và tư liệu.

### Nguồn tham khảo

- Cổng Thông tin điện tử Chính phủ (vanban.chinhphu.vn): *Quyết định số 1426/QĐ-TTg về việc công nhận bảo vật quốc gia*
- Cục Di sản văn hóa (dsvh.gov.vn): *Bảo vật quốc gia (bảng tra cứu)*
- Bảo tàng Lịch sử Quốc gia (baotanglichsu.vn): *Pottery jar with swan patterns (Lsb.24539)*
- Bảo tàng Lịch sử Quốc gia (baotanglichsu.vn): *Vietnam national treasure: ceramic jug with blue ornaments of swan draw*
- Bảo tàng Lịch sử Quốc gia (baotanglichsu.vn): *The cobalt blue pattern ceramic jar with swan decoration - an object recognized as Vietnam National Treasure*
- VnExpress: *Bảo vật Quốc gia độc đáo*
- Báo Nhân Dân: *Gốm Chu Đậu (chuyên đề)*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-VN-0003',
   (SELECT id FROM zones WHERE code = 'VN'),
   '82 bia Tiến sĩ Văn Miếu – Quốc Tử Giám',
   'Dựng từ năm 1484 đến năm 1780 (ghi các khoa thi từ 1442 đến 1779), thời Lê sơ, Mạc và Lê trung hưng',
   'Đá; mỗi bia đặt trên lưng một con rùa đá',
   '',
   'Tại chỗ: khu Văn Miếu – Quốc Tử Giám, Hà Nội (bia được dựng ngay tại đây, không phải hiện vật khai quật)',
   'Còn đủ 82 bia; một số bia bị đục bỏ vài dòng chữ ca ngợi chúa Trịnh theo lệnh triều Nguyễn năm 1840.',
   'Bản gốc: Di tích lịch sử và kiến trúc nghệ thuật Văn Miếu – Quốc Tử Giám, Hà Nội (hiện vật đặt tại chỗ)',
   'Bộ di vật gồm 82 tấm bia đá, mỗi bia ứng với một khoa thi tiến sĩ, khắc bài ký chữ Hán ghi lịch sử khoa thi và tên, quê quán người đỗ. Đợt đầu năm 1484, dưới thời Lê Thánh Tông, dựng 10 bia cho các khoa từ 1442 đến 1484; bia cuối cùng dựng năm 1780. Bài ký khoa Nhâm Tuất (1442) do Thân Nhân Trung soạn có câu nổi tiếng về hiền tài là nguyên khí quốc gia. Mỗi bia đặt trên lưng rùa đá; trán và diềm bia chạm rồng, hoa lá, và phong cách chạm khắc, thư pháp thay đổi theo từng giai đoạn, nên bộ bia vừa là tư liệu khoa cử vừa là chuỗi mẫu điêu khắc đá qua ba thế kỷ. Bộ bia được UNESCO ghi vào Chương trình Ký ức Thế giới năm 2010.

Bảo vật quốc gia: Quyết định số 53/QĐ-TTg ngày 14/01/2015 (đợt 3).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   '82 tấm bia đá dựng từ 1484 đến 1780 ở Văn Miếu, khắc tên người đỗ tiến sĩ qua 82 khoa thi thời Lê sơ, Mạc và Lê trung hưng.',
   '## 82 bia Tiến sĩ – những trang sử bằng đá

Giữa khuôn viên **Văn Miếu – Quốc Tử Giám** ở Hà Nội có hai dãy nhà bia, trong đó là 82 tấm bia đá đứng trên lưng rùa. Mỗi tấm bia ghi lại một khoa thi tiến sĩ, kèm tên tuổi và quê quán những người đỗ. Gộp lại, chúng là cuốn sổ vàng của nền khoa cử Đại Việt suốt hơn ba trăm năm.

### Từ ý tưởng đến tấm bia đầu tiên

Năm 1442, dưới thời vua Lê Thái Tông, triều đình mở khoa thi tiến sĩ và đặt lệ dựng bia ghi tên người đỗ. Nhưng phải đến **năm 1484**, vua **Lê Thánh Tông** mới cho dựng một lúc 10 tấm bia cho các khoa thi từ 1442 trở đi. Việc dựng bia tiếp tục qua thời Mạc và Lê trung hưng; tấm cuối cùng được dựng năm **1780**, ghi khoa thi năm 1779.

### "Hiền tài là nguyên khí quốc gia"

Tấm bia khoa Nhâm Tuất (1442) do Thân Nhân Trung soạn có câu được nhắc tới nhiều nhất: người tài là nguồn sức sống của đất nước, nước mạnh hay yếu tùy ở việc vun trồng nhân tài. Trên các bia còn có tên nhiều danh nhân quen thuộc:

- **Ngô Sĩ Liên**, đỗ khoa 1442, người soạn *Đại Việt sử ký toàn thư*;
- **Lê Quý Đôn**, nhà bác học thế kỷ 18;
- **Ngô Thì Nhậm**, đỗ khoa 1775, về sau giúp vua Quang Trung.

### Vết đục trên mặt đá

Nhìn kỹ, khách sẽ thấy vài tấm bia bị đục mất một số dòng. Đó là những câu ca ngợi chúa Trịnh, bị xóa theo lệnh của triều Nguyễn năm 1840. Nhờ còn bản khắc gỗ lưu ở Viện Nghiên cứu Hán Nôm, các nhà nghiên cứu đã đối chiếu và biết được nội dung bị đục.

### Nghệ thuật trên bia

Mỗi tấm bia là một tác phẩm riêng: rồng trên trán bia, hoa văn ở diềm, dáng rùa đội bia đều thay đổi theo từng thời kỳ. Vì vậy, đi dọc hai dãy bia cũng giống như đi qua lịch sử điêu khắc đá Việt Nam.

### Bản gốc đang ở đâu?

Toàn bộ 82 bia **vẫn ở nguyên vị trí** trong Di tích Văn Miếu – Quốc Tử Giám, Hà Nội. Bộ bia được UNESCO ghi danh Di sản tư liệu thế giới năm 2010 và được Thủ tướng công nhận **Bảo vật quốc gia** năm 2015. Bảo tàng DCSV giới thiệu qua hình ảnh và tư liệu.

### Nguồn tham khảo

- Cục Di sản văn hóa (dsvh.gov.vn): *Bảo vật quốc gia (bảng tra cứu)*
- Cổng Thông tin điện tử Chính phủ (xaydungchinhsach.chinhphu.vn): *Danh sách 357 bảo vật quốc gia*
- Báo Nhân Dân (special.nhandan.vn): *Những bảo vật quốc gia của Hà Nội*
- Tuổi Trẻ: *Bia tiến sĩ tại Văn Miếu - Quốc Tử Giám là Di sản tư liệu thế giới*
- Báo Nhân Dân: *Hỏi các nhà sử học*
- Tuổi Trẻ: *Bí mật những dòng chữ trên bia tiến sĩ bị đục bỏ*
- Báo Nhân Dân: *Bia đá "kể chuyện" kinh sử xưa*
- Báo Pháp luật Việt Nam: *Bia đá kể chuyện khoa cử ngàn năm*
- VnExpress: *12 bảo vật quốc gia mới*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-VN-0004',
   (SELECT id FROM zones WHERE code = 'VN'),
   'Cây đèn gốm thời Mạc của Đặng Huyền Thông',
   'Năm Diên Thành thứ 5 (1582), đời vua Mạc Mậu Hợp',
   'Gốm men lam xám (dòng gốm Đặng Huyền Thông)',
   'Gồm hai phần rời: phần trên cao 28,5 cm, đường kính 17 cm; phần dưới cao 46,5 cm, đường kính 22 cm',
   'Theo minh văn, đèn được cung tiến cho chùa Thanh Lan, xã Lai Khê, huyện Thanh Lâm (xứ Hải Dương xưa). Năm 1992 công an Hà Tĩnh thu giữ từ một vụ buôn bán cổ vật trái phép; năm 1993 bàn giao cho Bảo tàng Hà Tây',
   'Còn đủ hai phần lắp khít nhau; men phủ không đều theo đặc trưng của dòng gốm này.',
   'Bản gốc: Bảo tàng Hà Nội',
   'Cây đèn gồm hai phần rời lắp khít: phần trên hình trụ, miệng loe, chân hơi choãi; phần dưới chân rộng, eo thắt, miệng nhỏ có gờ để đặt phần trên, thân chia bốn khoang trang trí. Hoa văn in, đắp nổi gồm rồng cuộn trong ô tròn, mặt rồng, cánh sen, lá đề cách điệu và các băng hình học; men lam xám ngả màu cải úa, điểm vài chỗ màu cam sẫm. Vai đèn đắp nổi dòng chữ Hán "Hoàng đế vạn tuế, thiên hạ thái bình"; một con rồng cuộn quanh khoang chính ngậm ô tròn có chữ nổi "Thanh Lan tự". Minh văn 28 dòng khắc chìm xen trong thân rồng ghi tên những người cung tiến ở nhiều làng xã, và ghi người làm là Đặng Huyền Thông, xã Hùng Thắng, huyện Thanh Lâm, năm Diên Thành thứ 5 (1582). Đây là một trong những tác phẩm có niên đại và tác giả rõ ràng của dòng gốm men lam xám thời Mạc, loại đồ thờ cỡ lớn đòi hỏi kỹ thuật kiểm soát lửa và cốt gốm rất cao.

Bảo vật quốc gia: Quyết định số 2382/QĐ-TTg ngày 25/12/2015 (đợt 4).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Cây đèn thờ gốm men lam xám năm 1582, ghi rõ tên người làm là nghệ nhân Đặng Huyền Thông, tiêu biểu cho gốm thời Mạc.',
   '## Cây đèn gốm có "chữ ký" của nghệ nhân

Đồ gốm cổ hiếm khi cho ta biết ai đã làm ra nó. Cây đèn thờ này là một ngoại lệ đáng quý: trên thân đèn khắc rõ tên người thợ **Đặng Huyền Thông**, quê xã Hùng Thắng, huyện Thanh Lâm (vùng Nam Sách, Hải Dương ngày nay), và năm làm là **Diên Thành thứ 5 (1582)**, thời vua Mạc Mậu Hợp.

### Nhà Mạc và đồ thờ bằng gốm

Nhà Mạc (1527–1593) tuy tồn tại không lâu nhưng là thời kỳ Phật giáo và tín ngưỡng dân gian được phục hồi mạnh. Chùa, đình được xây dựng nhiều, kéo theo nhu cầu lớn về chân đèn, lư hương, mô hình tháp. Dòng **gốm men lam xám** gắn với gia đình Đặng Huyền Thông ra đời trong bối cảnh đó: men xanh lam dày, có chỗ ngả xám hoặc nâu vàng, cốt gốm nặng và chắc.

### Hình dáng và trang trí

Cây đèn gồm **hai phần rời** lắp khít với nhau:

- phần trên hình trụ, miệng loe, cao 28,5 cm;
- phần dưới chân choãi rộng, eo thắt, cao 46,5 cm.

Khắp thân đèn là rồng cuộn trong ô tròn, mặt rồng, cánh sen, lá đề. Ở vai đèn đắp nổi tám chữ Hán *"Hoàng đế vạn tuế, thiên hạ thái bình"*. Một con rồng lớn uốn quanh thân, miệng ngậm ô tròn ghi "Thanh Lan tự", tức chùa Thanh Lan, nơi cây đèn được dâng cúng.

### Một tấm "bia" bằng gốm

Xen giữa thân rồng là **28 dòng chữ khắc chìm**, liệt kê tên những người góp công đức ở nhiều thôn xã, từ một nhà sư tỳ khưu đến các cụ già trong làng. Nhờ những dòng này, cây đèn trở thành tư liệu về đời sống làng xã và Phật giáo thời Mạc, chứ không chỉ là một món đồ thờ đẹp. Các nhà nghiên cứu đã thống kê hơn 20 hiện vật ghi tên Đặng Huyền Thông, hiện nằm rải rác ở bảo tàng trong nước và nước ngoài.

### Hành trình trở về

Năm 1992, công an Hà Tĩnh chặn một xe tải chở cổ vật buôn lậu, trong đó có cây đèn này. Năm 1993, đèn được bàn giao cho Bảo tàng Hà Tây.

### Bản gốc đang ở đâu?

Bản gốc hiện thuộc **Bảo tàng Hà Nội**. Năm 2015, cây đèn được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua tư liệu.

### Nguồn tham khảo

- Cục Di sản văn hóa (dsvh.gov.vn): *Bảo vật quốc gia (bảng tra cứu)*
- Cổng Thông tin điện tử Chính phủ (xaydungchinhsach.chinhphu.vn): *Danh sách 357 bảo vật quốc gia*
- Cổng Thông tin điện tử Chính phủ (chinhphu.vn): *Quyết định số 2382/QĐ-TTg về việc công nhận bảo vật quốc gia*
- Tuổi Trẻ: *Bí ẩn người làm bảo vật quốc gia - Kỳ 3: Tác giả một dòng gốm đặc biệt*
- Báo Nhân Dân (special.nhandan.vn): *Những bảo vật quốc gia của Hà Nội*
- VietnamPlus: *Bảo vật Quốc gia - Lưu giữ lịch sử, văn hóa và ký ức cho ngàn đời*
- Bảo tàng Lịch sử Quốc gia (baotanglichsu.vn): *The grey-blue ceramic – a special ceramic of Mac dynasty (16th century) preserved in Vietnam National Museum of History*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-VN-0005',
   (SELECT id FROM zones WHERE code = 'VN'),
   'Tượng Phật nghìn mắt nghìn tay chùa Bút Tháp',
   'Năm Bính Thân (1656), thời Lê trung hưng',
   'Gỗ, sơn son thếp vàng',
   'Cao 370 cm, rộng ngang 210 cm, dày 115 cm (tính cả bệ); cánh tay xa nhất dang rộng 200 cm',
   'Tại chỗ: chùa Bút Tháp (Ninh Phúc tự), xã Đình Tổ, huyện Thuận Thành, tỉnh Bắc Ninh – nơi tượng được tạc để thờ',
   '',
   'Bản gốc: Chùa Bút Tháp, xã Đình Tổ, huyện Thuận Thành, tỉnh Bắc Ninh (hiện vật thờ tại chỗ)',
   'Tượng Quan Âm Thiên thủ thiên nhãn ngồi thiền trên tòa sen hồng, tòa sen đặt trên đầu một con rồng, dưới cùng là bệ kiểu tu di nhiều cấp; toàn bộ chia bốn phần: tượng, đài sen, bệ và vành tay phụ phía sau. Đầu tượng xếp nhiều tầng mặt (11 mặt chính và 2 mặt phụ theo hồ sơ của Cục Di sản), đỉnh là tượng A Di Đà nhỏ. Hai tay chắp trước ngực, hai tay đặt trên đùi, các cánh tay lớn tỏa ra từ lưng, sườn và vai trong nhiều thế ấn; phía sau là vòng tay nhỏ đặt rời, mỗi bàn tay chạm một con mắt. Bệ có hai dòng chữ Hán: dòng ghi năm tạc tượng mùa thu năm Bính Thân và dòng ghi người tạc là Trương tiên sinh, hiệu Thọ Nam, người Nam Đồng Giao. Tượng được xem là đỉnh cao của điêu khắc gỗ Phật giáo Việt Nam thế kỷ 17 và từng đạt giải đặc biệt tại triển lãm nghệ thuật Phật giáo quốc tế ở Ấn Độ năm 1958.

Bảo vật quốc gia: Quyết định số 1426/QĐ-TTg ngày 01/10/2012 (đợt 1).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Pho tượng gỗ sơn son thếp vàng tạc năm 1656 ở chùa Bút Tháp, với vòng tay nhỏ mỗi bàn tay một con mắt, kiệt tác điêu khắc thời Lê trung hưng.',
   '## Tượng Phật nghìn mắt nghìn tay chùa Bút Tháp

Giữa đồng bằng Kinh Bắc, ở chùa **Bút Tháp** (Thuận Thành, Bắc Ninh), có một pho tượng gỗ mà nhiều nhà nghiên cứu coi là đẹp nhất của điêu khắc Việt Nam thế kỷ 17: tượng **Quan Âm nghìn mắt nghìn tay**, người dân quen gọi là Phật Bà Quan Âm.

### Ai tạc và tạc khi nào?

Trên bệ tượng có hai dòng chữ Hán. Một dòng cho biết tượng làm xong vào một ngày tốt mùa thu năm **Bính Thân (1656)**. Dòng còn lại ghi tên người tạc: *Trương tiên sinh*, hiệu **Thọ Nam**, người Nam Đồng Giao. Đó là thời Lê trung hưng, khi vua Lê vẫn ở ngôi nhưng quyền hành ở Đàng Ngoài nằm trong tay chúa Trịnh.

### Một "vũ trụ" bằng gỗ

Tượng cao **3,7 m** tính cả bệ, rộng hơn 2 m, làm bằng gỗ phủ sơn son thếp vàng. Từ dưới lên:

- dưới cùng là bệ nhiều cấp và một con rồng đội tòa sen;
- giữa là Quan Âm ngồi thiền, hai tay chắp trước ngực, hai tay đặt trên đùi;
- từ lưng, vai tỏa ra 42 cánh tay lớn trong các thế ấn khác nhau;
- phía sau là một vòng tròn lớn gồm hàng trăm bàn tay nhỏ, **mỗi bàn tay có một con mắt**.

Đầu tượng xếp thành nhiều tầng mặt, trên cùng là một tượng Phật A Di Đà nhỏ. Hình ảnh nghìn mắt, nghìn tay tượng trưng cho lòng từ bi: Bồ Tát nhìn thấy mọi nỗi khổ và giơ tay cứu giúp khắp nơi.

### Vì sao được đánh giá cao?

Các cánh tay tròn, mềm, ngón thon như búp măng; vạt áo rủ xuống bệ uyển chuyển. Dù có rất nhiều chi tiết, bố cục vẫn cân đối và thống nhất. Năm 1958, pho tượng đoạt giải đặc biệt tại một triển lãm nghệ thuật Phật giáo quốc tế ở Ấn Độ.

### Bản gốc đang ở đâu?

Bản gốc **vẫn được thờ tại chùa Bút Tháp**, xã Đình Tổ, huyện Thuận Thành, tỉnh Bắc Ninh. Những pho tượng giống hệt mà khách có thể gặp ở các bảo tàng tại Hà Nội là bản sao. Năm 2012, tượng nằm trong đợt đầu tiên được công nhận **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua hình ảnh và tư liệu.

### Nguồn tham khảo

- Cổng Thông tin điện tử Chính phủ (vanban.chinhphu.vn): *Quyết định số 1426/QĐ-TTg về việc công nhận bảo vật quốc gia*
- Cục Di sản văn hóa (dsvh.gov.vn): *Bảo vật quốc gia (bảng tra cứu)*
- VnExpress: *Bốn bảo vật quốc gia trong ngôi chùa cổ ở Bắc Ninh*
- VnExpress: *Bí ẩn của pho tượng Phật chùa Bút Tháp*
- Báo Người Lao Động: *Khám phá bảo vật quốc gia Tượng Phật nghìn mắt nghìn tay*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-VN-0006',
   (SELECT id FROM zones WHERE code = 'VN'),
   'Bia Thủy Môn Đình',
   'Năm Cảnh Trị thứ 8 (1670), đời vua Lê Huyền Tông, thời Lê trung hưng',
   'Đá núi nguyên khối, màu xám xanh',
   'Theo Báo Lạng Sơn: cao 130 cm, rộng 84 cm, dày 25 cm, trán bia bán nguyệt cao 20 cm (số đo của tấm bia đặt trong nhà bia, xem phần nghi ngờ)',
   'Đình Thủy Môn, xứ Đồng Đăng, châu Văn Uyên xưa (nay thuộc thị trấn Đồng Đăng, huyện Cao Lộc, tỉnh Lạng Sơn), cách cửa khẩu Hữu Nghị khoảng 2 km',
   'Bia gốc còn nguyên vẹn, chữ sắc nét; được chuyển vào Bảo tàng tỉnh Lạng Sơn, tại di tích dựng phiên bản.',
   'Bản gốc: Bảo tàng tỉnh Lạng Sơn (bia gốc); tại di tích Thủy Môn Đình đặt một bản sao',
   'Bia hình khối chữ nhật, trán bán nguyệt, tạc từ đá núi nguyên khối màu xám xanh, chạm khắc trang trí công phu theo phong cách tạo hình thời Lê trung hưng. Tên bia "Thể tồn bi ký" viết chữ Hán cỡ lớn theo hàng ngang; hai bên thân bia khắc một đôi câu đối về việc trấn giữ đình Thủy Môn và cửa ải phương Nam. Toàn văn gồm 33 dòng, 869 chữ Hán kiểu chân phương, phân bố trên hai mặt, ghi công lao của Nguyễn Đình Lộc, phiên thần dòng thổ ty họ Nguyễn Đình, trong việc đoàn kết dân và giữ yên vùng biên. Giá trị đặc biệt nằm ở câu "Việt Nam hầu thiệt, Trấn Bắc ải quan" (cửa ngõ, yết hầu của nước Việt Nam, ải quan trấn giữ phương Bắc): hai chữ Việt Nam xuất hiện với nghĩa tên nước từ năm 1670, sớm hơn quốc hiệu chính thức năm 1804. Theo các nhà nghiên cứu, đây là một trong số rất ít di vật còn nguyên gốc mang hai chữ Việt Nam từ trước năm 1804.

Bảo vật quốc gia: Quyết định số 53/QĐ-TTg ngày 14/01/2015 (đợt 3).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Tấm bia đá dựng năm 1670 ở Đồng Đăng, Lạng Sơn, mang câu "Việt Nam hầu thiệt", một trong rất ít di vật gốc có hai chữ Việt Nam trước năm 1804.',
   '## Bia Thủy Môn Đình – hai chữ "Việt Nam" nơi địa đầu

Cách cửa khẩu Hữu Nghị (Lạng Sơn) khoảng 2 km có một nhà bia nhỏ tựa lưng vào núi. Tấm bia đặt trong đó là bản sao; bản gốc, dựng năm **1670**, đang được giữ ở Bảo tàng tỉnh Lạng Sơn. Đó là **bia Thủy Môn Đình**, nổi tiếng vì mang hai chữ *Việt Nam* từ hơn ba thế kỷ trước.

### Người dựng bia

Năm Cảnh Trị thứ 8 (1670), dưới thời vua Lê Huyền Tông, **Nguyễn Đình Lộc** cho dựng tấm bia này ở đình Thủy Môn, thuộc xứ Đồng Đăng, châu Văn Uyên xưa. Họ Nguyễn Đình là một trong bảy dòng họ thổ ty lớn của xứ Lạng, được triều Lê trung hưng giao trấn giữ biên giới và đón tiếp sứ thần hai nước. Ngôi đình là nơi dòng họ phiên thần ấy làm việc, coi giữ vùng biên. Khi tình hình vùng biên đã yên ổn, Nguyễn Đình Lộc cho khắc bia ghi lại việc mình làm để nhắc con cháu đoàn kết, giữ gìn biên cương.

### Tấm bia trông như thế nào?

- Bia làm từ một khối đá núi màu xám xanh, trán bia hình bán nguyệt.
- Phía trên khắc tên bia bằng chữ Hán cỡ lớn, đặt theo hàng ngang.
- Hai bên thân bia là một đôi câu đối nói về việc giữ đình Thủy Môn và khóa chặt cửa ải.
- Hai mặt bia khắc tổng cộng **33 dòng, 869 chữ Hán**, nét chữ rõ và đều.

### Vì sao hai chữ "Việt Nam" quan trọng?

Trong bài văn có câu *"Việt Nam hầu thiệt, Trấn Bắc ải quan"*, ý nói vùng đất này giữ vai trò cổ họng, cửa ngõ của nước Việt Nam và là cửa ải canh giữ biên giới phía Bắc. Nhiều người vẫn nghĩ tên Việt Nam chỉ xuất hiện khi vua Gia Long đặt quốc hiệu năm **1804**. Tấm bia cho thấy hai chữ này đã được dùng với nghĩa tên đất nước từ năm 1670, ngay tại vùng địa đầu. Các nhà nghiên cứu xếp bia vào nhóm rất ít di vật còn nguyên gốc có hai chữ Việt Nam từ trước năm 1804.

### Bản gốc đang ở đâu?

Bia gốc đang được lưu giữ tại **Bảo tàng tỉnh Lạng Sơn**. Tại di tích Thủy Môn Đình ở thị trấn Đồng Đăng (huyện Cao Lộc) có dựng một phiên bản để khách tham quan. Năm 2015, bia được Thủ tướng Chính phủ công nhận là **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu hiện vật qua tư liệu.

### Nguồn tham khảo

- Cục Di sản văn hóa (dsvh.gov.vn): *Bảo vật quốc gia (bảng tra cứu)*
- Cổng Thông tin điện tử Chính phủ (xaydungchinhsach.chinhphu.vn): *Danh sách 357 bảo vật quốc gia*
- Cục Di sản văn hóa (dsvh.gov.vn): *Địa điểm Thủy Môn Đình, tỉnh Lạng Sơn*
- VnExpress: *Bia Thủy Môn Đình, dấu ấn chủ quyền nơi phên dậu tổ quốc*
- Báo và Phát thanh, Truyền hình Lạng Sơn: *Tích cực phát huy giá trị di tích Thủy Môn Đình*
- VnExpress: *12 bảo vật quốc gia mới*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-VN-0007',
   (SELECT id FROM zones WHERE code = 'VN'),
   'Trống đồng Cảnh Thịnh',
   'Năm Cảnh Thịnh thứ 8 (1800), thời Tây Sơn',
   'Đồng, đúc bằng khuôn sáp',
   'Cao 37,4 cm, đường kính mặt 49 cm, nặng 32 kg',
   'Chùa Linh Ứng (chùa Nành), xã Ninh Hiệp, huyện Gia Lâm, Hà Nội – nơi trống được đúc để thờ',
   'Nguyên vẹn, đang trưng bày tại Bảo tàng Lịch sử Quốc gia.',
   'Bản gốc: Bảo tàng Lịch sử Quốc gia, Hà Nội (số hiệu LSb.18248)',
   'Trống mô phỏng dáng trống da truyền thống: thân hình trụ hơi phình giữa, hai mặt, thân trống đồng thời là tang trống, khác hẳn trống Đông Sơn (Heger I) hay trống Mường (Heger II) có các phần mặt, tang, thân, chân rõ rệt. Mặt trống cong như chỏm cầu, chính giữa nổi hai vòng tròn đồng tâm, có thể là biến thể của ngôi sao giữa mặt trống Đông Sơn. Thân chia ba phần bằng hai đường gờ nổi, gắn bốn vòng tròn đều nhau; hoa văn gồm đầu đinh, lá đề, chữ T, băng trên đúc tứ linh (long, ly, quy, phượng), băng dưới đúc long mã đội Hà đồ và rùa thần đội Lạc thư, các con vật được cách điệu từ lá hóa rồng, lá hóa hổ phù. Minh văn chữ Hán trên thân, trong đó một đoạn 222 chữ, cho biết dân xã Phù Ninh góp đồng đúc trống vào năm Cảnh Thịnh thứ 8 (1800) để ghi công bà Nguyễn Thị Lộc đã cúng tiền dựng chùa Linh Ứng năm Vĩnh Hựu thứ 2 (1736) đời Lê Ý Tông.

Bảo vật quốc gia: Quyết định số 1426/QĐ-TTg ngày 01/10/2012 (đợt 1).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Chiếc trống đồng độc bản đúc năm 1800 thời Tây Sơn, mô phỏng dáng trống da, trang trí tứ linh và Hà đồ – Lạc thư.',
   '## Trống đồng Cảnh Thịnh – tiếng vọng nghìn năm thời Tây Sơn

Nhắc tới trống đồng, người ta thường nghĩ ngay tới trống Đông Sơn hơn hai nghìn năm tuổi. Nhưng truyền thống đúc trống không dừng lại ở đó. Năm **1800**, dưới triều vua Cảnh Thịnh (con vua Quang Trung), dân một làng ven Thăng Long đã đúc một chiếc trống đồng rất khác: **trống Cảnh Thịnh**.

### Một chiếc trống "giả" trống da

Trống cao **37,4 cm**, đường kính mặt **49 cm**, nặng khoảng 32 kg, được đúc bằng kỹ thuật khuôn sáp. Thay vì dáng trống Đông Sơn với mặt rộng, tang phình và chân choãi, người thợ lại mô phỏng **chiếc trống da** quen thuộc ở đình chùa: thân hình trụ hơi phình ở giữa, mặt trống cong nhẹ, giữa mặt có hai vòng tròn nổi. Vì thế đây là chiếc trống độc nhất trong sưu tập trống đồng Việt Nam.

### Hoa văn mang triết lý phương Đông

Thân trống chia ba phần bằng hai đường gờ nổi. Trên đó đúc nổi:

- **tứ linh** (rồng, lân, rùa, phượng), biểu tượng của thái bình, thịnh trị;
- **long mã đội Hà đồ** và **rùa thần đội Lạc thư**, hai hình tượng gốc của Kinh Dịch;
- các họa tiết đầu đinh, lá đề, chữ T; nhiều con vật được cách điệu từ cành lá.

Các nhà nghiên cứu thấy ở đây cả nét kế thừa nghệ thuật Lý – Trần – Lê lẫn dấu hiệu báo trước phong cách trang trí của thời Nguyễn sau này.

### Chiếc trống kể chuyện

Trên thân trống có minh văn chữ Hán, trong đó một đoạn dài 222 chữ giải thích lý do đúc trống. Năm 1736, bà **Nguyễn Thị Lộc** đã bỏ tiền xây dựng chùa Linh Ứng (nay là chùa Nành, xã Ninh Hiệp, Gia Lâm, Hà Nội). Để ghi nhớ công đức ấy, năm Cảnh Thịnh thứ 8, dân xã Phù Ninh cùng góp tiền đúc trống và đồ thờ, nhắc con cháu đời sau.

### Ý nghĩa

Vương triều Tây Sơn chỉ tồn tại hơn hai mươi năm nên để lại khá ít di vật mỹ thuật. Chiếc trống vì vậy rất quý: nó cho thấy nghề đúc đồng và tục dùng trống đồng của người Việt vẫn tiếp nối sau hai thiên niên kỷ.

### Bản gốc đang ở đâu?

Bản gốc đang được lưu giữ và trưng bày tại **Bảo tàng Lịch sử Quốc gia** (Hà Nội). Năm 2012, trống nằm trong đợt đầu tiên được công nhận **Bảo vật quốc gia**. Bảo tàng DCSV giới thiệu qua hình ảnh và tư liệu.

### Nguồn tham khảo

- Cổng Thông tin điện tử Chính phủ (vanban.chinhphu.vn): *Quyết định số 1426/QĐ-TTg về việc công nhận bảo vật quốc gia*
- Cục Di sản văn hóa (dsvh.gov.vn): *Bảo vật quốc gia (bảng tra cứu)*
- Bảo tàng Lịch sử Quốc gia (baotanglichsu.vn): *The Canh Thinh bronze drum (Lsb.18248)*
- Bảo tàng Lịch sử Quốc gia (baotanglichsu.vn): *Canh Thinh bronze drum – the echo from thousand years*
- Bảo tàng Lịch sử Quốc gia (baotanglichsu.vn): *The Canh Thinh Drum*
- VnExpress: *Bảo vật Quốc gia độc đáo*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now());
UPDATE zones SET next_seq = 7 WHERE code = 'VN';

-- ===== HT – Hoàng triều =====
UPDATE zones SET description = 'Năm 1802, sau khi đánh bại nhà Tây Sơn và thống nhất đất nước, Nguyễn Ánh lên ngôi ở Phú Xuân, lấy niên hiệu Gia Long, mở ra triều Nguyễn – vương triều quân chủ cuối cùng của Việt Nam. Năm 1804 nhà vua đặt quốc hiệu Việt Nam. Thay vì về Thăng Long hay ở lại Gia Định, Gia Long giữ kinh đô ở Phú Xuân, cho đo đạc mở rộng từ năm 1803, dời dân tám xã và khởi công xây Kinh thành Huế năm 1805.

Vua Minh Mạng (trị vì từ năm 1820) là người củng cố bộ máy nhà nước mạnh mẽ nhất. Qua hai đợt cải cách năm 1831 và 1832, ông bãi bỏ Bắc thành, Gia Định thành cùng các trấn, chia lại cả nước thành 30 tỉnh và phủ Thừa Thiên, đặt quan lại do triều đình trực tiếp bổ nhiệm. Nhiều trọng khí của triều đại như ấn vàng Hoàng đế chi bảo (1823) và Cửu đỉnh (1835–1837) cũng ra đời trong thời gian này.

Ngày 1/9/1858, liên quân Pháp – Tây Ban Nha nổ súng tấn công Đà Nẵng, mở đầu cuộc xâm lược kéo dài nhiều thập kỷ. Quân dân Đà Nẵng cầm chân đối phương đến năm 1860, nhưng triều đình dần mất Nam Kỳ rồi phải chịu sự bảo hộ của Pháp. Sau khi Kinh thành Huế thất thủ năm 1885, vua Hàm Nghi cùng phe chủ chiến của Tôn Thất Thuyết rút lên thành Tân Sở (Quảng Trị) và ngày 13/7/1885 ban Chiếu Cần Vương, khơi dậy hàng trăm cuộc khởi nghĩa của sĩ phu và nhân dân. Năm 1888 Hàm Nghi bị bắt, đầu năm 1889 bị đày sang Algérie.

Đầu thế kỷ 20, tinh thần chống Pháp vẫn còn ngay trong hoàng cung. Vua Thành Thái bị chính quyền thực dân ép thoái vị năm 1907 và đưa đi quản thúc; con trai ông lên ngôi khi mới tám tuổi, lấy niên hiệu Duy Tân. Năm 1916, vua Duy Tân bí mật tham gia kế hoạch khởi nghĩa cùng Thái Phiên, Trần Cao Vân; việc bại lộ, hai cha con bị đày ra đảo Réunion.

Ngày 30/8/1945, trong cao trào Cách mạng tháng Tám, vua Bảo Đại tuyên bố thoái vị và trao ấn, kiếm cho đại diện chính quyền cách mạng tại Ngọ Môn, khép lại 143 năm của triều Nguyễn. Khu Hoàng triều giới thiệu những hiện vật gắn với quyền lực, văn hóa và số phận của vương triều ấy: từ ấn vàng, ngai vua, đỉnh đồng, súng thần công đến kho mộc bản và châu bản nay đã được UNESCO ghi danh.'
  WHERE code = 'HT';

INSERT INTO artifacts (code, zone_id, name, dating, material, dimensions, discovery_place,
  conservation_status, storage_location, expert_description, status, created_by, summary,
  public_description, editor_id, submitted_at, published_at) VALUES
  ('DCSV-HT-0001',
   (SELECT id FROM zones WHERE code = 'HT'),
   'Cửu đỉnh (chín đỉnh đồng) triều Nguyễn',
   'Năm 1835–1837, thời vua Minh Mạng',
   'Đồng',
   'Bộ 9 đỉnh, mỗi đỉnh cao trung bình khoảng 2,3 m, nặng khoảng 1,9–2,6 tấn (trọng lượng khắc trên đỉnh từ 3.201 đến 4.307 cân ta)',
   'Đúc tại Huế theo lệnh vua Minh Mạng; đặt trước sân Thế Miếu (sau Hiển Lâm Các) trong Hoàng thành Huế từ khi đúc xong đến nay',
   'Còn nguyên vẹn, đặt ngoài trời tại vị trí gốc; được vệ sinh định kỳ bằng thủ công, không dùng hóa chất. Những bản đúc nổi trên Cửu đỉnh được UNESCO ghi danh Di sản tư liệu Ký ức thế giới khu vực châu Á – Thái Bình Dương ngày 8/5/2024.',
   'Bản gốc: Trung tâm Bảo tồn Di tích Cố đô Huế (sân Thế Miếu, Hoàng thành Huế; danh mục Bảo vật quốc gia ghi thuộc Bảo tàng Cổ vật Cung đình Huế)',
   'Chín đỉnh có chung kiểu dáng: thân bầu tròn, cổ thắt, miệng loe, hai quai trên miệng và ba chân đỡ dưới bầu. Phần cổ mỗi đỉnh khắc năm đúc (Minh Mạng thứ 16, 1835) và trọng lượng riêng, thân đỉnh mang 17 hình đúc nổi cùng một ô chữ tên đỉnh, tổng cộng 162 hình. Đề tài gồm thiên văn (mặt trời, mặt trăng, sấm, mây), sông núi, cửa biển, động thực vật, binh khí và phương tiện giao thông của nước Việt đầu thế kỷ 19, có thể xem như một bộ địa chí bằng hình. Tên chín đỉnh (Cao, Nhân, Chương, Anh, Nghị, Thuần, Tuyên, Dụ, Huyền) ứng với thụy hiệu các vua; Cao đỉnh thờ vua Gia Long đặt ở giữa và nhích lên trước tám đỉnh còn lại. Mỗi đỉnh cần khoảng 60 lò nấu đồng góp lại để đúc, cho thấy trình độ luyện kim rất cao của thợ đúc Huế.

Bảo vật quốc gia: Quyết định số 1426/QĐ-TTg ngày 01/10/2012 (đợt 1).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Chín đỉnh đồng vua Minh Mạng cho đúc năm 1835–1837, mang 162 hình đúc nổi về đất nước, đặt trước Thế Miếu trong Hoàng thành Huế.',
   '## Cửu đỉnh – bộ địa chí bằng đồng của triều Nguyễn

Bước vào sân Thế Miếu trong Hoàng thành Huế, du khách sẽ gặp chín chiếc đỉnh đồng to lớn xếp thành hàng ngang. Đó là **Cửu đỉnh**, bộ trọng khí do vua **Minh Mạng** ra lệnh đúc từ cuối năm 1835 và hoàn thành năm 1837. Suốt gần hai thế kỷ, chín đỉnh chưa từng rời khỏi chỗ đặt ban đầu và cũng chưa phải sửa chữa chi tiết nào.

### Vì sao lại là chín chiếc đỉnh?

Trong quan niệm phương Đông, đỉnh là vật tượng trưng cho quyền lực và sự bền vững của một vương triều. Vua Minh Mạng đặt tên mỗi đỉnh bằng một chữ, và các chữ ấy về sau trở thành thụy hiệu của các vua Nguyễn:

- **Cao đỉnh** dành cho vua Gia Long, người lập triều, được đặt ở giữa và nhích lên phía trước;
- **Nhân đỉnh** ứng với chính vua Minh Mạng, **Chương đỉnh** với vua Thiệu Trị, **Anh đỉnh** với vua Tự Đức;
- các đỉnh Nghị, Thuần, Tuyên lần lượt gắn với Kiến Phúc, Đồng Khánh, Khải Định;
- riêng **Dụ đỉnh** và **Huyền đỉnh** chưa ứng với vị vua nào.

### Một bức tranh toàn cảnh đất nước

Điều làm Cửu đỉnh trở nên đặc biệt là **162 hình đúc nổi** trên thân. Mỗi đỉnh mang 17 hình cùng một ô chữ ghi tên. Người xem có thể tìm thấy mặt trời, mặt trăng, mây, sấm; các dòng sông như sông Hương, sông Hồng, sông Cửu Long; những vùng biển, cửa biển, núi non; rồi cây lúa, cây mít, con cọp, cá voi, thuyền buồm và cả khẩu đại bác. Có tới 90 hình là động vật và thực vật của Việt Nam. Vì thế giới nghiên cứu ví Cửu đỉnh như một cuốn *địa chí bằng hình ảnh* của đất nước thống nhất đầu thế kỷ 19.

### Kỳ công của thợ đúc Huế

Mỗi đỉnh cao trung bình khoảng 2,3 m và nặng từ gần 2 tấn đến hơn 2,5 tấn. Để đúc một chiếc, thợ phải góp đồng nấu từ khoảng 60 lò cùng lúc, mỗi lò chỉ chứa vài chục cân. Các hình chạm sắc nét đến nay vẫn đọc được rõ ràng.

### Bản gốc đang ở đâu?

Cả chín đỉnh vẫn đứng ngoài trời tại **sân Thế Miếu, Hoàng thành Huế**, do **Trung tâm Bảo tồn Di tích Cố đô Huế** trực tiếp trông coi. Cửu đỉnh được công nhận **Bảo vật quốc gia** ngay đợt đầu tiên năm 2012, và năm 2024 những bản đúc nổi trên đỉnh được UNESCO ghi danh là di sản tư liệu khu vực châu Á – Thái Bình Dương. Bản trưng bày tại DCSV chỉ là phần giới thiệu bằng hình ảnh và tư liệu.

### Nguồn tham khảo

- Cổng Thông tin điện tử Chính phủ (xaydungchinhsach.chinhphu.vn): *DANH SÁCH 357 BẢO VẬT QUỐC GIA*
- Báo Văn hóa: *Tác phẩm trên Cửu đỉnh tạc khắc những gì?*
- Tuổi Trẻ: *Bản đúc trên cửu đỉnh Huế là độc đáo và duy nhất*
- VietnamPlus (TTXVN): *Khám phá Cửu đỉnh Hoàng cung Huế – Di sản Tư liệu Thế giới*
- Nhân Dân: *Chăm nom vẻ đẹp nước nhà trên Cửu đỉnh*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-HT-0002',
   (SELECT id FROM zones WHERE code = 'HT'),
   'Ấn vàng "Hoàng đế chi bảo"',
   'Ngày 15/3/1823 (mùng 4 tháng 2 năm Minh Mạng thứ 4)',
   'Vàng ròng (vàng "thập thành")',
   'Cao 10,4 cm, mặt ấn vuông khoảng 13,8 × 13,7 cm, nặng 10,78 kg (khắc 280 lạng 9 chỉ 2 phân)',
   'Đúc tại kinh đô Huế; năm 1945 được vua Bảo Đại trao cho chính quyền cách mạng, năm 1953 bị đưa sang Pháp; xuất hiện trong danh mục đấu giá của hãng Millon (Paris) năm 2022 và hồi hương ngày 18/11/2023',
   'Nguyên vẹn; đang được trưng bày cho công chúng tại Bảo tàng Hoàng gia Nam Hồng (theo Tiền Phong, tháng 8/2026).',
   'Bản gốc: Bảo tàng Hoàng gia Nam Hồng (bảo tàng tư nhân), Từ Sơn, tỉnh Bắc Ninh; phối hợp với Bảo tàng Lịch sử quốc gia trong bảo vệ và phát huy giá trị',
   'Ấn đúc bằng vàng ròng, núm ấn tạo hình rồng năm móng uốn mình, biểu tượng của quyền lực hoàng đế. Mặt ấn hình vuông khắc nổi bốn chữ triện 皇帝之寶 (Hoàng đế chi bảo). Hai bên thân ấn có hai dòng chữ Hán: một dòng ghi ấn được làm vào ngày lành mùng 4 tháng 2 năm Minh Mạng thứ 4 (15/3/1823), dòng kia ghi chất liệu vàng mười và trọng lượng 280 lạng 9 chỉ 2 phân. Theo Khâm định Đại Nam hội điển sự lệ, ấn dùng trong các việc lớn của nhà nước như khánh tiết, ban ân, xá tội, tuần du và gửi quốc thư ra nước ngoài. Đây được xem là chiếc kim bảo lớn và đẹp nhất trong hệ thống ấn tỷ triều Nguyễn.

Bảo vật quốc gia: Quyết định số 1712/QĐ-TTg ngày 31/12/2024 (đợt 13).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Ấn vàng nặng 10,78 kg đúc năm 1823 thời Minh Mạng, biểu tượng quyền lực tối cao của triều Nguyễn, được Bảo Đại trao lại năm 1945 và hồi hương năm 2023.',
   '## Ấn vàng "Hoàng đế chi bảo" – chiếc ấn của thời khắc chuyển giao

Trong hệ thống kim bảo tỷ mà các vua Nguyễn cho chế tác, **"Hoàng đế chi bảo"** (bảo vật của hoàng đế) được giới nghiên cứu xếp vào hàng lớn và đẹp nhất. Ấn được đúc bằng vàng ròng vào ngày 15/3/1823, năm thứ tư đời vua **Minh Mạng**, nặng 10,78 kg.

### Chiếc ấn trông như thế nào?

- Núm ấn là một con **rồng năm móng** uốn mình, hình tượng chỉ dành cho hoàng đế.
- Mặt ấn vuông, mỗi cạnh chừng 13,7–13,8 cm, khắc bốn chữ triện *Hoàng đế chi bảo*.
- Hai bên thân ấn khắc chữ Hán ghi ngày đúc và trọng lượng, nên người xem có thể đối chiếu ngay trên hiện vật.

Ấn được dùng trong những việc hệ trọng nhất của triều đình: lễ lớn, ban ân, xá tội, vua đi tuần thú các địa phương, hay gửi thư cho nước ngoài.

### Từ Ngọ Môn đến Paris

Ngày **30/8/1945**, khi tuyên bố thoái vị trước Ngọ Môn, vua **Bảo Đại** chọn chính chiếc ấn này cùng một thanh bảo kiếm để trao cho chính quyền cách mạng. Nhà sử học Trần Huy Liệu nhận ấn kiếm và đưa ra Hà Nội kịp trước ngày **2/9/1945**. Trong những năm kháng chiến, ấn bị cất giấu rồi thất lạc; năm 1952 người Pháp trao lại cho Bảo Đại khi ông làm Quốc trưởng, và năm 1953 ấn theo Nam Phương Hoàng hậu sang Pháp.

### Hành trình trở về

Tháng 10/2022, chiếc ấn xuất hiện trong danh mục một phiên đấu giá của hãng Millon ở Paris. Cục Di sản văn hóa cùng nhiều bộ ngành đã vào cuộc đàm phán. Sau hơn một năm, doanh nhân Nguyễn Thế Hồng (Bảo tàng Hoàng gia Nam Hồng) đứng ra thực hiện thủ tục tài chính, với giá 6,1 triệu euro. Lễ chuyển giao diễn ra ngày 16/11/2023 tại Đại sứ quán Việt Nam ở Pháp, và sáng **18/11/2023** ấn về đến Việt Nam. Theo thỏa thuận với Cục Di sản văn hóa, nếu sau này bảo tàng không còn nhu cầu giữ ấn thì chỉ được chuyển giao cho Nhà nước.

### Bản gốc đang ở đâu?

Ấn hiện được lưu giữ và trưng bày tại **Bảo tàng Hoàng gia Nam Hồng, Từ Sơn, Bắc Ninh** – một bảo tàng tư nhân – với sự phối hợp chuyên môn của Bảo tàng Lịch sử quốc gia. Ngày 31/12/2024, ấn được công nhận là **Bảo vật quốc gia** trong đợt 13.

### Nguồn tham khảo

- Cổng Thông tin điện tử Chính phủ (xaydungchinhsach.chinhphu.vn): *DANH SÁCH 357 BẢO VẬT QUỐC GIA*
- Báo Văn hóa: *Ấn vàng “Hoàng đế chi bảo” là bảo vật quốc gia*
- Nhân Dân: *Ấn vàng “Hoàng đế chi bảo” hồi hương*
- Báo Thế giới & Việt Nam: *Chính thức chuyển giao ấn vàng Hoàng đế chi bảo từ Pháp về Việt Nam sau một năm đàm phán hồi hương*
- Tiền Phong: *Nhìn cận ấn vàng triều Nguyễn gần 11 kg*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-HT-0003',
   (SELECT id FROM zones WHERE code = 'HT'),
   'Ngai vua triều Nguyễn (điện Thái Hòa)',
   'Triều Nguyễn (1802–1945); thế kỷ 19',
   'Gỗ, sơn son thếp vàng',
   'Ngai cao 101 cm, rộng 72 cm, dài 87 cm; đế dài 118 cm, rộng 90 cm, cao 20 cm; nặng khoảng 60 kg',
   'Đặt tại điện Thái Hòa, Hoàng thành Huế, từ thời Nguyễn đến nay (số đăng ký TH 25 – ĐM 04)',
   'Ngày 24/5/2025 bị một khách tham quan leo lên và bẻ gãy tay ngai bên trái thành 14 mảnh. Sau khi phục chế bằng gỗ đồng chất, sơn ta và vàng thật, ngai được đưa về lại điện Thái Hòa ngày 4/6/2026, nay đặt trong vách kính cường lực có camera giám sát.',
   'Bản gốc: Trung tâm Bảo tồn Di tích Cố đô Huế (trưng bày tại điện Thái Hòa, Đại Nội Huế; danh mục Bảo vật quốc gia ghi Bảo tàng Cổ vật Cung đình Huế)',
   'Ngai làm bằng gỗ, toàn thân sơn son, các chi tiết trang trí thếp vàng. Thân ngai có bốn trụ nối đế với vòng lưng và tay ngai; lưng ngai chạm nổi đề tài ''long hàm thọ'' (rồng ngậm chữ Thọ), tay ngai uốn vòng cung, điểm tay chạm lộng đề tài ''lá hóa dơi'', hai đầu tay chạm đầu rồng vươn về phía trước. Đế ngai hình chữ nhật, phần nối đế và chân chia ô vuông và chữ nhật xen kẽ, lót kính, viền hoa văn chạm lộng; bốn chân tạo dáng chân quỳ. Rồng là đồ án chủ đạo, được thể hiện với thần thái oai vệ khác với rồng trên kiến trúc và đồ ngự dụng cùng thời. Phía trên ngai có bửu tán gỗ thếp vàng.

Bảo vật quốc gia: Quyết định số 2382/QĐ-TTg ngày 25/12/2015 (đợt 4).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Chiếc ngai gỗ sơn son thếp vàng trong điện Thái Hòa, nơi các vua Nguyễn đăng quang và thiết triều, là ngai vàng độc bản còn lại tại vị trí gốc.',
   '## Ngai vua triều Nguyễn – chỗ ngồi của quyền lực

Giữa điện Thái Hòa trong Đại Nội Huế, dưới một chiếc bửu tán chạm rồng thếp vàng, là **chiếc ngai của các vua Nguyễn**. Đây là nơi nhà vua ngồi trong lễ đăng quang, các buổi Đại triều, khi tiếp sứ thần nước ngoài hay mừng lễ Vạn thọ (sinh nhật vua). Từ khi triều Nguyễn được thiết lập đến lúc kết thúc năm 1945, ngai gần như luôn ở nguyên chỗ cũ.

### Một tác phẩm điêu khắc gỗ

Ngai không quá lớn: cao khoảng 1 m, rộng 72 cm, đặt trên một bệ gỗ dài hơn 1,1 m. Thế nhưng mỗi phần đều được chạm trổ công phu:

- **Lưng ngai** chạm nổi hình rồng ngậm chữ Thọ, mong cầu sự trường tồn của vương triều.
- **Tay ngai** uốn cong, đầu tay là hai **đầu rồng** vươn ra phía trước, chỗ gần tay chạm hình lá cách điệu thành dơi – biểu tượng của phúc.
- **Đế ngai** chia ô vuông và ô chữ nhật xen nhau, có lót kính, bốn chân kiểu *chân quỳ*.

Toàn bộ được **sơn son thếp vàng**, nên dù chỉ là gỗ, chiếc ngai vẫn rực rỡ dưới ánh đèn của điện Thái Hòa.

### Sự cố năm 2025 và lần phục chế

Ngày 24/5/2025, một người khách đã vượt rào, ngồi lên ngai và bẻ gãy tay ngai bên trái thành 14 mảnh. Sự việc gây chấn động dư luận và khiến ngành di sản phải xem lại cách bảo vệ bảo vật. Các chuyên gia đã làm sạch, xử lý mối mọt, ghép lại từng mảnh vỡ bằng gỗ cùng loại, rồi phục hồi lớp sơn ta và vàng thật theo kỹ thuật truyền thống. Ngày 4/6/2026, ngai được đưa về lại bục rồng ở trung tâm điện Thái Hòa, nay có vách kính cường lực và camera bảo vệ.

### Bản gốc đang ở đâu?

Ngai gốc đang được trưng bày tại **điện Thái Hòa, Đại Nội Huế**, do **Trung tâm Bảo tồn Di tích Cố đô Huế** quản lý. Hiện vật được công nhận **Bảo vật quốc gia** năm 2015. Câu chuyện của chiếc ngai cũng nhắc mỗi khách tham quan rằng di sản chỉ còn khi mọi người cùng giữ gìn.

### Nguồn tham khảo

- Cổng Thông tin điện tử Chính phủ (chinhphu.vn): *Quyết định số 2382/QĐ-TTg của Thủ tướng Chính phủ: Về việc công nhận bảo vật quốc gia*
- Cổng Thông tin điện tử Chính phủ (xaydungchinhsach.chinhphu.vn): *DANH SÁCH 357 BẢO VẬT QUỐC GIA*
- Bộ Văn hóa, Thể thao và Du lịch (bvhttdl.gov.vn): *UBND thành phố Huế báo cáo Thủ tướng và Bộ VHTTDL vụ việc xâm hại làm hư hỏng Ngai vàng triều Nguyễn*
- Đại Đoàn Kết: *Ngai vua triều Nguyễn bị phá hoại là hiện vật gốc, độc bản*
- VietnamPlus (TTXVN): *Bảo tồn tối đa yếu tố gốc khi phục chế Bảo vật quốc gia “Ngai vua triều Nguyễn”*
- Tuổi Trẻ: *Ngai vàng triều Nguyễn về lại điện Thái Hòa*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-HT-0004',
   (SELECT id FROM zones WHERE code = 'HT'),
   'Ngai hoàng đế Duy Tân',
   'Đầu thế kỷ 20 (chế tác cho lễ đăng quang năm 1907)',
   'Gỗ dổi, sơn son thếp vàng',
   'Cao 94,3 cm, dài 50,5 cm, rộng 62,2 cm',
   'Đặc chế tại Huế cho lễ đăng quang của vua Duy Tân (5/9/1907); trước năm 2024 được cất giữ trong kho cổ vật của Bảo tàng Cổ vật Cung đình Huế',
   'Một số chi tiết có dấu hiệu hư hỏng do đặc tính gỗ và tác động môi trường; từ năm 2025 được trưng bày trong tủ kính cường lực tại điện Long An.',
   'Bản gốc: Bảo tàng Cổ vật Cung đình Huế (điện Long An), Trung tâm Bảo tồn Di tích Cố đô Huế',
   'Ngai gỗ dổi cỡ nhỏ, được đặc chế cho vị vua lên ngôi khi mới 7 tuổi, nhưng vẫn tuân theo điển chế chế tác đồ ngự dụng của triều đình. Đồ án chủ đạo là rồng năm móng: đỉnh ngai có hình mặt trời với năm tia lửa, tay và lưng ngai được nối bằng hai hình rồng, giữa lưng là hai chữ Thọ cách điệu. Ở điểm tì tay, đầu rồng ngẩng cao, nét chạm giản dị mà chắc khỏe; phần bệ chạm nổi rồng kết hợp chim phượng, xen dơi, hoa lá, mây và ngọc. Mặt ngai sơn son, các đường chỉ thếp vàng, kết hợp kỹ thuật chạm nổi và chạm lộng, tiêu biểu cho mỹ thuật Nguyễn đầu thế kỷ 20.

Bảo vật quốc gia: Quyết định số 1712/QĐ-TTg ngày 31/12/2024 (đợt 13).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Chiếc ngai nhỏ bằng gỗ dổi sơn son thếp vàng, đặc chế cho vua Duy Tân lên ngôi năm 1907 khi mới 7 tuổi; vị vua sau này bị đày vì chống Pháp.',
   '## Ngai hoàng đế Duy Tân – chiếc ngai của một vị vua nhỏ tuổi

Ngày 5/9/1907, một cậu bé bảy tuổi tên **Vĩnh San** được đưa lên ngôi, lấy niên hiệu **Duy Tân**. Cha cậu là vua **Thành Thái** vừa bị chính quyền thực dân ép thoái vị. Ngai vàng ở điện Thái Hòa quá lớn so với vóc người của vị vua nhỏ, nên triều đình cho **đặc chế một chiếc ngai riêng** để dùng trong lễ đăng quang. Chiếc ngai ấy nay là một Bảo vật quốc gia.

### Nhỏ mà vẫn đủ uy nghi

Ngai chỉ cao hơn 94 cm, rộng hơn 62 cm, làm bằng **gỗ dổi**. Dù kích thước khiêm tốn, người thợ vẫn giữ đầy đủ các biểu tượng của ngôi hoàng đế:

- trên đỉnh là **mặt trời với năm tia lửa**;
- hai con **rồng năm móng** nối tay ngai với lưng ngai, đầu rồng ngẩng cao ở chỗ vua tì tay;
- giữa lưng là hai **chữ Thọ** cách điệu;
- phần bệ có rồng đi cùng chim phượng, xen với dơi, mây, hoa lá và viên ngọc.

Toàn bộ ngai được **sơn son**, các đường chỉ **thếp vàng**, kết hợp chạm nổi và chạm lộng rất khéo.

### Vị vua không chịu khuất phục

Người Pháp chọn một vị vua nhỏ tuổi vì nghĩ sẽ dễ điều khiển. Nhưng Duy Tân lớn lên với tinh thần yêu nước. Năm 1916, ông bí mật tham gia kế hoạch khởi nghĩa ở Trung Kỳ do **Thái Phiên** và **Trần Cao Vân** tổ chức. Kế hoạch bị lộ, nhà vua bị bắt và cùng vua cha Thành Thái bị đày ra đảo Réunion, đến nơi ngày 20/11/1916. Chín năm trên ngai và khoảng ba mươi năm lưu đày, Duy Tân vẫn giữ mong ước giành độc lập cho đất nước.

### Bản gốc đang ở đâu?

Trước đây chiếc ngai được cất trong kho cổ vật. Sau khi được công nhận **Bảo vật quốc gia** ngày 31/12/2024, ngai được đưa ra trưng bày tại **điện Long An – Bảo tàng Cổ vật Cung đình Huế**, thuộc Trung tâm Bảo tồn Di tích Cố đô Huế. Từ năm 2025, ngai được đặt trong tủ kính cường lực để bảo vệ.

### Nguồn tham khảo

- Cổng Thông tin điện tử Chính phủ (xaydungchinhsach.chinhphu.vn): *DANH SÁCH 357 BẢO VẬT QUỐC GIA*
- Báo Văn hóa: *Ấn vàng “Hoàng đế chi bảo” là bảo vật quốc gia*
- Znews: *''Đóng kính'' 3 ngai vàng ở Huế*
- Đại biểu Nhân dân: *4 bảo vật quốc gia mới của Huế: Chuông Ngọ Môn, Ngai hoàng đế Duy Tân, Phù điêu bằng đá thời Minh Mạng và Tượng rồng thời Thiệu Trị*
- VietNamNet: *Điều đặc biệt về ngai vàng của Hoàng đế Duy Tân lên ngôi khi 7 tuổi*
- Nhân Dân: *Huế áp dụng hàng loạt phương án bảo vệ, ứng phó rủi ro cho bảo vật quốc gia*
- Thanh Niên: *Dấu ấn người Việt ở đảo Réunion: Ký ức về hai vị hoàng đế lưu đày*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-HT-0005',
   (SELECT id FROM zones WHERE code = 'HT'),
   'Cửu vị thần công (chín khẩu súng đồng thời Gia Long)',
   'Đúc từ tháng 2/1803 đến tháng 1/1804 (năm Gia Long thứ 2–3)',
   'Đồng (nấu từ binh khí, đồ đồng thu của nhà Tây Sơn); giá súng bằng gỗ chạm',
   'Mỗi khẩu dài 5,10 m, đường kính nòng 0,225 m, nặng trung bình khoảng 11 tấn (Đại Nam thực lục ghi từ hơn 17.100 đến hơn 18.400 cân mỗi khẩu)',
   'Đúc tại Huế theo lệnh vua Gia Long; ban đầu đặt trong hai Pháo xưởng trước Ngọ Môn, năm 1917 dời về phía trong cửa Thể Nhân (nhóm Tứ thời) và cửa Quảng Đức (nhóm Ngũ hành) của Kinh thành Huế',
   'Bản nguyên gốc, còn tốt; đặt trong nhà bao che, có hàng rào bảo vệ.',
   'Bản gốc: Trung tâm Bảo tồn Di tích Cố đô Huế (đặt tại hai bên cửa Thể Nhân và Quảng Đức, Kinh thành Huế; danh mục Bảo vật quốc gia ghi Bảo tàng Cổ vật Cung đình Huế)',
   'Chín khẩu súng gần như giống nhau về hình thức: thân hình trụ, thuôn dần từ đuôi tới miệng nòng rồi loe ra, đúc hai quai hình rồng, sáu gờ nổi quanh thân, hai bên gờ chạm dải hoa lá mềm mại. Tên từng khẩu khắc nổi bằng chữ Hán ở núm đuôi: bốn khẩu Xuân, Hạ, Thu, Đông (Tứ thời) và năm khẩu Kim, Mộc, Thủy, Hỏa, Thổ (Ngũ hành). Thân súng còn khắc cách sử dụng và tước phong ''Thần oai vô địch Thượng tướng quân'' được ban năm Gia Long thứ 15 (1816). Mỗi khẩu đặt trên bệ gỗ chạm trổ có bốn bánh xe niềng sắt. Súng được đúc để ghi dấu chiến thắng và làm vật trấn giữ hoàng thành, không dùng để bắn.

Bảo vật quốc gia: Quyết định số 1426/QĐ-TTg ngày 01/10/2012 (đợt 1).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Chín khẩu đại bác đồng vua Gia Long cho đúc năm 1803–1804 từ đồ đồng thu của Tây Sơn, mỗi khẩu dài 5,1 m, là biểu tượng thống nhất và trấn giữ kinh đô.',
   '## Cửu vị thần công – chín vị thần giữ kinh thành

Người đến Huế thường bất ngờ khi thấy, ngay phía trong hai cửa Thể Nhân và Quảng Đức của Kinh thành, có chín khẩu đại bác bằng đồng dài hơn 5 m nằm ngay ngắn trên bệ gỗ. Đó là **Cửu vị thần công**, những khẩu súng đồng lớn và đẹp bậc nhất còn lại ở Việt Nam.

### Đúc từ chiến lợi phẩm

Năm 1802, sau khi đánh bại nhà Tây Sơn, vua **Gia Long** cho thu gom binh khí và đồ dùng bằng đồng của đối phương để nấu đúc thành chín khẩu súng lớn, làm biểu tượng cho chiến thắng và sự thống nhất đất nước. Công việc kéo dài khoảng một năm, từ tháng 2/1803 đến tháng 1/1804. Chính sử *Đại Nam thực lục* còn ghi lại trọng lượng của từng khẩu, đều trên dưới 17.000–18.000 cân.

### Tên gọi theo trời đất

Chín khẩu được chia thành hai nhóm:

- **Tứ thời** gồm bốn khẩu mang tên bốn mùa: Xuân, Hạ, Thu, Đông;
- **Ngũ hành** gồm năm khẩu: Kim, Mộc, Thủy, Hỏa, Thổ.

Tên mỗi khẩu được khắc nổi bằng chữ Hán ở đuôi súng. Năm 1816, triều đình phong cho cả chín khẩu tước hiệu **"Thần oai vô địch Thượng tướng quân"**. Người xưa coi chúng như những vị thần trấn giữ kinh đô, có lễ cúng vào ngày rằm, mùng một, và quan võ khi được thăng chức thường đến dâng lễ.

### Súng không để bắn

Thân súng chạm rồng làm quai, viền hoa lá tinh xảo, đặt trên bệ gỗ có bánh xe. Dù vậy, Cửu vị thần công chưa bao giờ được dùng để bắn. Khi Kinh đô Huế thất thủ năm 1885, quân Pháp từng thu giữ chín khẩu súng, đến đầu năm 1888 mới trả lại cho triều đình. Năm 1917, thời vua Khải Định, súng được dời từ trước Ngọ Môn về vị trí hiện nay.

### Bản gốc đang ở đâu?

Cả chín khẩu đều là **bản gốc**, đang đặt trong nhà bao che ở **phía trong cửa Thể Nhân và cửa Quảng Đức, Kinh thành Huế**, do **Trung tâm Bảo tồn Di tích Cố đô Huế** quản lý. Bộ súng được công nhận **Bảo vật quốc gia** ngay đợt đầu tiên năm 2012.

### Nguồn tham khảo

- Cổng Thông tin điện tử Chính phủ (xaydungchinhsach.chinhphu.vn): *DANH SÁCH 357 BẢO VẬT QUỐC GIA*
- Báo Văn hóa: *Tác phẩm trên Cửu đỉnh tạc khắc những gì?*
- VietnamPlus (TTXVN): *Bảo vật Quốc gia – Lưu giữ lịch sử, văn hóa và ký ức cho ngàn đời*
- Tiền Phong: *Cửu đỉnh và cửu vị thần công sẽ là bảo vật quốc gia*
- Tạp chí Nghiên cứu và Phát triển (Huế), bản lưu trên VJOL: *Tả – Hữu Pháo xưởng. Lịch sử xây dựng và tồn tại (Nguyễn Tiến Bình, Nguyễn Minh Khôi), Tạp chí Nghiên cứu và Phát triển số 6 (160), 2020*
- Nhân Dân: *Huế áp dụng hàng loạt phương án bảo vệ, ứng phó rủi ro cho bảo vật quốc gia*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-HT-0006',
   (SELECT id FROM zones WHERE code = 'HT'),
   'Mộc bản triều Nguyễn',
   'Thế kỷ 19 – đầu thế kỷ 20 (triều Nguyễn, 1802–1945)',
   'Gỗ (ván khắc chữ Hán – Nôm khắc ngược)',
   'Khoảng 34.600 tấm (34.619 tấm với 55.320 mặt khắc, thuộc 152 đầu sách, 1.953 quyển, theo Trung tâm Lưu trữ quốc gia IV); kích thước từng tấm khác nhau',
   'Do Quốc sử quán triều Nguyễn (lập năm 1820) và các cơ quan triều đình khắc in tại Huế; từng cất ở Tàng bản đường và Viện Văn hóa Trung phần (Huế), năm 1960 chuyển lên Đà Lạt',
   'Bảo quản trong kho có kiểm soát nhiệt độ, độ ẩm; đã số hóa toàn bộ để công chúng tra cứu. Được UNESCO ghi danh Di sản tư liệu thế giới (Chương trình Ký ức thế giới) ngày 31/7/2009 – di sản tư liệu thế giới đầu tiên của Việt Nam.',
   'Bản gốc: Trung tâm Lưu trữ quốc gia IV (Cục Văn thư và Lưu trữ nhà nước, Bộ Nội vụ), Đà Lạt, tỉnh Lâm Đồng',
   'Mộc bản là những ván gỗ khắc ngược chữ Hán, chữ Nôm để in sách theo lối in khắc gỗ truyền thống. Khối mộc bản triều Nguyễn là bản gốc dùng in các bộ chính sử và chính văn do Quốc sử quán biên soạn như Đại Nam thực lục, Khâm định Việt sử thông giám cương mục, Đại Nam nhất thống chí, cùng sách điển chế, kinh điển, văn thơ ngự chế. Các bộ sách được khắc in bao quát nhiều mảng: sử, địa chí, luật lệ, việc binh, việc học, tôn giáo và chữ nghĩa. Bản thảo được hoàng đế ngự lãm, phê duyệt trước khi giao cho thợ khắc, nên đây là văn bản có độ xác thực cao. Trong khối mộc bản có các tấm khắc ghi nhận việc triều Nguyễn quản lý quần đảo Hoàng Sa và Trường Sa, cùng nhiều bản khắc hình như bản đồ, Hoàng thành Huế, đàn Nam Giao.',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Hơn 34.000 ván gỗ khắc chữ Hán – Nôm dùng in chính sử triều Nguyễn, Di sản tư liệu thế giới đầu tiên của Việt Nam (2009), lưu tại Lưu trữ quốc gia IV.',
   '## Mộc bản triều Nguyễn – kho sách khắc trên gỗ

Trước khi có máy in hiện đại, muốn in một cuốn sách, người xưa phải khắc từng trang lên một tấm ván gỗ, **chữ được khắc ngược** để khi quết mực, đặt giấy lên in thì chữ hiện ra đúng chiều. Những tấm ván ấy gọi là **mộc bản**. Triều Nguyễn để lại một khối mộc bản đồ sộ: hơn 34.000 tấm, ứng với khoảng 150 đầu sách.

### Ai làm ra những tấm mộc bản này?

Ngay sau khi lập triều, các vua Nguyễn rất chú trọng việc chép sử. Việc chép sử bắt đầu từ Sử cục do vua Gia Long đặt ra năm 1811; năm 1820, vua Minh Mạng nâng lên thành **Quốc sử quán**, nơi lo trọn việc soạn, khắc in và cất giữ sách sử của triều đình. Bản thảo nào cũng phải được nhà vua xem và duyệt trước khi giao cho thợ khắc lên gỗ. Nhờ vậy, mộc bản lưu giữ bản gốc của những bộ sách quan trọng nhất như:

- *Đại Nam thực lục* – bộ chính sử ghi chép việc triều đình qua từng đời vua;
- *Khâm định Việt sử thông giám cương mục* – bộ sử Việt Nam từ thời dựng nước;
- *Đại Nam nhất thống chí* – bộ địa chí cả nước.

### Không chỉ là chữ

Ngoài chữ, nhiều tấm còn khắc hình: bản đồ các tỉnh, mặt bằng Hoàng thành Huế, đàn Nam Giao. Đặc biệt, trung tâm lưu trữ đã tìm được những tấm mộc bản ghi việc triều Nguyễn cử người ra **Hoàng Sa và Trường Sa** – bằng chứng lịch sử quý về chủ quyền biển đảo. Mỗi nét chữ khắc sắc gọn cho thấy tay nghề rất cao của thợ khắc xưa.

### Hành trình của kho mộc bản

Mộc bản từng được cất ở Tàng bản đường tại Huế. Năm 1960, toàn bộ được chuyển lên **Đà Lạt** vì khí hậu mát, khô hơn, giúp gỗ bền lâu. Ngày **31/7/2009**, UNESCO ghi danh Mộc bản triều Nguyễn là **Di sản tư liệu thế giới**, cũng là di sản tư liệu thế giới đầu tiên của Việt Nam.

### Bản gốc đang ở đâu?

Toàn bộ khối mộc bản gốc đang được bảo quản tại **Trung tâm Lưu trữ quốc gia IV, Đà Lạt (Lâm Đồng)**, thuộc Cục Văn thư và Lưu trữ nhà nước. Kho có hệ thống điều hòa nhiệt độ, độ ẩm, và mộc bản đã được số hóa để mọi người có thể tra cứu. DCSV giới thiệu mộc bản qua hình ảnh và bản in dập.

### Nguồn tham khảo

- Nhân Dân: *Tổ chức giới thiệu Di sản tư liệu thế giới Mộc bản triều Nguyễn với cộng đồng quốc tế*
- Sài Gòn Giải Phóng: *Nơi bảo quản "ký ức triều Nguyễn" giữa Đà Lạt*
- VnExpress: *10 di sản tư liệu của Việt Nam*
- Cục Văn thư và Lưu trữ nhà nước (archives.org.vn): *Châu bản triều Nguyễn tại triển lãm “Di sản tư liệu thế giới ở Việt Nam”*
- Sài Gòn Giải Phóng: *Khám phá nơi lưu trữ Mộc bản Triều Nguyễn*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now()),
  ('DCSV-HT-0007',
   (SELECT id FROM zones WHERE code = 'HT'),
   'Châu bản triều Nguyễn',
   'Năm 1802 – 1945 (từ triều Gia Long đến triều Bảo Đại)',
   'Giấy, mực son (ngự phê) và mực đen; viết chữ Hán, chữ Nôm, về sau có chữ Pháp và chữ Quốc ngữ',
   '773 tập gốc, tương đương khoảng 200.000 tờ tài liệu của 11/13 triều vua',
   'Hình thành tại Nội các triều Nguyễn ở Huế; năm 1942 chuyển về Viện Văn hóa Huế, 1959 sang Viện Đại học Huế, 1961 lên văn khố Đà Lạt, 1975 về Sài Gòn, năm 1991 chuyển ra Hà Nội',
   'Một phần tài liệu đang xuống cấp, có tập bị bết dính, đóng cục (theo Trung tâm Lưu trữ quốc gia I, qua VnExpress). UNESCO ghi danh Di sản tư liệu Ký ức thế giới khu vực châu Á – Thái Bình Dương tháng 5/2014; Cục Văn thư và Lưu trữ nhà nước cho biết năm 2017 tiếp tục được vinh danh ở cấp thế giới.',
   'Bản gốc: Trung tâm Lưu trữ quốc gia I (Cục Văn thư và Lưu trữ nhà nước, Bộ Nội vụ), Hà Nội',
   'Châu bản là các văn thư hành chính do quần thần và cơ quan triều Nguyễn soạn, trình lên hoàng đế và được vua phê duyệt bằng mực son; khối này còn gồm thượng dụ, chiếu chỉ do vua ban và một số quốc thư, hòa ước với nước ngoài. Quy trình chặt chẽ: văn bản lập ba bản gửi Nội các sơ duyệt, Nội các ghi ý kiến vào phiếu nghĩ, vua phê lên bản chính bằng son, rồi Nội các chép lại lời phê lên hai bản phó bằng mực đen để gửi bộ liên quan và Quốc sử quán. Các hình thức ngự phê gồm châu điểm (chấm son), châu phê (lời phê), châu khuyên (vòng son), châu mạt, châu sổ, châu cải (gạch, sửa chữ). Hệ thống ấn chương đóng trên văn bản, từ kim bảo tỷ của hoàng đế đến ấn, kiềm, quan phòng của các cơ quan, cho phép xác thực từng tài liệu. Châu bản là nguồn gốc để biên soạn Đại Nam thực lục, Khâm định Đại Nam hội điển sự lệ, và chứa nhiều văn bản về chủ quyền Hoàng Sa, Trường Sa. Khối tài liệu được UNESCO ghi danh Di sản tư liệu khu vực châu Á – Thái Bình Dương (5/2014) và Di sản tư liệu thế giới (2017).',
   'PUBLISHED',
   (SELECT id FROM accounts WHERE role = 'CURATOR' ORDER BY id LIMIT 1),
   'Văn bản hành chính triều Nguyễn (1802–1945) có bút phê son của các vua, 773 tập, Di sản tư liệu thế giới UNESCO (2017), lưu tại Trung tâm Lưu trữ quốc gia I.',
   '## Châu bản triều Nguyễn – những trang giấy có nét son của nhà vua

Thử tưởng tượng một ông quan ở tỉnh xa gửi tờ tấu về kinh đô Huế xin ý kiến. Vài ngày sau, tờ tấu ấy trở lại với một nét chấm đỏ, một vòng tròn đỏ, hay vài dòng chữ thảo màu son của chính nhà vua. Những văn bản mang **bút tích son của hoàng đế** như vậy được gọi là **Châu bản** – "châu" nghĩa là màu đỏ son.

### Nhà vua phê như thế nào?

Vua Nguyễn có nhiều cách phê duyệt, mỗi cách mang một ý nghĩa:

- **Châu điểm**: một chấm son ở đầu văn bản, nghĩa là vua đã xem và đồng ý;
- **Châu khuyên**: vòng son khoanh vào điều khoản hay tên người được chấp thuận;
- **Châu phê**: vua viết hẳn một câu, một đoạn để nêu ý kiến;
- **Châu sổ, châu mạt, châu cải**: gạch bỏ, phết son hoặc viết sửa lại những chỗ vua không đồng ý.

Vì các vua thường phê bằng lối chữ thảo phóng khoáng, nhiều nhà nghiên cứu xem Châu bản như một bộ sưu tập thư pháp của các hoàng đế.

### Một kho sử liệu gốc

Châu bản ghi lại gần như mọi mặt đời sống quốc gia trong 143 năm: chính trị, ngoại giao với Xiêm, Cao Miên, Trung Hoa và Pháp, buôn bán, thi cử, cho đến việc cử người ra **Hoàng Sa, Trường Sa**. Các sử quan đã dựa vào Châu bản để soạn *Đại Nam thực lục* và nhiều bộ sách lớn khác. Hiện còn **773 tập** gốc, khoảng 200.000 tờ, của 11 trong 13 đời vua Nguyễn; riêng hai triều Dục Đức và Hiệp Hòa không còn Châu bản.

### Hơn nửa thế kỷ di chuyển

Châu bản được cất ở Nội các cho đến năm 1942, sau đó lần lượt chuyển qua Viện Văn hóa Huế, Viện Đại học Huế, văn khố Đà Lạt và Sài Gòn. Năm 1975, khối tài liệu suýt bị đưa ra nước ngoài nhưng không kịp. Năm 1991, toàn bộ được chuyển ra Hà Nội. Tháng 5/2014, UNESCO ghi danh Châu bản là di sản tư liệu khu vực châu Á – Thái Bình Dương. Ba năm sau, năm 2017, Châu bản được đưa tiếp vào danh mục **Di sản tư liệu thế giới** thuộc Chương trình Ký ức thế giới của UNESCO.

### Bản gốc đang ở đâu?

Toàn bộ Châu bản gốc đang được bảo quản tại **Trung tâm Lưu trữ quốc gia I, Hà Nội**, thuộc Cục Văn thư và Lưu trữ nhà nước. Giấy cổ rất dễ hỏng nên tài liệu gốc chỉ được đưa ra trong các dịp triển lãm đặc biệt; DCSV giới thiệu Châu bản qua ảnh chụp và bản sao.

### Nguồn tham khảo

- Cục Văn thư và Lưu trữ nhà nước (archives.org.vn): *Giới thiệu (Châu bản triều Nguyễn)*
- Cục Văn thư và Lưu trữ nhà nước (archives.org.vn): *Châu bản triều Nguyễn – Di sản tư liệu thuộc chương trình Ký ức thế giới khu vực Châu Á – Thái Bình Dương của UNESCO*
- Cục Văn thư và Lưu trữ nhà nước (archives.org.vn): *Châu bản triều Nguyễn tại triển lãm “Di sản tư liệu thế giới ở Việt Nam”*
- VnExpress: *10 di sản tư liệu của Việt Nam*
- Nhân Dân: *Tổ chức giới thiệu Di sản tư liệu thế giới Mộc bản triều Nguyễn với cộng đồng quốc tế*
- Báo Nhân Dân (kênh YouTube): *Châu bản triều Nguyễn chính thức được UNESCO công nhận là Di sản tư liệu thế giới*',
   (SELECT id FROM accounts WHERE role = 'EDITOR' ORDER BY id LIMIT 1),
   now(),
   now());
UPDATE zones SET next_seq = 7 WHERE code = 'HT';
