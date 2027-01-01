# Quản lý rủi ro

Theo quy trình quản lý rủi ro ở Chương 22 (Project management): **nhận diện → phân tích → lập kế hoạch → theo dõi**.

- **Loại rủi ro:** *Dự án* (ảnh hưởng tiến độ, nguồn lực), *Sản phẩm* (ảnh hưởng chất lượng, hiệu năng), *Nghiệp vụ* (ảnh hưởng tới bảo tàng dùng hệ thống).
- **Xác suất:** Thấp (< 10%), Trung bình (10–25%), Cao (25–50%), Rất cao (> 50%).
- **Hậu quả:** Nghiêm trọng nhất (catastrophic), Nghiêm trọng (serious), Chịu được (tolerable), Không đáng kể (insignificant).
- **Chiến lược:** *Né tránh* (giảm xác suất), *Giảm thiểu* (giảm hậu quả), *Dự phòng* (phương án khi rủi ro xảy ra).

## Bảng rủi ro

| Mã | Rủi ro | Loại | Xác suất | Hậu quả | Chiến lược | Biện pháp trong dự án |
|---|---|---|---|---|---|---|
| R01 | Thành viên không kịp hoàn thành phần việc được giao | Dự án | Cao | Nghiêm trọng | Giảm thiểu | Chia việc theo User Story độc lập, mỗi US gói trong file/thư mục riêng để người khác tiếp nhận được; backlog đánh dấu tiến độ theo sprint |
| R02 | Nhóm chưa quen C++20 + Drogon, Flutter | Dự án | Cao | Nghiêm trọng | Né tránh | Chốt công nghệ sớm, làm khung dự án và mẫu Controller → Service → Repository trước Sprint 1; Docker Compose cho môi trường giống nhau |
| R03 | Thay đổi yêu cầu giữa chừng (phạm vi phình to) | Dự án | Trung bình | Nghiêm trọng | Né tránh | Rút gọn đặc tả từ 45 story / 104 FR xuống 22 US / 46 FR; ưu tiên Must/Should; phần ngoài phạm vi đưa vào "Phát triển sau" |
| R04 | Bán quá số chỗ khi nhiều người đặt cùng lúc | Sản phẩm | Trung bình | Nghiêm trọng | Né tránh | `SELECT ... FOR UPDATE` trên khung giờ, giữ chỗ 15 phút, `ExpiredOrderJob` trả chỗ; script stress test 20 luồng (NFR07) |
| R05 | Khách đã trả tiền nhưng đơn bị hủy vì IPN VNPay về trễ | Sản phẩm | Thấp | Nghiêm trọng | Né tránh + Dự phòng | VNPay đóng giao dịch sớm hơn hạn giữ chỗ 2 phút (`VnpayGateway.cc`); nếu vẫn trễ thì ghi log kèm mã giao dịch VNPay để hoàn tiền tay |
| R06 | Lộ dữ liệu nội bộ (vị trí kho, tình trạng bảo quản, ảnh nội bộ) ra cổng công khai | Sản phẩm | Trung bình | Nghiêm trọng nhất | Né tránh | Kiểm quyền ở backend (`AuthFilters`), cổng công khai lọc `PUBLISHED` và ảnh `PUBLIC` ngay trong SQL; script kiểm NFR04 |
| R07 | Nội dung được duyệt khác bản đã gửi duyệt | Nghiệp vụ | Trung bình | Nghiêm trọng | Né tránh | Khóa sửa khi đang Chờ duyệt cho cả Biên tập viên và Chuyên viên (`status <> 'PENDING'` trong câu UPDATE) |
| R08 | Dịch vụ ngoài (VNPay Sandbox, SMTP) không gọi được lúc demo | Dự án | Trung bình | Chịu được | Dự phòng | Email chỉ là việc phụ: SMTP lỗi thì đơn vẫn được xác nhận, khách xem mã QR ở trang Vé của tôi; thanh toán cần địa chỉ IPN công khai (Cloudflare Tunnel); chuẩn bị đơn mẫu đã thanh toán để demo soát vé |
| R09 | Ảnh hiện vật vi phạm bản quyền | Nghiệp vụ | Trung bình | Chịu được | Né tránh | Chỉ dùng ảnh có giấy phép mở, ghi nguồn từng ảnh ở `docs/du-lieu/nguon-hien-vat.md` (NFR13) |
| R10 | Mất mã nguồn hoặc ghi đè lẫn nhau | Dự án | Thấp | Nghiêm trọng | Né tránh | Git + nhánh theo US + Pull Request; CI GitHub Actions build và chạy test trên mỗi PR |

## Theo dõi rủi ro

Cuối mỗi sprint nhóm xem lại bảng: rủi ro nào đã xảy ra, xác suất có đổi không, có rủi ro mới không. Các chỉ báo theo dõi:

- **R01, R02:** số US trễ so với sprint; PR mở lâu chưa merge.
- **R04, R05:** log `Cần hoàn tiền` của backend; số đơn `CANCELLED` có giao dịch VNPay.
- **R06, R07:** kết quả script kiểm chứng NFR03/NFR04 và test luồng duyệt.
