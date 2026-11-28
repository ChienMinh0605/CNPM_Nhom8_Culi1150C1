# API – bản nháp

> **Đây là bản nháp** để nhóm bàn ở giai đoạn thiết kế chi tiết. Đường dẫn và dữ liệu có thể đổi.
> Hiện backend mới cài `GET /api/health` và `GET /api/health/db`.

## Quy ước chung

- Tiền tố: `/api/v1`. Dữ liệu vào và ra là JSON, UTF-8.
- Đăng nhập trả về JWT; các yêu cầu sau gửi kèm header `Authorization: Bearer <token>`.
  Token hết hạn sau 8 giờ, và hết hiệu lực ngay khi đăng xuất hoặc tài khoản bị khóa.
- Ngày dạng `YYYY-MM-DD`, thời điểm dạng ISO 8601; tiền là số nguyên VNĐ. Giao diện tự định dạng lại (NFR10).
- Danh sách có phân trang: tham số `page` (từ 1) và `pageSize`; kết quả `{ "items": [...], "total": n }`.
- Lỗi trả về cùng một dạng:

```json
{ "error": { "code": "FORBIDDEN", "message": "Bạn không có quyền thực hiện thao tác này" } }
```

| Mã HTTP | Khi nào |
|---|---|
| 400 | Dữ liệu vào sai |
| 401 | Chưa đăng nhập hoặc token hết hạn |
| 403 | Không đúng vai trò (NFR03) |
| 404 | Không tìm thấy, hoặc nội dung chưa xuất bản khi gọi từ cổng công khai (NFR04) |
| 409 | Xung đột: email trùng, hết chỗ, khung giờ chồng nhau |

## Danh sách endpoint dự kiến

Vai trò: QTV = Quản trị viên, QL = Quản lý bảo tàng, CV = Chuyên viên sưu tập, BTV = Biên tập viên,
NV = Nhân viên quầy vé, TV = Thành viên.

### E01 – Người dùng

| Phương thức | Đường dẫn | Ai gọi | FR |
|---|---|---|---|
| POST | `/auth/login` | mọi người | FR01, FR02 |
| POST | `/auth/logout` | đã đăng nhập | FR03 |
| POST | `/auth/forgot-password` | mọi người | FR04 |
| POST | `/auth/reset-password` | mọi người | FR04 |
| POST | `/auth/register` | khách | FR08 |
| GET | `/auth/me` | đã đăng nhập | FR01, FR07 |
| GET, POST | `/accounts` | QTV | FR05 |
| PUT | `/accounts/{id}` | QTV | FR06 |
| POST | `/accounts/{id}/lock`, `/accounts/{id}/unlock` | QTV | FR06 |

Quên mật khẩu (US02, FR04):

- `POST /auth/forgot-password` body `{ email }`: luôn trả 200 `{ message }` dù email có tài khoản hay
  không, để không lộ email nào đã đăng ký. Email đúng dạng của tài khoản chưa bị khóa thì gửi thư có
  liên kết `{FRONTEND_URL}/#/dat-lai-mat-khau?token=...`, hết hạn sau 30 phút, dùng một lần. Email sai
  dạng: 400 `INVALID_INPUT`.
- `POST /auth/reset-password` body `{ token, password }`: mật khẩu theo NFR02 (sai: 400
  `INVALID_INPUT`); token không có, đã dùng hoặc hết hạn: 400 `INVALID_TOKEN`. Đặt mật khẩu mới, mọi
  phiên đăng nhập cũ hết hiệu lực và mọi liên kết đặt lại khác của tài khoản bị hủy. Trả 200
  `{ message }`.
- Thư gửi qua SMTP (`SMTP_URL`); khi phát triển là Mailpit, xem thư ở `http://localhost:8025`.

### E02 – Hiện vật và tài nguyên số

Nhân viên ở đây là QL, CV, BTV (bộ lọc `ContentStaff`); vai trò khác nhận 403. BTV không thấy
`conservationStatus`, `storageLocation` (bỏ hẳn hai khóa) và ảnh/video Nội bộ.

