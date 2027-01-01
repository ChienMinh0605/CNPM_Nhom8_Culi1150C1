# Đặc tả REST API – DCSV Digital CMS

> **Trạng thái:** Đặc tả chính thức đã nghiệm thu, đồng bộ 100% với Backend C++20/Drogon (`backend/src/controllers/*`, `backend/src/models/*`) và Frontend Flutter Web (`frontend/lib/*`).

## Quy ước chung

- Tiền tố nghiệp vụ: `/api/v1`. Ngoài ra có 2 endpoint kiểm tra sức khỏe dịch vụ ở gốc `/api/health` (`{"service":"dcsv-backend","status":"ok"}`) và `/api/health/db` (`{"database":"ok"}`).
- Dữ liệu vào và ra là JSON, UTF-8 (trừ tải ảnh dùng `multipart/form-data` và tải file ảnh trả dữ liệu nhị phân kèm `Content-Type`).
- Đăng nhập trả về JWT (`HS256`); các yêu cầu cần xác thực gửi kèm header `Authorization: Bearer <token>`. Token hết hạn sau **8 giờ** (`AuthService::TOKEN_HOURS = 8`), và hết hiệu lực ngay lập tức khi đăng xuất (`POST /auth/logout`), đặt lại mật khẩu, hoặc tài khoản bị khóa nhờ cơ chế `session_version`.
- Ngày dạng `YYYY-MM-DD`, thời điểm dạng ISO 8601 theo giờ Việt Nam (`+07:00`, ví dụ `2026-11-21T09:05:00+07:00`; riêng `CreatedOrder.expiresAt` trả UTC dạng `...Z`); tiền là số nguyên VNĐ. Giao diện tự định dạng lại (`NFR10`).
- Danh sách có phân trang nhận tham số `page` (từ `1`) và `pageSize`; kết quả `{ "items": [...], "total": n }`.
- Lỗi trả về cùng một dạng:

```json
{ "error": { "code": "FORBIDDEN", "message": "Bạn không có quyền thực hiện thao tác này" } }
```

| Mã HTTP | Khi nào |
|---|---|
| `400` | Dữ liệu vào sai, thiếu trường bắt buộc, vi phạm quy tắc nghiệp vụ (ngày đóng cửa, chữ ký VNPay sai ở `/payment/return`, ...) |
| `401` | Chưa đăng nhập, sai mật khẩu, token hết hạn / sai chữ ký / phiên đã bị vô hiệu hóa (`UNAUTHENTICATED`, `INVALID_CREDENTIALS`) |
| `403` | Không đúng vai trò (`FORBIDDEN`, `NFR03`), không phải chủ sở hữu nội dung (`NOT_OWNER`), hoặc tài khoản bị khóa (`ACCOUNT_LOCKED`) |
| `404` | Không tìm thấy tài nguyên, hoặc nội dung chưa xuất bản / ảnh Nội bộ khi gọi từ cổng công khai (`NOT_FOUND`, `NFR04`) |
| `409` | Xung đột dữ liệu hoặc trạng thái: email trùng (`EMAIL_TAKEN`), hết chỗ (`SOLD_OUT`), khung giờ chồng nhau (`TIME_SLOT_OVERLAP`), đối tượng đang được tham chiếu (`ZONE_HAS_ARTIFACTS`, `TICKET_TYPE_IN_USE`, `TIME_SLOT_IN_USE`), nội dung đang khóa/sai trạng thái (`CONTENT_LOCKED`, `INVALID_STATE`, `ARTIFACT_NOT_DRAFT`, `NOT_DRAFT`) |

---

## Danh sách endpoint chính thức (E01–E06)

Ký hiệu vai trò theo [Ma trận phân quyền v1.0](../yeu-cau/MaTranPhanQuyen_DCSV_DigitalCMS_v10.docx):
`QTV` = Quản trị viên (`ADMIN`), `QL` = Quản lý bảo tàng (`MANAGER`), `CV` = Chuyên viên sưu tập (`CURATOR`), `BTV` = Biên tập viên (`EDITOR`), `NV` = Nhân viên quầy vé (`TICKET_STAFF`), `TV` = Thành viên (`MEMBER`).

### E01 – Người dùng

| Phương thức | Đường dẫn | Ai gọi | FR |
|---|---|---|---|
| `POST` | `/auth/login` | mọi người | FR01, FR02 |
| `POST` | `/auth/logout` | đã đăng nhập (`LoggedIn`) | FR03 |
| `POST` | `/auth/forgot-password` | mọi người | FR04 |
| `POST` | `/auth/reset-password` | mọi người | FR04 |
| `POST` | `/auth/register` | khách | FR08 |
| `GET` | `/auth/me` | đã đăng nhập (`LoggedIn`) | FR01, FR07 |
| `GET`, `POST` | `/accounts` | QTV (`AdminOnly`) | FR05 |
| `PUT` | `/accounts/{id}` | QTV (`AdminOnly`) | FR06 |
| `POST` | `/accounts/{id}/lock`, `/accounts/{id}/unlock` | QTV (`AdminOnly`) | FR06 |

Quy tắc chi tiết E01:

- `POST /auth/login` body `{ email, password }`: trả `200 { token, account }` (không bao gồm `passwordHash`, `sessionVersion`). Sai email/mật khẩu: `401 INVALID_CREDENTIALS`; tài khoản bị khóa: `403 ACCOUNT_LOCKED`.
- `POST /auth/register` body `{ fullName, email, phone, password }`: `phone` 10 số đầu `0`, mật khẩu `8..72` byte có chữ và số (`NFR02`). Trả `201 { token, account }` với `role: "MEMBER"`. Email đã tồn tại: `409 EMAIL_TAKEN`.
- `POST /auth/forgot-password` body `{ email }`: luôn trả `200 { message }` dù email có tài khoản hay không, để không lộ email nào đã đăng ký. Email đúng dạng của tài khoản chưa bị khóa thì gửi thư có liên kết `{FRONTEND_URL}/#/dat-lai-mat-khau?token=...`, hết hạn sau **30 phút**, dùng một lần. Email sai dạng: `400 INVALID_INPUT`.
- `POST /auth/reset-password` body `{ token, password }`: mật khẩu theo `NFR02` (sai: `400 INVALID_INPUT`); token không có, đã dùng hoặc hết hạn: `400 INVALID_TOKEN`. Đặt mật khẩu mới, tăng `session_version` làm mọi phiên đăng nhập cũ hết hiệu lực và hủy mọi liên kết đặt lại khác của tài khoản. Trả `200 { message }`.
- `POST /accounts` & `PUT /accounts/{id}`: chỉ thao tác tài khoản nhân viên (`ADMIN`, `MANAGER`, `CURATOR`, `EDITOR`, `TICKET_STAFF`; không tạo `MEMBER`). Tự đổi vai trò hoặc tự khóa chính mình: `409 CANNOT_CHANGE_SELF`.
- Thư gửi qua SMTP (`SMTP_URL`); để trống thì không gửi thư, chỉ ghi lỗi vào log.

---

### E02 – Hiện vật và tài nguyên số

Nhân viên ở đây là `QL`, `CV`, `BTV` (bộ lọc `ContentStaff`); vai trò khác nhận `403 FORBIDDEN`. `BTV` không thấy `conservationStatus`, `storageLocation` (bỏ hẳn hai khóa khỏi JSON) và ảnh/video Nội bộ (`NFR04`).

| Phương thức | Đường dẫn | Ai gọi | FR |
|---|---|---|---|
| `GET` | `/artifacts?q=&zoneId=&status=&page=&pageSize=` | QL, CV, BTV (`ContentStaff`) | FR12 |
| `POST` | `/artifacts` | CV (`CuratorOnly`) | FR09, FR10 |
| `GET` | `/artifacts/{id}` | QL, CV, BTV (`ContentStaff`) | FR12, FR18 |
| `PUT`, `DELETE` | `/artifacts/{id}` | CV (`CuratorOnly`) | FR11 |
| `POST` | `/artifacts/{id}/media` | CV (`CuratorOnly`) | FR13 |
| `POST` | `/artifacts/{id}/videos` | CV (`CuratorOnly`) | FR13 |
| `PUT` | `/artifacts/{id}/media-order` | CV (`CuratorOnly`) | FR14 |
| `PUT`, `DELETE` | `/media/{id}` | CV (`CuratorOnly`) | FR14, FR15, NFR13 |
| `GET` | `/media/{id}/file` | QL, CV; BTV chỉ ảnh Công khai | FR13, NFR04 |
| `GET` | `/zones` | QL, CV, BTV (`ContentStaff`) | FR16 |
| `PUT`, `DELETE` | `/zones/{id}` | CV (`CuratorOnly`) | FR16 |
| `PUT` | `/zones/{id}/cover` | CV (`CuratorOnly`) | FR16 |
| `GET` | `/public/zones/{id}/cover` | mọi người | FR16, FR30 |

Dữ liệu trả về:

- Khu: `{ id, code, name, periodRange, description, sortOrder, hasCover, artifactCount }`.
- Hiện vật (danh sách): `{ id, code, zoneId, zoneName, name, dating, material, status, coverMediaId, updatedAt }`; `coverMediaId` là `null` nếu không có ảnh đại diện mà người gọi được xem. Danh sách sắp theo lần sửa gần nhất, `{ items, total }` với `total` là tổng số khớp.
- Hiện vật (chi tiết): thêm `dimensions, discoveryPlace, conservationStatus?, storageLocation?, expertDescription, createdAt, media: [...], summary, publicDescription, editorId, editorName, rejectReason, submittedAt, publishedAt`.
- Media: `{ id, type, title, source, license, visibility, sortOrder, isCover }`, ảnh và thuyết minh có thêm `contentType`, video có thêm `youtubeId`. `type` là `IMAGE`, `VIDEO` hoặc `AUDIO`.

Quy tắc:

- `q` tìm trong mã hoặc tên, không phân biệt hoa thường và dấu (`unaccent`). `pageSize` mặc định `20`, tối đa `100`. `status` khác `DRAFT`, `PENDING`, `PUBLISHED`, `UNPUBLISHED`: `400 INVALID_INPUT`.
- Tạo và sửa hồ sơ: body `{ zoneId, name, dating, yearFrom?, yearTo?, material, dimensions?, discoveryPlace?, conservationStatus?, storageLocation?, expertDescription? }`. Mã `DCSV-[mã khu]-[4 chữ số]` cấp tự động qua khóa hàng khu (`takeSequence`), không dùng lại số đã cấp, đổi khu thì mã giữ nguyên. Khu không tồn tại: `400 ZONE_NOT_FOUND`; khu hết 9999 mã: `409 ZONE_FULL`. Trả chi tiết (tạo: `201`).
- Sửa hồ sơ, và mọi thay đổi ảnh/video (thêm, sửa, xóa, sắp thứ tự), đưa hồ sơ Đã xuất bản hoặc Đã gỡ về Nháp (`FR11`).
- Xóa hồ sơ chỉ khi Nháp, không thì `409 ARTIFACT_NOT_DRAFT`; xóa luôn file ảnh. Trả `204`.
- Tải ảnh: `multipart/form-data`, một hoặc nhiều file ở trường `files`. Chỉ nhận JPEG, PNG, WEBP (xét magic bytes, không xét đuôi) và tối đa **10 MB** mỗi ảnh; có file sai thì `400 INVALID_FILE` và không lưu file nào. Ảnh mới là `INTERNAL`, nối cuối thứ tự; ảnh đầu tiên của hiện vật thành ảnh đại diện. Trả `201 { items: [Media...], total }`.
- Thêm video: body `{ url, title? }`, `url` là đường dẫn YouTube (`watch?v=`, `youtu.be/`, `embed/`, `shorts/`). Trả `201 Media`.
- Sắp thứ tự: body `{ ids: [...], coverId }`, `ids` gồm đúng mọi ảnh/video của hiện vật, `coverId` là một ảnh của hiện vật hoặc `null`. Trả `{ items: [Media...], total }` theo thứ tự mới.
- Sửa media: body `{ title, source, license, visibility }`; `PUBLIC` mà thiếu nguồn hoặc giấy phép: `400 INVALID_INPUT` (`NFR13`). Xóa ảnh đại diện thì ảnh còn lại đầu tiên thay vào. Xóa trả `204`.
- `GET /media/{id}/file` trả file với `Cache-Control: private, no-store`, `X-Content-Type-Options: nosniff`; video: `404 NOT_FOUND`; ảnh `INTERNAL` với BTV: `403 FORBIDDEN`.
- Sửa khu: body `{ name, periodRange, description }`. Mã khu không sửa được. Xóa khu còn hiện vật: `409 ZONE_HAS_ARTIFACTS`. Ảnh bìa: `multipart/form-data`, đúng một file ở trường `file`, cùng quy tắc ảnh; trả Khu.

---

### E03 – Biên tập và duyệt

`{type}` nhận `artifact` (hiện vật) và `exhibition` (triển lãm, `FR27`); loại khác: `404 NOT_FOUND`.

| Phương thức | Đường dẫn | Ai gọi | FR |
|---|---|---|---|
| `PUT` | `/artifacts/{id}/public-description` | BTV (`EditorOnly`) | FR17, FR19, FR20 |
| `GET` | `/contents/mine?status=` | BTV (`EditorOnly`) | FR21 |
| `POST` | `/contents/{type}/{id}/submit` | BTV người viết (`EditorOnly`) | FR19 |
| `GET` | `/contents/pending` | QL (`ManagerOnly`) | FR22 |
| `POST` | `/contents/{type}/{id}/approve` | QL (`ManagerOnly`) | FR23 |
| `POST` | `/contents/{type}/{id}/reject` | QL (`ManagerOnly`) | FR23 |
| `POST` | `/contents/{type}/{id}/unpublish` | QL (`ManagerOnly`) | FR24 |
| `GET` | `/exhibitions?status=` | QL (mọi triển lãm), BTV (của mình) (`ReviewStaff`) | FR21, FR24 |
| `POST` | `/exhibitions` | BTV (`EditorOnly`) | FR25, FR26 |
| `GET` | `/exhibitions/{id}` | QL, BTV người tạo (`ReviewStaff`) | FR22 |
| `PUT`, `DELETE` | `/exhibitions/{id}` | BTV người tạo (`EditorOnly`) | FR25, FR26 |
| `PUT` | `/exhibitions/{id}/cover` | BTV người tạo (`EditorOnly`) | FR25 |
| `GET` | `/exhibitions/{id}/cover` | QL, BTV người tạo (`ReviewStaff`) | FR22 |

Dữ liệu trả về:

- `ContentItem`: `{ type, id, title, code, status, summary, rejectReason, editorName, submittedAt, updatedAt }`; `title` là tên hiện vật hoặc tên triển lãm, `code` của triển lãm là `""`; `rejectReason`, `editorName`, `submittedAt` là `null` nếu không có. Danh sách trả `{ items, total }`, không phân trang.
- `GET /artifacts/{id}` (mọi vai trò được xem) có thêm `summary, publicDescription, editorId, editorName, rejectReason, submittedAt, publishedAt` (`null` nếu chưa có).

Quy tắc:

- Người viết của hiện vật là BTV đầu tiên lưu bài (`editor_id`); BTV khác lưu hoặc gửi duyệt: `403 NOT_OWNER`. CV sửa hồ sơ không đổi người viết và bài.
- Lưu bài: body `{ summary, publicDescription }`, cả hai là chuỗi (được rỗng khi Nháp). Tóm tắt tối đa **200**, bài tối đa **20.000** ký tự Unicode (code points): `400 INVALID_INPUT`. Bài là Markdown (tiêu đề `#`–`###`, đoạn văn, `**đậm**`, `*nghiêng*`, danh sách `- ` và `1. `, ảnh `![chú thích](media:ID)`); mọi `media:ID` phải là ảnh Công khai của chính hiện vật, sai: `400 INVALID_INPUT`. Nháp: lưu; Đã xuất bản hoặc Đã gỡ: lưu và về Nháp (`FR20`); Chờ duyệt: `409 CONTENT_LOCKED` (`FR19`). Trả chi tiết hiện vật dạng BTV.
- `status` của `/contents/mine` khác `DRAFT`, `PENDING`, `PUBLISHED`, `UNPUBLISHED`: `400 INVALID_INPUT`. Sắp theo lần sửa gần nhất. `/contents/pending` sắp theo lần gửi duyệt, cũ nhất trước.
- Gửi duyệt: Nháp → Chờ duyệt, xóa lý do từ chối cũ. Thiếu tóm tắt hoặc bài (và ảnh bìa / ít nhất 1 hiện vật với triển lãm): `400 INCOMPLETE` (nêu thiếu gì).
- Duyệt: Chờ duyệt → Đã xuất bản. Từ chối: body `{ reason }` không rỗng (`400 INVALID_INPUT`), Chờ duyệt → Nháp và lưu lý do. Gỡ: Đã xuất bản → Đã gỡ.
- Sai trạng thái nguồn: `409 INVALID_STATE`. Mỗi lần chuyển là một câu `UPDATE` có điều kiện trạng thái nguồn nên hai người bấm cùng lúc chỉ một người thành công. Bốn thao tác chuyển trạng thái trả `ContentItem` sau khi chuyển.
- Xem trước (`FR22`) không có endpoint riêng: giao diện dựng từ `GET /artifacts/{id}` hoặc `GET /exhibitions/{id}`.

Triển lãm (`US11`, `FR25`–`FR27`):

- Body tạo và sửa: `{ title, summary, description, startDate, endDate, items: [{ artifactId, caption }] }`. `title` không rỗng, tối đa 200 ký tự; `summary` tối đa 200, `description` tối đa 20.000, cả hai được rỗng khi Nháp; `startDate`, `endDate` dạng `YYYY-MM-DD`, `endDate > startDate`; `items` theo thứ tự trưng bày, tối đa 100, không trùng hiện vật, `caption` tối đa 2.000 ký tự. Sai: `400 INVALID_INPUT`. Hiện vật không ở trạng thái Đã xuất bản: `400 INVALID_INPUT` (`FR26`). Tạo trả `201`, người tạo là người viết (`editorId`).
- Sửa và đổi ảnh bìa theo cùng quy tắc với bài hiện vật: BTV khác `403 NOT_OWNER`, Chờ duyệt `409 CONTENT_LOCKED`, Đã xuất bản hoặc Đã gỡ thì về Nháp (`FR20`). Ảnh bìa: `multipart/form-data`, đúng một file ở trường `file`, cùng quy tắc ảnh. Xóa: chỉ khi Nháp, không thì `409 NOT_DRAFT`; trả `204`.
- `GET /exhibitions/{id}` của BTV khác: `403 NOT_OWNER`. CV, NV, QTV: `403 FORBIDDEN`.
- Triển lãm (chi tiết): `{ id, title, summary, description, startDate, endDate, phase, status, hasCover, editorId, editorName, rejectReason, submittedAt, publishedAt, createdAt, updatedAt, items: [{ artifactId, caption, code, name, zoneName, dating, status, coverMediaId }] }`. `phase` là `CURRENT`, `UPCOMING` hoặc `PAST`, tính theo ngày giờ Việt Nam, ngày kết thúc vẫn tính là đang diễn ra. `coverMediaId` của hiện vật theo quyền người xem.
- `GET /exhibitions` trả `{ items: [Triển lãm (tóm tắt)], total }`, sắp theo lần sửa gần nhất; tóm tắt là `{ id, title, summary, startDate, endDate, phase, status, hasCover, artifactCount, editorName, updatedAt }`.

---

### E04 – Cổng công khai (không cần đăng nhập, chỉ trả nội dung Đã xuất bản)

| Phương thức | Đường dẫn | FR |
|---|---|---|
| `GET` | `/public/home` | FR28 |
| `GET` | `/public/visit-info` | FR29 |
| `GET` | `/public/zones` | FR30 |
| `GET` | `/public/zones/{id}/cover` | FR16, FR30 |
| `GET` | `/public/artifacts?q=&zoneId=&page=&pageSize=` | FR30, FR31 |
| `GET` | `/public/artifacts/{code}` | FR32 |
| `GET` | `/public/media/{id}/file` | FR32, NFR04 |
| `GET` | `/public/exhibitions?phase=` | FR33 |
| `GET` | `/public/exhibitions/{id}` | FR33 |
| `GET` | `/public/exhibitions/{id}/cover` | FR33 |

Mọi đường ở đây chỉ trả nội dung `PUBLISHED`; hiện vật, triển lãm, ảnh chưa xuất bản hoặc `INTERNAL` trả `404 NOT_FOUND`, kể cả khi biết đường dẫn (`NFR04`). Không bao giờ có `conservationStatus`, `storageLocation`, `expertDescription`, người viết, lý do từ chối.

