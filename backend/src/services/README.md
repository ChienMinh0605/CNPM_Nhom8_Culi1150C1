# services

Lớp nghiệp vụ: chứa quy tắc nghiệp vụ và điều phối giao dịch, không đọc/ghi HTTP trực tiếp.

## Nguyên tắc kiến trúc phân lớp MVC

Hệ thống tuân thủ chặt chẽ luồng phân lớp một chiều:

`Controller → Service → Repository`

- **Controller** chỉ phân tích tham số/body HTTP, kiểm tra định dạng đầu vào, gọi lớp **Service** và chuyển đổi kết quả hoặc ngoại lệ nghiệp vụ sang HTTP response. Không Controller nào được gọi thẳng lớp **Repository** hay xử lý mã lỗi SQL (`DbError`).
- **Service** thực thi quy tắc nghiệp vụ, điều phối giao dịch (transaction), tích hợp cổng ngoài (`integrations/`) và ánh xạ lỗi CSDL sang ngoại lệ nghiệp vụ (`AccountError`, `ArtifactError`, `OrderError`).
- **Repository** chỉ thực thi truy vấn CSDL qua Drogon ORM.

## Danh sách các lớp Service theo 7 Epic

- **E01 – Tài khoản & Phân quyền**:
  - `AccountService`: quản lý tài khoản nhân viên, vai trò và khóa/mở khóa tài khoản.
  - `AuthService`: đăng nhập, đăng ký thành viên, đăng xuất, xác thực JWT và băm mật khẩu.
  - `PasswordResetService`: yêu cầu và đặt lại mật khẩu qua liên kết email một lần.
- **E02 – Hồ sơ hiện vật & Khu trưng bày**:
  - `ArtifactService`: quản lý hồ sơ hiện vật và cấp mã tự động theo khu trưng bày.
  - `MediaService`: tải lên, sắp xếp, cập nhật, xóa ảnh/video hiện vật và kiểm tra quyền xem ảnh.
  - `ZoneService`: xem, cập nhật, xóa khu trưng bày và quản lý ảnh bìa khu trưng bày qua `ImageStorage`.
- **E03 – Biên tập & Phê duyệt nội dung**:
  - `ContentService`: biên tập bài giới thiệu, gửi duyệt, phê duyệt, từ chối và gỡ xuất bản.
  - `ExhibitionService`: tạo, cập nhật, xóa triển lãm, quản lý ảnh bìa và danh sách hiện vật triển lãm.
- **E04 – Cổng thông tin công khai**:
  - `PublicService`: trang chủ, thông tin tham quan, khu trưng bày, hiện vật, ảnh công khai và triển lãm đã xuất bản.
- **E05 – Vé tham quan & Thanh toán online**:
  - `TicketTypeService`: quản lý loại vé và giá vé (lấy toàn bộ, lấy loại vé đang bán, thêm, sửa, xóa).
  - `TimeSlotService`: quản lý khung giờ tham quan, sức chứa và ngày đóng cửa.
  - `TicketOrderService`: kiểm tra chỗ trống, tạo đơn vé, xử lý kết quả/IPN VNPay, gửi email QR vé, xem vé của tôi và hủy đơn quá hạn.
  - `CheckInService`: soát vé bằng mã QR và xác định lý do vé không hợp lệ.
- **E06 – Báo cáo doanh thu**:
  - `ReportService`: tổng hợp báo cáo doanh thu, vé bán và lượt khách vào cổng.
- **E07 – Tiện ích cho khách**:
  - `AssistantService`: chọn dữ liệu công khai liên quan, hỏi dịch vụ AI, giới hạn số câu hỏi và lưu câu hỏi cho nhân viên xem.