| Phương thức | Đường dẫn | Ai gọi | FR |
|---|---|---|---|
| GET | `/artifacts?q=&zoneId=&status=&page=&pageSize=` | nhân viên | FR12 |
| POST | `/artifacts` | CV | FR09, FR10 |
| GET | `/artifacts/{id}` | nhân viên | FR12, FR18 |
| PUT, DELETE | `/artifacts/{id}` | CV | FR11 |
| POST | `/artifacts/{id}/media` | CV | FR13 |
| POST | `/artifacts/{id}/videos` | CV | FR13 |
| PUT | `/artifacts/{id}/media-order` | CV | FR14 |
| PUT, DELETE | `/media/{id}` | CV | FR14, FR15, NFR13 |
| GET | `/media/{id}/file` | QL, CV; BTV chỉ ảnh Công khai | FR13 |
| GET | `/zones` | nhân viên | FR16 |
| PUT, DELETE | `/zones/{id}` | CV | FR16 |
| PUT | `/zones/{id}/cover` | CV | FR16 |
| GET | `/public/zones/{id}/cover` | mọi người | FR16, FR30 |

Dữ liệu trả về:

- Khu: `{ id, code, name, periodRange, description, sortOrder, hasCover, artifactCount }`.
- Hiện vật (danh sách): `{ id, code, zoneId, zoneName, name, dating, material, status, coverMediaId,
  updatedAt }`; `coverMediaId` là null nếu không có ảnh đại diện mà người gọi được xem. Danh sách
  sắp theo lần sửa gần nhất, `{ items, total }` với `total` là tổng số khớp.
- Hiện vật (chi tiết) thêm `dimensions, discoveryPlace, conservationStatus, storageLocation,
  expertDescription, createdAt, media: [...]`.
- Media: `{ id, type, title, source, license, visibility, sortOrder, isCover }`, ảnh có thêm
  `contentType`, video có thêm `youtubeId`.

Quy tắc:

- `q` tìm trong mã hoặc tên, không phân biệt hoa thường và dấu. `pageSize` mặc định 20, tối đa 100.
  `status` khác `DRAFT`, `PENDING`, `PUBLISHED`, `UNPUBLISHED`: 400.
- Tạo và sửa hồ sơ: body `{ zoneId, name, dating, material, dimensions?, discoveryPlace?,
  conservationStatus?, storageLocation?, expertDescription? }`. Mã `DCSV-[mã khu]-[4 chữ số]` cấp
  tự động, không dùng lại số đã cấp, đổi khu thì mã giữ nguyên. Khu không tồn tại: 400
  `ZONE_NOT_FOUND`; khu hết 9999 mã: 409 `ZONE_FULL`. Trả chi tiết (tạo: 201).
- Sửa hồ sơ, và mọi thay đổi ảnh/video (thêm, sửa, xóa, sắp thứ tự), đưa hồ sơ Đã xuất bản hoặc
  Đã gỡ về Nháp (FR11).
- Xóa hồ sơ chỉ khi Nháp, không thì 409 `ARTIFACT_NOT_DRAFT`; xóa luôn file ảnh. Trả 204.
- Tải ảnh: `multipart/form-data`, một hoặc nhiều file ở trường `files`. Chỉ nhận JPEG, PNG, WEBP
  (xét nội dung file, không xét đuôi) và tối đa 10 MB mỗi ảnh; có file sai thì 400 `INVALID_FILE`
  và không lưu file nào. Ảnh mới là Nội bộ, nối cuối thứ tự; ảnh đầu tiên của hiện vật thành ảnh
  đại diện. Trả 201 `{ items: [Media...], total }`.
- Thêm video: body `{ url, title? }`, `url` là đường dẫn YouTube (`watch?v=`, `youtu.be/`,
  `embed/`, `shorts/`). Trả 201 Media.
- Sắp thứ tự: body `{ ids: [...], coverId }`, `ids` gồm đúng mọi ảnh/video của hiện vật, `coverId`
  là một ảnh của hiện vật hoặc null. Trả `{ items: [Media...], total }` theo thứ tự mới.
- Sửa media: body `{ title, source, license, visibility }`; `PUBLIC` mà thiếu nguồn hoặc giấy
  phép: 400 (NFR13). Xóa ảnh đại diện thì ảnh còn lại đầu tiên thay vào. Xóa trả 204.
- `GET /media/{id}/file` trả file với `Cache-Control: private, no-store`; video: 404.
- Sửa khu: body `{ name, periodRange, description }`. Mã khu không sửa được. Xóa khu còn hiện
  vật: 409 `ZONE_HAS_ARTIFACTS`. Ảnh bìa: `multipart/form-data`, đúng một file ở trường `file`,
  cùng quy tắc ảnh; trả Khu.

### E03 – Biên tập và duyệt

`{type}` nhận `artifact` (hiện vật) và `exhibition` (triển lãm, FR27); loại khác: 404 `NOT_FOUND`.

