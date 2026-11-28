# integrations

Kết nối dịch vụ ngoài, mỗi loại có một lớp trừu tượng (hàm thuần ảo) và một lớp cài đặt:
`PaymentGateway` → `VnpayGateway`; gửi email → `Mailer` (SMTP qua libcurl: Mailpit khi phát triển, Brevo hay SMTP khác khi triển khai); lưu ảnh → Cloudinary.

Kho ảnh hiện nằm trong `MediaStorage` (lưu file vào thư mục `MEDIA_DIR`); đổi sang Cloudinary thì
chỉ sửa cặp file này.