- Hiện vật (thẻ): `{ id, code, zoneId, zoneName, name, dating, yearFrom, yearTo, material, summary, coverMediaId }`; `coverMediaId` chỉ là ảnh đại diện `PUBLIC`, `null` nếu không có.
- Hiện vật (chi tiết, `FR32`): thẻ thêm `dimensions, discoveryPlace, publicDescription, publishedAt, media: [...]`; `media` chỉ gồm ảnh và video `PUBLIC`. Ảnh xem qua `/public/media/{id}/file` (`Cache-Control: public, max-age=60`).
- Khu: như E02, `artifactCount` chỉ đếm hiện vật `PUBLISHED`; sắp theo `sort_order`.
- `GET /public/artifacts`: `q` tìm trong `name` và `summary` (`FR31`), không phân biệt hoa thường và dấu (`unaccent`); `zoneId` `0` hoặc bỏ trống là mọi khu. `pageSize` mặc định `20`, tối đa `100`. Sắp theo khu rồi theo mã. Trả `{ items: [Hiện vật (thẻ)], total }`.
- Triển lãm (thẻ): `{ id, title, summary, startDate, endDate, phase, hasCover, artifactCount, artifactCoverMediaId }`; `artifactCoverMediaId` là ảnh đại diện `PUBLIC` của hiện vật đầu tiên (`null` nếu không có), dùng khi chưa có ảnh bìa. `?phase=` là `CURRENT`, `UPCOMING`, `PAST` hoặc bỏ trống, khác: `400 INVALID_INPUT`. Sắp theo ngày bắt đầu. Trả `{ items, total }`.
- Triển lãm (chi tiết): thẻ thêm `description, publishedAt, items: [{ artifactId, caption, code, name, zoneName, dating, coverMediaId }]`; `items` theo thứ tự trưng bày và chỉ gồm hiện vật `PUBLISHED`.
- `GET /public/home`: `{ zones: [Khu], currentExhibitions: [Triển lãm (thẻ)], featuredArtifacts: [Hiện vật (thẻ)] }`. Hiện vật nổi bật là tối đa **8** hiện vật có ảnh đại diện `PUBLIC`, mới xuất bản nhất.
- `GET /public/visit-info` (`FR29`): `{ address, ticketTypes: [{ id, name, audience, price, active }], timeSlots: [{ id, startTime, endTime, capacity }], closedDays: [{ date, reason }] }`; chỉ loại vé `active = TRUE`; `closedDays` là tối đa **10** ngày đóng cửa từ hôm nay trở đi.

---

### E05 – Bán vé và soát vé

| Phương thức | Đường dẫn | Ai gọi | FR |
|---|---|---|---|
| `GET`, `POST` | `/ticket-types` | QL (`ManagerOnly`) | FR34 |
| `PUT`, `DELETE` | `/ticket-types/{id}` | QL (`ManagerOnly`) | FR34, FR35 |
| `GET`, `POST` | `/time-slots` | QL (`ManagerOnly`) | FR36 |
| `PUT`, `DELETE` | `/time-slots/{id}` | QL (`ManagerOnly`) | FR36 |
| `GET`, `POST` | `/closed-days` | QL (`ManagerOnly`) | FR37 |
| `DELETE` | `/closed-days/{date}` | QL (`ManagerOnly`) | FR37 |
| `GET` | `/public/ticket-types` | mọi người | FR35, FR38 |
| `GET` | `/public/availability?date=` | mọi người | FR38 |
| `POST` | `/orders` | TV (`MemberOnly`) | FR38, FR39 |
| `GET` | `/orders/mine` | TV (`MemberOnly`) | FR42 |
| `GET` | `/payment/return` | trình duyệt (VNPay chuyển về) | FR40 |
| `GET` | `/payment/ipn` | máy chủ VNPay | FR40, NFR06 |
| `POST` | `/check-in` | NV (`TicketStaffOnly`) | FR43–FR45 |

#### 1. Quản lý loại vé (`TicketTypeController`)
- `GET /ticket-types`: trả `200 { items: [TicketType], total }` (gồm cả `active: false`, sắp theo `id`).
  - Mẫu `TicketType`: `{ "id": 1, "name": "Người lớn", "audience": "Khách từ 16 đến 59 tuổi", "price": 40000, "active": true }`.
- `POST /ticket-types` & `PUT /ticket-types/{id}`:
  - Body: `{ "name": "Người lớn", "audience": "Khách từ 16 đến 59 tuổi", "price": 40000, "active": true }` (`name` không rỗng, `audience` là chuỗi, `price` số nguyên `>= 0`, `active` tùy chọn mặc định `true`).
  - Response: `201` (tạo mới) hoặc `200` (cập nhật) trả `TicketType`.
  - Lỗi: `400 INVALID_INPUT`, `404 NOT_FOUND` (`"Không tìm thấy loại vé"` khi `PUT`).
- `DELETE /ticket-types/{id}`: trả `204 No Content`.
  - Lỗi: `404 NOT_FOUND`, `409 TICKET_TYPE_IN_USE` (`"Loại vé đã có người mua, chỉ có thể tắt"` — bắt SQLSTATE `23503`).
- `GET /public/ticket-types`: trả `200 { items: [TicketType], total }` chỉ gồm các loại vé đang bật (`active = TRUE`).