| Phương thức | Đường dẫn | Ai gọi | FR |
|---|---|---|---|
| PUT | `/artifacts/{id}/public-description` | BTV | FR17, FR19, FR20 |
| GET | `/contents/mine?status=` | BTV | FR21 |
| POST | `/contents/{type}/{id}/submit` | BTV người viết | FR19 |
| GET | `/contents/pending` | QL | FR22 |
| POST | `/contents/{type}/{id}/approve` | QL | FR23 |
| POST | `/contents/{type}/{id}/reject` | QL | FR23 |
| POST | `/contents/{type}/{id}/unpublish` | QL | FR24 |
| GET | `/exhibitions?status=` | QL (mọi triển lãm), BTV (của mình) | FR21, FR24 |
| POST | `/exhibitions` | BTV | FR25, FR26 |
| GET | `/exhibitions/{id}` | QL, BTV người tạo | FR22 |
| PUT, DELETE | `/exhibitions/{id}` | BTV người tạo | FR25, FR26 |
| PUT | `/exhibitions/{id}/cover` | BTV người tạo | FR25 |
| GET | `/exhibitions/{id}/cover` | QL, BTV người tạo | FR22 |

Dữ liệu trả về:

- `ContentItem`: `{ type, id, title, code, status, summary, rejectReason, editorName, submittedAt,
  updatedAt }`; `title` là tên hiện vật hoặc tên triển lãm, `code` của triển lãm là `""`; `rejectReason`, `editorName`, `submittedAt` là null nếu
  không có. Danh sách trả `{ items, total }`, không phân trang.
- `GET /artifacts/{id}` (mọi vai trò được xem) có thêm `summary, publicDescription, editorId,
  editorName, rejectReason, submittedAt, publishedAt` (null nếu chưa có). `GET /artifacts` không đổi.

Quy tắc:

- Người viết của hiện vật là BTV đầu tiên lưu bài (`editor_id`); BTV khác lưu hoặc gửi duyệt: 403
  `NOT_OWNER`. CV sửa hồ sơ không đổi người viết và bài.
- Lưu bài: body `{ summary, publicDescription }`, cả hai là chuỗi (được rỗng khi Nháp). Tóm tắt
  tối đa 200, bài tối đa 20000 ký tự Unicode: 400 `INVALID_INPUT`. Bài là Markdown (tiêu đề
  `#`–`###`, đoạn văn, `**đậm**`, `*nghiêng*`, danh sách `- ` và `1. `, ảnh `![chú thích](media:ID)`);
  mọi `media:ID` phải là ảnh Công khai của chính hiện vật, sai: 400 `INVALID_INPUT`. Nháp: lưu; Đã xuất
  bản hoặc Đã gỡ: lưu và về Nháp (FR20); Chờ duyệt: 409 `CONTENT_LOCKED` (FR19). Trả chi tiết hiện
  vật dạng BTV.
- `status` của `/contents/mine` khác `DRAFT`, `PENDING`, `PUBLISHED`, `UNPUBLISHED`: 400. Sắp theo lần
  sửa gần nhất. `/contents/pending` sắp theo lần gửi duyệt, cũ nhất trước.
- Gửi duyệt: Nháp → Chờ duyệt, xóa lý do từ chối cũ. Thiếu tóm tắt hoặc bài: 400 `INCOMPLETE` (nêu
  thiếu gì).
- Duyệt: Chờ duyệt → Đã xuất bản. Từ chối: body `{ reason }` không rỗng (400), Chờ duyệt → Nháp và
  lưu lý do. Gỡ: Đã xuất bản → Đã gỡ.
- Sai trạng thái nguồn: 409 `INVALID_STATE`. Mỗi lần chuyển là một câu `UPDATE` có điều kiện trạng
  thái nguồn nên hai người bấm cùng lúc chỉ một người thành công. Bốn thao tác chuyển trạng thái
  trả `ContentItem` sau khi chuyển.
- Xem trước (FR22) không có endpoint riêng: giao diện dựng từ `GET /artifacts/{id}` hoặc
  `GET /exhibitions/{id}`.

Triển lãm (US11, FR25–FR27):

- Body tạo và sửa: `{ title, summary, description, startDate, endDate, items: [{ artifactId, caption }] }`.
  `title` không rỗng, tối đa 200 ký tự; `summary` (giới thiệu ngắn hiện ở thẻ) tối đa 200,
  `description` (bài giới thiệu, cùng tập con Markdown với hiện vật) tối đa 20000, cả hai được rỗng
  khi Nháp; `startDate`, `endDate` dạng `YYYY-MM-DD`, `endDate` phải sau `startDate`; `items` theo
  thứ tự trưng bày, tối đa 100, không trùng hiện vật, `caption` (lời dẫn) tối đa 2000 ký tự. Sai:
  400 `INVALID_INPUT`. Hiện vật không ở trạng thái Đã xuất bản: 400 `INVALID_INPUT` (FR26).
  Tạo trả 201, người tạo là người viết (`editorId`).
- Sửa và đổi ảnh bìa theo cùng quy tắc với bài hiện vật: BTV khác 403 `NOT_OWNER`, Chờ duyệt 409
  `CONTENT_LOCKED`, Đã xuất bản hoặc Đã gỡ thì về Nháp (FR20). Ảnh bìa: `multipart/form-data`,
  đúng một file ở trường `file`, cùng quy tắc ảnh. Xóa: chỉ khi Nháp, không thì 409 `NOT_DRAFT`;
  trả 204.
- Gửi duyệt cần đủ tóm tắt, bài giới thiệu, ảnh bìa và ít nhất một hiện vật: thiếu thì 400
  `INCOMPLETE` nêu thiếu gì.
- `GET /exhibitions/{id}` của BTV khác: 403 `NOT_OWNER`. CV, NV, QTV: 403.
- Triển lãm (chi tiết): `{ id, title, summary, description, startDate, endDate, phase, status,
  hasCover, editorId, editorName, rejectReason, submittedAt, publishedAt, createdAt, updatedAt,
  items: [{ artifactId, caption, code, name, zoneName, dating, status, coverMediaId }] }`. `phase`
  là `CURRENT` (đang diễn ra), `UPCOMING` (sắp diễn ra) hoặc `PAST` (đã kết thúc), tính theo ngày
  giờ Việt Nam, ngày kết thúc vẫn tính là đang diễn ra. `coverMediaId` của hiện vật theo quyền người
  xem như `GET /artifacts`.
- `GET /exhibitions` trả `{ items: [Triển lãm (tóm tắt)], total }`, sắp theo lần sửa gần nhất;
  tóm tắt là `{ id, title, summary, startDate, endDate, phase, status, hasCover, artifactCount,
  editorName, updatedAt }`.

### E04 – Cổng công khai (không cần đăng nhập, chỉ trả nội dung Đã xuất bản)

| Phương thức | Đường dẫn | FR |
|---|---|---|
| GET | `/public/home` | FR28 |
| GET | `/public/visit-info` | FR29 |
| GET | `/public/zones` | FR30 |
| GET | `/public/zones/{id}/cover` | FR16, FR30 |
| GET | `/public/artifacts?q=&zoneId=&page=&pageSize=` | FR30, FR31 |
| GET | `/public/artifacts/{code}` | FR32 |
| GET | `/public/media/{id}/file` | FR32, NFR04 |
| GET | `/public/exhibitions?phase=` | FR33 |
| GET | `/public/exhibitions/{id}` | FR33 |
| GET | `/public/exhibitions/{id}/cover` | FR33 |

Mọi đường ở đây chỉ trả nội dung Đã xuất bản; hiện vật, triển lãm, ảnh chưa xuất bản hoặc Nội bộ
trả 404 `NOT_FOUND`, kể cả khi biết đường dẫn (NFR04). Không bao giờ có `conservationStatus`,
`storageLocation`, người viết, lý do từ chối.

- Hiện vật (thẻ): `{ id, code, zoneId, zoneName, name, dating, material, summary, coverMediaId }`;
  `coverMediaId` chỉ là ảnh đại diện Công khai, null nếu không có.
- Hiện vật (chi tiết, FR32): thẻ thêm `dimensions, discoveryPlace, publicDescription, publishedAt,
  media: [...]`; `media` chỉ gồm ảnh và video Công khai, cùng dạng Media của E02. Ảnh xem qua
  `/public/media/{id}/file` (`Cache-Control: public, max-age=60`).
- Khu: như E02, `artifactCount` chỉ đếm hiện vật Đã xuất bản; sắp theo thứ tự thời gian.
- `GET /public/artifacts`: `q` tìm trong tên và tóm tắt (FR31), không phân biệt hoa thường và dấu;
  `zoneId` 0 hoặc bỏ trống là mọi khu. `pageSize` mặc định 20, tối đa 100. Sắp theo khu rồi theo
  mã. Trả `{ items: [Hiện vật (thẻ)], total }`.