#### 2. Quản lý khung giờ và ngày đóng cửa (`TimeSlotController`)
- `GET /time-slots`: trả `200 { items: [TimeSlot], total }`, sắp theo `startTime`.
  - Mẫu `TimeSlot`: `{ "id": 1, "startTime": "08:00", "endTime": "10:00", "capacity": 100 }`.
- `POST /time-slots` & `PUT /time-slots/{id}`:
  - Body: `{ "startTime": "08:00", "endTime": "10:00", "capacity": 100 }` (giờ `HH:MM`, `startTime < endTime`, `capacity > 0`).
  - Response: `201` (tạo) hoặc `200` (sửa) trả `TimeSlot`.
  - Lỗi: `400 INVALID_INPUT`, `404 NOT_FOUND` (`"Không tìm thấy khung giờ"` khi `PUT`), `409 TIME_SLOT_OVERLAP` (`"Khung giờ chồng với khung giờ đã có"` — bắt SQLSTATE `23P01` từ `EXCLUDE USING gist`; hai khung liền kề như `08:00–10:00` và `10:00–12:00` hợp lệ).
- `DELETE /time-slots/{id}`: trả `204 No Content`.
  - Lỗi: `404 NOT_FOUND`, `409 TIME_SLOT_IN_USE` (`"Khung giờ đã có đơn vé, không xóa được"` — bắt SQLSTATE `23503`).
- `GET /closed-days`: trả `200 { items: [{ "date": "2026-12-01", "reason": "Bảo trì" }], total }`.
- `POST /closed-days`: body `{ "date": "YYYY-MM-DD", "reason": "..." }` (`reason` tùy chọn mặc định `""`; upsert theo `day`), trả `201 { "date", "reason" }`. Lỗi: `400 INVALID_INPUT`.
- `DELETE /closed-days/{date}`: `{date}` dạng `YYYY-MM-DD`, trả `204 No Content`. Lỗi: `400 INVALID_INPUT`, `404 NOT_FOUND` (`"Không tìm thấy ngày đóng cửa"`).

#### 3. Kiểm tra chỗ trống, đặt vé và vé của tôi (`TicketOrderController`)
- `GET /public/availability?date=YYYY-MM-DD`:
  - `date` phải nằm trong `[today .. today + 30]` theo giờ Việt Nam (`Asia/Ho_Chi_Minh`).
  - Response `200`:
    ```json
    {
      "date": "2026-12-05",
      "closed": false,
      "reason": "",
      "slots": [
        { "id": 1, "startTime": "08:00", "endTime": "10:00", "capacity": 100, "remaining": 82 }
      ]
    }
    ```
    Nếu `closed: true` thì `slots: []`. Khung giờ đã qua trong ngày hôm nay tự ẩn khỏi `slots`.
  - Lỗi: `400 INVALID_INPUT` (sai dạng ngày), `400 DATE_OUT_OF_RANGE` (`"Chỉ bán vé cho hôm nay và 30 ngày tới"`).
- `POST /orders` (`MemberOnly` — nhân viên gọi trả `403 FORBIDDEN`):
  - Body:
    ```json
    {
      "visitDate": "2026-12-05",
      "timeSlotId": 1,
      "items": [
        { "ticketTypeId": 1, "quantity": 2 },
        { "ticketTypeId": 3, "quantity": 1 }
      ]
    }
    ```
  - Quy tắc: `items` gồm từ **1 đến 10** vé (`MAX_TICKETS_PER_ORDER = 10`), mỗi `ticketTypeId` chỉ 1 dòng (`quantity > 0`), bỏ qua mọi trường lạ (`memberId`, `price`). Giao dịch CSDL khóa hàng `time_slots` (`SELECT ... FOR UPDATE`), đếm chỗ đang giữ (`PAID` + `USED` + `PENDING` chưa quá `expires_at`), khóa hàng `ticket_types` (`FOR SHARE OF t`) để tính tổng tiền phía máy chủ (`NFR07`, `NFR08`), giữ chỗ **15 phút** (`HOLD_MINUTES = 15`).
  - Response `201`:
    ```json
    {
      "code": "A1B2C3D4E5F6",
      "visitDate": "2026-12-05",
      "timeSlotId": 1,
      "status": "PENDING",
      "totalAmount": 90000,
      "expiresAt": "2026-11-28T10:15:00Z",
      "paymentUrl": "https://sandbox.vnpayment.vn/paymentv2/vpcpay.html?..."
    }
    ```
  - Lỗi:
    - `400 INVALID_INPUT`: sai ngày, hoặc không chọn khung giờ / ngoài `1..10` vé / trùng `ticketTypeId`
    - `400 DATE_OUT_OF_RANGE`: `"Chỉ bán vé cho hôm nay và 30 ngày tới"`
    - `400 CLOSED_DAY`: `"Bảo tàng đóng cửa ngày này"`
    - `400 SLOT_UNAVAILABLE`: `"Khung giờ không tồn tại hoặc đã qua"`
    - `400 TICKET_TYPE_UNAVAILABLE`: `"Có loại vé không tồn tại hoặc đã ngừng bán"`
    - `409 SOLD_OUT`: `"Khung giờ này chỉ còn N chỗ"`