- Triển lãm (thẻ): `{ id, title, summary, startDate, endDate, phase, hasCover, artifactCount,
  artifactCoverMediaId }`; `phase` như ở E03; `artifactCoverMediaId` là ảnh đại diện Công khai của
  hiện vật đầu tiên (null nếu không có), giao diện dùng khi chưa có ảnh bìa. `?phase=` là `CURRENT`, `UPCOMING`, `PAST` hoặc bỏ trống (mọi triển lãm),
  khác: 400. Sắp theo ngày bắt đầu. Trả `{ items, total }`.
- Triển lãm (chi tiết): thẻ thêm `description, publishedAt, items: [{ artifactId, caption, code,
  name, zoneName, dating, coverMediaId }]`; `items` theo thứ tự trưng bày và chỉ gồm hiện vật Đã
  xuất bản.
- `GET /public/home`: `{ zones: [Khu], currentExhibitions: [Triển lãm (thẻ)], featuredArtifacts:
  [Hiện vật (thẻ)] }`. Hiện vật nổi bật là 8 hiện vật có ảnh đại diện Công khai, mới xuất bản nhất.
- `GET /public/visit-info` (FR29): `{ address, ticketTypes: [{ id, name, audience, price, active }],
  timeSlots: [{ id, startTime, endTime, capacity }], closedDays: [{ date, reason }] }`; chỉ loại vé
  đang bán; `closedDays` là tối đa 10 ngày đóng cửa từ hôm nay trở đi. Giờ mở cửa giao diện tự tính
  từ khung giờ đầu và cuối.

### E05 – Bán vé và soát vé

| Phương thức | Đường dẫn | Ai gọi | FR |
|---|---|---|---|
| GET, POST | `/ticket-types` | QL | FR34 |
| PUT, DELETE | `/ticket-types/{id}` | QL | FR34, FR35 |
| GET, POST | `/time-slots` | QL | FR36 |
| PUT, DELETE | `/time-slots/{id}` | QL | FR36 |
| GET, POST, DELETE | `/closed-days` | QL | FR37 |
| GET | `/public/ticket-types` | mọi người | FR35, FR38 |
| GET | `/public/availability?date=` | mọi người | FR38 |
| POST | `/orders` | TV | FR38, FR39 |
| GET | `/orders/mine` | TV | FR42 |
| GET | `/payment/return` | trình duyệt (VNPay chuyển về) | FR40 |
| GET | `/payment/ipn` | máy chủ VNPay | FR40, NFR06 |
| POST | `/check-in` | NV | FR43–FR45 |

- `GET /orders/mine` (FR42): đơn của Thành viên đang đăng nhập, ngày tham quan mới nhất trước:
  `{ items: [{ code, status, visitDate, startTime, endTime, totalAmount, checkedInAt, createdAt,
  expiresAt, items: [{ name, quantity, unitPrice }] }], total }`. `code` cũng là nội dung mã QR;
  giao diện chỉ hiện QR khi `status` là `PAID` hoặc `USED`. `expiresAt` (hạn giữ chỗ) chỉ có ý nghĩa
  khi `PENDING`. Thời điểm theo giờ Việt Nam dạng `2026-11-21T09:05:00+07:00`.
- Thanh toán thành công (IPN chuyển đơn sang `PAID`) thì gửi email vé cho Thành viên, kèm ảnh mã QR
  (FR40). Gửi ở nền; gửi lỗi chỉ ghi log, không đổi kết quả IPN.

### E06 – Báo cáo

| Phương thức | Đường dẫn | Ai gọi | FR |
|---|---|---|---|
| GET | `/reports/revenue?from=&to=` | QL | FR46 |

- `from`, `to` dạng `YYYY-MM-DD`, `from` ≤ `to`, tối đa 366 ngày; sai: 400 `INVALID_INPUT`.
- Trả `{ from, to, revenue, ticketsSold, visitors, byTicketType: [{ name, revenue, ticketsSold,
  visitors }], byDay: [{ date, revenue, ticketsSold, visitors }] }`. Doanh thu và vé bán tính theo
  ngày thanh toán của đơn `PAID` hoặc `USED`, theo giá lúc mua (NFR08); khách vào cổng tính theo
  ngày soát của đơn `USED`, cộng số lượng các dòng vé. Ngày theo giờ Việt Nam. `byDay` có đủ mọi
  ngày trong khoảng (ngày không có số liệu là 0). Không có thông tin cá nhân hay mã đơn.