- `GET /orders/mine` (`MemberOnly`, `FR42`):
  - Đơn của Thành viên đang đăng nhập, ngày tham quan mới nhất trước (`visit_date DESC, start_time DESC, id DESC`):
    `{ "items": [TicketOrder], "total": n }`.
  - `TicketOrder`: `{ code, status, visitDate, startTime, endTime, totalAmount, checkedInAt, createdAt, expiresAt, items: [{ name, quantity, unitPrice }] }`. `code` cũng là nội dung mã QR; giao diện chỉ hiện QR khi `status` là `PAID` hoặc `USED`. `expiresAt` chỉ có ý nghĩa khi `PENDING`. Thời điểm theo giờ Việt Nam dạng `2026-11-21T09:05:00+07:00`.

#### 4. Kết quả thanh toán & IPN VNPay (`TicketOrderController`)
- `GET /payment/return` (tham số `vnp_*` từ VNPay):
  - Kiểm tra chữ ký HMAC-SHA512 (`VnpayGateway::verify`). **Không** đổi trạng thái đơn (chỉ đọc trạng thái hiện tại để hiển thị).
  - Response `200`: `PaymentResult` = các trường của `TicketOrder` cộng thêm `"responseCode": "00"`.
  - Lỗi: `400 INVALID_SIGNATURE` (`"Kết quả thanh toán không hợp lệ"`), `404 NOT_FOUND` (`"Không tìm thấy đơn vé"`).
- `GET /payment/ipn` (máy chủ VNPay gọi về, tham số `vnp_*`):
  - Kiểm tra chữ ký HMAC-SHA512, kiểm tra tồn tại đơn (`vnp_TxnRef`), số tiền (`vnp_Amount == totalAmount * 100`), trạng thái và kết quả giao dịch.
  - Luôn trả HTTP `200 OK` theo quy ước phản hồi IPN của VNPay:

  | `RspCode` | `Message` | Ý nghĩa & Hành động máy chủ |
  |---|---|---|
  | `"00"` | `"Confirm Success"` | Chữ ký hợp lệ; nếu `vnp_ResponseCode == "00"` & `vnp_TransactionStatus == "00"` và đơn `PENDING` còn hạn giữ chỗ → chuyển `PAID`, ghi `paid_at`, gửi email vé kèm ảnh QR (`cid:qr`) ở luồng nền (`Mailer`). Nếu VNPay báo giao dịch thất bại (`!= "00"`) → giữ đơn `PENDING` tới khi hết giữ chỗ. |
  | `"01"` | `"Order not found"` | Không tìm thấy đơn theo `vnp_TxnRef`. |
  | `"02"` | `"Order already confirmed"` | Đơn đã `PAID`/`USED` (idempotency — không gửi trùng email) hoặc đơn đã hết giữ chỗ/bị hủy (`CANCELLED`, ghi log đối soát). |
  | `"04"` | `"Invalid amount"` | `vnp_Amount` không khớp `totalAmount * 100`. |
  | `"97"` | `"Invalid signature"` | Sai chữ ký HMAC-SHA512 (`NFR06`). |

#### 5. Soát vé QR (`CheckInController`)
- `POST /check-in` (`TicketStaffOnly`, `FR43`–`FR45`):
  - Body: `{ "code": "A1B2C3D4E5F6" }`. Controller tự loại bỏ khoảng trắng và ép chữ hoa; rỗng hoặc dài `> 64` ký tự trả `400 INVALID_INPUT` (`"Cần có mã vé"`).
  - Thực thi câu cập nhật nguyên tử `UPDATE ticket_orders SET status = 'USED', checked_in_at = now() WHERE code = $1 AND status = 'PAID' AND visit_date = VN_NOW::date`.
  - Response `200 OK` cho cả vé hợp lệ và vé không hợp lệ (`{ "valid": bool, "reason": string, "order": TicketOrder | null }`):
    - Hợp lệ: `valid: true`, `reason: ""`, `order` có `status: "USED"`, `checkedInAt` đã gán, kèm `items` để nhân viên đếm đủ số khách trong đoàn (soát **1 lần duy nhất cho cả đoàn**, không kiểm tra khung giờ — `FR44`).
    - Không hợp lệ (`valid: false`):
      - Không có mã: `order: null`, `reason: "Mã vé không tồn tại"`
      - `PENDING`: `reason: "Vé chưa được thanh toán"`
      - `CANCELLED`: `reason: "Đơn đã bị hủy vì quá hạn thanh toán"`
      - `USED`: `reason: "Vé đã được sử dụng lúc HH:MM ngày dd/mm/yyyy"`
      - `PAID` nhưng `visit_date != today_vn`: `reason: "Vé dành cho ngày dd/mm/yyyy, không phải hôm nay"`

---

### E06 – Báo cáo (`ReportController`)

| Phương thức | Đường dẫn | Ai gọi | FR |
|---|---|---|---|
| `GET` | `/reports/revenue?from=&to=` | QL (`ManagerOnly`) | FR46 |

- Tham số query: `from`, `to` dạng `YYYY-MM-DD`, bắt buộc `from <= to` và khoảng ngày không quá **366 ngày** (`RevenueQuery::MAX_DAYS = 366`).
- Response `200`:

```json
{
  "from": "2026-11-01",
  "to": "2026-11-30",
  "revenue": 1240000,
  "ticketsSold": 38,
  "visitors": 25,
  "byTicketType": [
    { "name": "Người lớn", "revenue": 800000, "ticketsSold": 20, "visitors": 15 }
  ],
  "byDay": [
    { "date": "2026-11-01", "revenue": 40000, "ticketsSold": 1, "visitors": 1 }
  ]
}
```

- Quy tắc nghiệp vụ (`FR46`, `NFR08`):
  - `revenue` và `ticketsSold` tính theo ngày thanh toán (`paid_at` theo múi giờ `Asia/Ho_Chi_Minh`) của các đơn `PAID` hoặc `USED`, nhân với `order_items.unit_price` (giữ nguyên giá lúc mua dù giá loại vé thay đổi về sau).
  - `visitors` tính theo ngày soát vé (`checked_in_at` theo múi giờ `Asia/Ho_Chi_Minh`) của các đơn `USED`, cộng `order_items.quantity`.
  - `byDay` dùng `generate_series` trả đủ mọi ngày trong `[from, to]` (ngày không có số liệu trả `0`). Không trả thông tin cá nhân hay mã đơn khách hàng.
- Lỗi: `400 INVALID_INPUT` (thiếu/sai định dạng ngày, `from > to`, hoặc `> 366` ngày), `401 UNAUTHENTICATED`, `403 FORBIDDEN`.

---

### E07 – Trải nghiệm tại bảo tàng (`PublicController`, `MediaController`)

Mở rộng sau buổi bảo vệ: dòng thời gian hiện vật, thuyết minh giọng nói và trợ lý hỏi đáp.

| Phương thức | Đường dẫn | Ai gọi | FR |
|---|---|---|---|
| `GET` | `/public/timeline` | Công khai | FR47 |
| `POST` | `/artifacts/{id}/narration` | CV (`CuratorOnly`) | FR49 |
| `GET` | `/public/media/{id}/file` | Công khai | FR50 |
| `POST` | `/public/questions` | Công khai | FR51, FR52, FR53 |
| `POST` | `/public/questions/{id}/feedback` | Công khai | FR54 |
| `GET` | `/assistant/questions?filter=` | QL, CV, BTV (`ContentStaff`) | FR54 |

- `GET /public/timeline`: `{ items, total }`, mọi hiện vật Đã xuất bản có năm, xếp theo `yearFrom`, `yearTo`; mỗi mục như thẻ ở `GET /public/artifacts`.
- `yearFrom`, `yearTo` (FR48) có trong thẻ, chi tiết và body `POST`, `PUT /artifacts`: số nguyên khác 0, số âm là trước Công nguyên. Phải gửi cả hai với `yearFrom <= yearTo`, hoặc bỏ cả hai (`null`) để hiện vật không lên dòng thời gian; sai thì `400 INVALID_INPUT`.
- `POST /artifacts/{id}/narration`: `multipart/form-data`, đúng một file MP3 ở trường `file`, tối đa **10 MB** (xét nội dung, không xét đuôi), sai thì `400 INVALID_FILE`. Mỗi hiện vật một bản, tải bản mới thì thay bản cũ. Bản mới là `INTERNAL` và đưa hồ sơ về Nháp như ảnh (`FR11`); đặt Công khai, xóa qua `/media/{id}`. Trả `201 Media`.
- Biên tập viên sửa tóm tắt hoặc bài giới thiệu thì bản thuyết minh tự về `INTERNAL`, vì lời đọc không còn khớp với chữ.
- `GET /public/media/{id}/file` nhận header `Range` một đoạn: trả `206` kèm `Content-Range`, để trình duyệt tua được (Safari bắt buộc). `Range` sai hoặc nhiều đoạn thì trả cả file, `200`.
- `POST /public/questions` body `{ question, history?: [{ question, answer, codes? }], artifactCode? }`: `question` tối đa 500 ký tự; `history` chỉ dùng 3 lượt cuối, `codes` là mã các hiện vật đã hiện thẻ ở lượt đó; `artifactCode` là hiện vật khách đang mở, để hiểu "hiện vật này". Trả `{ id, answer, sources: [{ code, name, dating, coverMediaId }], followUps: [câu hỏi] }`; `answer` là Markdown đơn giản, `sources` tối đa 12 hiện vật được nhắc, `followUps` tối đa 3 câu gợi ý. Câu hỏi được gửi cùng dữ liệu công khai tới dịch vụ AI cấu hình bằng `AI_*`, và lưu 90 ngày không kèm tài khoản hay địa chỉ IP; `id` dùng để gửi đánh giá, `null` nếu không lưu được.
  Lỗi: `400 INVALID_INPUT`; `429 TOO_MANY_QUESTIONS` khi một khách hỏi quá 20 câu trong 10 phút hoặc tổng số câu quá `AI_DAILY_LIMIT` trong 24 giờ; `503 AI_NOT_CONFIGURED`, `503 AI_UNAVAILABLE`.
- `POST /public/questions/{id}/feedback` body `{ helpful: true|false }`: trả `204`; gửi lại thì thay đánh giá cũ. `404 NOT_FOUND` nếu không có câu này.
- `GET /assistant/questions`: tối đa 200 câu mới nhất, `{ items: [{ id, askedAt, question, answer, unanswered, helpful }], total }`. `filter` là `unanswered` (bảo tàng chưa có thông tin), `unhelpful` (khách báo chưa đúng) hoặc bỏ trống.
