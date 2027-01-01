# Ma trận Truy vết Yêu cầu Hai chiều (RTM) & Đặc tả Ca Kiểm thử Trọng yếu — DCSV Digital CMS

Tài liệu này thiết lập **Ma trận truy vết yêu cầu hai chiều (Requirements Traceability Matrix – RTM)** bảo đảm độ phủ **100%** cho toàn bộ **22/22 User Stories (`US01`–`US22`)**, **46/46 Yêu cầu chức năng (`FR01`–`FR46`)** và **13/13 Yêu cầu phi chức năng (`NFR01`–`NFR13`)** trích từ [DacTaYeuCau_DCSV_DigitalCMS.docx](../yeu-cau/DacTaYeuCau_DCSV_DigitalCMS.docx) và [MaTranPhanQuyen_DCSV_DigitalCMS_v10.docx](../yeu-cau/MaTranPhanQuyen_DCSV_DigitalCMS_v10.docx), kèm đặc tả chi tiết **33 ca kiểm thử hệ thống & chấp nhận trọng yếu**.

> **Lưu ý về trạng thái kiểm chứng:** Các cột trạng thái bên dưới phân biệt rõ giữa (i) test đơn vị & widget đã cài đặt sẵn trong mã nguồn (`backend/tests/*.cc`, `frontend/test/*.dart`) chạy qua CI ([ci.yml](../../.github/workflows/ci.yml)), (ii) kiểm chứng hệ thống/NFR tự động qua [kiem-chung-he-thong-va-nfr.py](kiem-chung-he-thong-va-nfr.py) trên môi trường Docker đang chạy, và (iii) kịch bản UAT nghiệm thu với người dùng & trình duyệt.

---

## 1. Bảng 1 — Truy vết đầy đủ 22/22 User Stories (`US01`–`US22`)

| Mã US | Tên User Story | Epic | Tác nhân | FR liên quan | Mã Test Case | File / Công cụ kiểm thử thực tế | Mức V-Model | Trạng thái thiết kế & bộ test |
|---|---|---|---|---|---|---|---|---|
| **US01** | Đăng nhập và đăng xuất | E01 | Người dùng có tài khoản | FR01, FR02, FR03 | `TC-E01-01`, `TC-E01-02` | `AuthUtilsTest.cc`, `ModelsTest.cc`, `auth_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · Integration · System · UAT | Đã có Unit/Widget + Script System |
| **US02** | Quên mật khẩu | E01 | Người dùng có tài khoản | FR04 | `TC-E01-03` | `EmailReportTest.cc` (`PasswordReset`), `password_reset_test.dart` | Unit · Integration · UAT | Đã có Unit/Widget + UAT |
| **US03** | Quản lý tài khoản nhân viên và vai trò | E01 | Quản trị viên | FR05, FR06, FR07 | `TC-E01-04`, `TC-NFR-02` | `AuthUtilsTest.cc`, `ModelsTest.cc`, `auth_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · Integration · System · UAT | Đã có Unit/Widget + Script RBAC |
| **US04** | Đăng ký tài khoản Thành viên | E01 | Khách tham quan | FR08 | `TC-E01-05` | `AuthUtilsTest.cc`, `ModelsTest.cc`, `auth_test.dart` | Unit · System · UAT | Đã có Unit/Widget + Kịch bản UAT |
| **US05** | Quản lý hồ sơ hiện vật | E02 | Chuyên viên sưu tập | FR09, FR10, FR11, FR12 | `TC-E02-01`, `TC-E02-02` | `ArtifactCodeTest.cc`, `ArtifactModelsTest.cc`, `artifacts_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · Integration · System · UAT | Đã có Unit/Widget + Script System |
| **US06** | Quản lý ảnh và tài nguyên số | E02 | Chuyên viên sưu tập | FR13, FR14, FR15 | `TC-E02-03`, `TC-E02-04` | `MediaRulesTest.cc`, `ArtifactModelsTest.cc`, `artifacts_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · Integration · System · UAT | Đã có Unit/Widget + Script NFR04 |
| **US07** | Quản lý khu trưng bày | E02 | Chuyên viên sưu tập | FR16 | `TC-E02-05` | `ArtifactModelsTest.cc` (`ZoneModel`), `artifacts_test.dart` (`ZonesPage`) | Unit · Integration · UAT | Đã có Unit/Widget + Kịch bản UAT |
| **US08** | Viết mô tả công chúng cho hiện vật | E03 | Biên tập viên | FR17, FR18 | `TC-E03-01` | `ContentRulesTest.cc`, `ContentModelsTest.cc`, `contents_test.dart` | Unit · System · UAT | Đã có Unit/Widget + Kịch bản UAT |
| **US09** | Gửi duyệt và chỉnh sửa nội dung | E03 | Biên tập viên | FR19, FR20, FR21 | `TC-E03-02`, `TC-E03-03` | `ContentModelsTest.cc`, `contents_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · Integration · System · UAT | Đã có Unit/Widget + Script System |
| **US10** | Duyệt, xuất bản và gỡ nội dung | E03 | Quản lý bảo tàng | FR22, FR23, FR24 | `TC-E03-03`, `TC-E03-04` | `ContentModelsTest.cc`, `contents_test.dart`, `exhibitions_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · Integration · System · UAT | Đã có Unit/Widget + Script System |
| **US11** | Tạo trang triển lãm | E03 | Biên tập viên | FR25, FR26, FR27 | `TC-E03-05` | `ExhibitionModelsTest.cc`, `exhibitions_test.dart`, `OopDesignTest.cc` *(Task 1)* | Unit · Integration · UAT | Đã có Unit/Widget + Kịch bản UAT |
| **US12** | Xem trang chủ và thông tin tham quan | E04 | Khách tham quan | FR28, FR29 | `TC-E04-01` | `ExhibitionModelsTest.cc` (`PortalModel`), `portal_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · System · UAT | Đã có Unit/Widget + Script NFR01 |
| **US13** | Duyệt hiện vật theo khu trưng bày | E04 | Khách tham quan | FR30 | `TC-E04-02` | `portal_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Integration · System · UAT | Đã có Widget + Script System |
| **US14** | Tìm kiếm hiện vật | E04 | Khách tham quan | FR31 | `TC-E04-03` | `ArtifactModelsTest.cc` (`ArtifactQuery`), `portal_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · Integration · System · UAT | Đã có Unit/Widget + Script `unaccent` |
| **US15** | Xem chi tiết hiện vật | E04 | Khách tham quan | FR32 | `TC-E04-04`, `TC-NFR-03` | `ExhibitionModelsTest.cc` (`PortalModel`), `portal_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · System · UAT | Đã có Unit/Widget + Script NFR04 |
| **US16** | Xem triển lãm trực tuyến | E04 | Khách tham quan | FR33 | `TC-E04-05` | `ExhibitionModelsTest.cc`, `portal_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · System · UAT | Đã có Unit/Widget + Script System |
| **US17** | Thiết lập loại vé và giá vé | E05 | Quản lý bảo tàng | FR34, FR35 | `TC-E05-01` | `ModelsTest.cc` (`TicketTypeModel`), `ticket_settings_page_test.dart` | Unit · Integration · UAT | Đã có Unit/Widget + Kịch bản UAT |
| **US18** | Thiết lập khung giờ, sức chứa và ngày đóng cửa | E05 | Quản lý bảo tàng | FR36, FR37 | `TC-E05-02` | `ModelsTest.cc` (`TimeSlotModel`), `ticket_settings_page_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · Integration · System · UAT | Đã có Unit/Widget + Script `gist` |
| **US19** | Mua vé online | E05 | Thành viên | FR38, FR39, FR40, FR41 | `TC-E05-03`, `TC-E05-04`, `TC-NFR-04`, `TC-NFR-05` | `ModelsTest.cc`, `VnpaySignatureTest.cc`, `EmailReportTest.cc`, `ticket_purchase_page_test.dart`, `payment_result_page_test.dart`, `OopDesignTest.cc` *(Task 1)*, `kiem-chung-he-thong-va-nfr.py` | Unit · Integration · System · UAT | Đã có Unit/Widget + Script NFR06/07 |
| **US20** | Xem vé của tôi | E05 | Thành viên | FR42 | `TC-E05-05` | `EmailReportTest.cc` (`MyOrders`), `my_tickets_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · System · UAT | Đã có Unit/Widget + Script System |
| **US21** | Soát vé bằng mã QR | E05 | Nhân viên quầy vé | FR43, FR44, FR45 | `TC-E05-06`, `TC-E05-07` | `ModelsTest.cc` (`CheckInResultModel`), `check_in_page_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · Integration · System · UAT | Đã có Unit/Widget + Script QR |
| **US22** | Xem báo cáo doanh thu và lượt khách | E06 | Quản lý bảo tàng | FR46 | `TC-E06-01` | `EmailReportTest.cc` (`RevenueQuery`, `RevenueReport`), `reports_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · Integration · System · UAT | Đã có Unit/Widget + Script System |

### Mở rộng sau bảo vệ — Epic E07 (Trải nghiệm tại bảo tàng)

| US | Tên | Epic | Tác nhân | FR | Ca kiểm thử | Kiểm chứng tự động |
|---|---|---|---|---|---|---|
| **US23** | Dòng thời gian hiện vật | E07 | Khách tham quan, Chuyên viên sưu tập (nhập năm) | FR47, FR48 | `TC-E07-01` | `ArtifactModelsTest.cc` (`TimelineYears…`), `timeline_test.dart`, `formatters_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · Widget · System |
| **US25** | Thuyết minh giọng nói | E07 | Khách tham quan, Chuyên viên sưu tập (tải file) | FR49, FR50 | `TC-E07-02` | `MediaRulesTest.cc` (`AudioProblem…`, `ByteRange…`), `contents_test.dart`, `artifacts_test.dart`, `kiem-chung-he-thong-va-nfr.py` |
| **US26** | Trợ lý hỏi đáp AI | E07 | Khách tham quan, nhân viên nội dung (xem câu hỏi) | FR51–FR55 | `TC-E07-03` | `AssistantTest.cc`, `assistant_test.dart`, `assistant_questions_test.dart`, `portal_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · Widget · System |

- **FR47:** Khách kéo trục thời gian hoặc chọn thời kỳ để xem lần lượt các hiện vật đã xuất bản, từ cũ đến mới.
- **FR48:** Chuyên viên nhập khoảng năm của hiện vật (số âm là trước Công nguyên); để trống thì hiện vật không lên dòng thời gian.
- **FR49:** Chuyên viên gắn một file thuyết minh MP3 cho hiện vật; bài giới thiệu thay đổi thì bản thuyết minh về Nội bộ.
- **FR50:** Khách nghe thuyết minh Công khai ngay trên trang hiện vật, tua được.
- **FR51:** Khách hỏi bằng lời, trợ lý trả lời dựa trên bài giới thiệu, triển lãm, giá vé và chỗ còn trống; hiểu hiện vật khách đang mở; kèm thẻ ảnh của hiện vật được nhắc và câu gợi ý hỏi tiếp.
- **FR52:** Giới hạn số câu hỏi của mỗi khách và tổng số câu mỗi ngày.
- **FR53:** Khách nhờ trợ lý lập lộ trình rồi xem lần lượt từng hiện vật, có tiến độ và nút trước, tiếp theo.
- **FR54:** Khách đánh giá câu trả lời; nhân viên nội dung xem câu bảo tàng chưa có thông tin và câu khách báo chưa đúng.
- **FR55:** Khách hỏi bằng giọng nói và nghe đọc câu trả lời, khi trình duyệt và máy hỗ trợ tiếng Việt.

---

## 2. Bảng 2 — Truy vết đầy đủ 46/46 Yêu cầu chức năng (`FR01`–`FR46`)

| Mã FR | Tên yêu cầu (theo SRS) | US | Endpoint / Thành phần cài đặt chính | Mã Test Case | File kiểm thử trực tiếp | Mức V-Model |
|---|---|---|---|---|---|---|
| **FR01** | Đăng nhập | US01 | `POST /api/v1/auth/login`, `GET /api/v1/auth/me`, `AuthService::login`, `router.dart` | `TC-E01-01` | `AuthUtilsTest.cc`, `ModelsTest.cc`, `auth_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · System · UAT |
| **FR02** | Chặn tài khoản bị khóa | US01 | `accounts.locked`, `AuthService::login` (`403 ACCOUNT_LOCKED`), `AuthService::authenticate` | `TC-E01-02` | `auth_test.dart` (mock `ACCOUNT_LOCKED`) | Integration · UAT |
| **FR03** | Đăng xuất | US01 | `POST /api/v1/auth/logout`, `AccountRepository::endSessions` (`session_version + 1`) | `TC-E01-01` | `AuthService.cc`, `AuthFilters.cc` | Integration · UAT |
| **FR04** | Đặt lại mật khẩu | US02 | `POST /api/v1/auth/forgot-password`, `POST /api/v1/auth/reset-password`, `password_resets` (30 phút) | `TC-E01-03` | `EmailReportTest.cc` (`PasswordReset`), `password_reset_test.dart` | Unit · Integration · UAT |
| **FR05** | Tạo tài khoản nhân viên | US03 | `POST /api/v1/accounts`, `StaffAccountRequest::fromJson` (5 vai trò nội bộ) | `TC-E01-04` | `ModelsTest.cc` (`StaffRequestOnlyTakesStaffRoles`), `AuthUtilsTest.cc` | Unit · Integration · UAT |
| **FR06** | Cập nhật và khóa tài khoản | US03 | `PUT /api/v1/accounts/{id}`, `POST /api/v1/accounts/{id}/lock`, `/unlock` | `TC-E01-04` | `auth_test.dart` (`POST /api/v1/accounts/2/lock`) | Unit · Integration · UAT |
| **FR07** | Phân quyền theo vai trò | US03 | `AuthFilters` (`AdminOnly`, `ManagerOnly`, `CuratorOnly`, `EditorOnly`, `ContentStaff`, `ReviewStaff`, `TicketStaffOnly`, `MemberOnly`), `guard()` | `TC-NFR-02` | `auth_test.dart`, `artifacts_test.dart`, `contents_test.dart`, `exhibitions_test.dart`, `my_tickets_test.dart`, `reports_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · Integration · System |
| **FR08** | Đăng ký Thành viên | US04 | `POST /api/v1/auth/register`, `RegisterRequest::fromJson`, `validators.dart` | `TC-E01-05` | `ModelsTest.cc` (`RegisterChecksEveryField`), `AuthUtilsTest.cc`, `auth_test.dart` | Unit · System · UAT |
| **FR09** | Thêm hồ sơ hiện vật | US05 | `POST /api/v1/artifacts`, `ArtifactRequest::fromJson`, `artifacts.status = 'DRAFT'` | `TC-E02-01` | `ArtifactModelsTest.cc`, `artifacts_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · Integration · System |
| **FR10** | Sinh mã hiện vật | US05 | `ArtifactCode::formatArtifactCode`, `ZoneRepository::takeSequence` (`FOR UPDATE`, `next_seq`) | `TC-E02-01` | `ArtifactCodeTest.cc`, `kiem-chung-he-thong-va-nfr.py` | Unit · Integration · System |
| **FR11** | Sửa và xóa hồ sơ | US05 | `PUT /api/v1/artifacts/{id}`, `DELETE /api/v1/artifacts/{id}` (chỉ xóa `DRAFT`; sửa `PUBLISHED`/`UNPUBLISHED` về `DRAFT`) | `TC-E02-02` | `ArtifactService.cc`, `ArtifactRepository.cc`, `artifacts_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Integration · System · UAT |
| **FR12** | Tra cứu hiện vật nội bộ | US05 | `GET /api/v1/artifacts?q=&zoneId=&status=&page=&pageSize=`, `GET /api/v1/artifacts/{id}` | `TC-E02-02` | `ArtifactModelsTest.cc` (`ArtifactQuery`), `artifacts_test.dart` | Unit · Integration · UAT |
| **FR13** | Tải ảnh lên | US06 | `POST /api/v1/artifacts/{id}/media`, `MediaRules::detectImageType` & `imageProblem` (`<= 10 MB`), `MediaStorage` | `TC-E02-03` | `MediaRulesTest.cc`, `artifacts_test.dart`, `OopDesignTest.cc` *(Task 1)*, `kiem-chung-he-thong-va-nfr.py` | Unit · Integration · System |
| **FR14** | Gắn tài nguyên vào hiện vật | US06 | `POST /api/v1/artifacts/{id}/videos`, `PUT /api/v1/artifacts/{id}/media-order` (`is_cover`, `sort_order`) | `TC-E02-03` | `MediaRulesTest.cc`, `ArtifactModelsTest.cc` (`VideoRequest`, `MediaOrderRequest`), `artifacts_test.dart` | Unit · Integration · UAT |
| **FR15** | Chế độ hiển thị và nguồn ảnh | US06 | `PUT /api/v1/media/{id}`, `GET /api/v1/media/{id}/file` (mặc định `INTERNAL`; `PUBLIC` cần nguồn & giấy phép) | `TC-E02-04`, `TC-NFR-03` | `ArtifactModelsTest.cc` (`MediaModel`), `artifacts_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · Integration · System |
| **FR16** | Quản lý khu trưng bày | US07 | `GET /api/v1/zones`, `PUT/DELETE /api/v1/zones/{id}`, `PUT /api/v1/zones/{id}/cover`, `ON DELETE RESTRICT` | `TC-E02-05` | `ArtifactModelsTest.cc` (`ZoneModel`), `artifacts_test.dart` (`ZONE_HAS_ARTIFACTS`) | Unit · Integration · UAT |
| **FR17** | Soạn mô tả công chúng | US08 | `PUT /api/v1/artifacts/{id}/public-description`, `PublicDescriptionRequest`, `ContentRules` (`200`/`20000` ký tự, Markdown) | `TC-E03-01` | `ContentRulesTest.cc`, `ContentModelsTest.cc`, `contents_test.dart` | Unit · Integration · UAT |
| **FR18** | Hiển thị thông tin chuyên môn | US08 | `GET /api/v1/artifacts/{id}` dạng BTV (chỉ đọc mã, niên đại, chất liệu, kích thước; ẩn trường nội bộ) | `TC-E03-01`, `TC-NFR-03` | `ArtifactModelsTest.cc` (`EditorJsonHasNoInternalKeys`), `contents_test.dart`, `artifacts_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · System · UAT |
| **FR19** | Gửi duyệt | US09 | `POST /api/v1/contents/{type}/{id}/submit`, `ContentService::ensureEditable` (`CONTENT_LOCKED`) | `TC-E03-02` | `contents_test.dart`, `exhibitions_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Integration · System · UAT |
| **FR20** | Chỉnh sửa và gửi duyệt lại | US09 | Hiển thị `rejectReason`, sửa `PUBLISHED`/`UNPUBLISHED` quay về `DRAFT` và ẩn khỏi `/public/*` | `TC-E03-03` | `contents_test.dart`, `exhibitions_test.dart` | Integration · UAT |
| **FR21** | Nội dung của tôi | US09 | `GET /api/v1/contents/mine?status=`, `ContentRepository::findByEditor` | `TC-E03-02` | `ContentModelsTest.cc` (`ContentQuery`), `contents_test.dart`, `exhibitions_test.dart` | Unit · Integration · UAT |
| **FR22** | Danh sách chờ duyệt | US10 | `GET /api/v1/contents/pending`, `GET /api/v1/artifacts/{id}`, `GET /api/v1/exhibitions/{id}` (xem trước) | `TC-E03-04` | `contents_test.dart` (`ReviewPage`, `PendingContentsPage`), `exhibitions_test.dart` | Integration · UAT |
| **FR23** | Duyệt hoặc từ chối | US10 | `POST /api/v1/contents/{type}/{id}/approve`, `.../reject` (`RejectRequest` bắt buộc `reason`) | `TC-E03-04` | `ContentModelsTest.cc` (`RejectNeedsReason`), `contents_test.dart`, `exhibitions_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · Integration · System |
| **FR24** | Gỡ nội dung | US10 | `POST /api/v1/contents/{type}/{id}/unpublish` (`PUBLISHED` → `UNPUBLISHED`) | `TC-E03-04` | `contents_test.dart`, `exhibitions_test.dart` | Integration · UAT |
| **FR25** | Tạo triển lãm | US11 | `POST/PUT /api/v1/exhibitions`, `PUT /api/v1/exhibitions/{id}/cover`, `CHECK (end_date > start_date)` | `TC-E03-05` | `ExhibitionModelsTest.cc`, `exhibitions_test.dart` | Unit · Integration · UAT |
| **FR26** | Chọn hiện vật cho triển lãm | US11 | `ExhibitionService::ensurePublishedArtifacts`, `exhibition_items`, tối đa 100, không trùng, `caption <= 2000` | `TC-E03-05` | `ExhibitionModelsTest.cc` (`RejectsDuplicateArtifact`), `exhibitions_test.dart` | Unit · Integration · UAT |
| **FR27** | Duyệt triển lãm | US11 | `/api/v1/contents/exhibition/{id}/submit`, `/approve`, `/reject`, `/unpublish`, `isContentType` | `TC-E03-05` | `ContentModelsTest.cc`, `exhibitions_test.dart` | Unit · Integration · UAT |
| **FR28** | Trang chủ | E04 / US12 | `GET /api/v1/public/home`, `PublicHome`, `HomePage` | `TC-E04-01` | `ExhibitionModelsTest.cc` (`PortalModel`), `portal_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · System · UAT |
| **FR29** | Thông tin tham quan | US12 | `GET /api/v1/public/visit-info`, `VisitInfo`, `VisitInfoPage` | `TC-E04-01` | `ExhibitionModelsTest.cc` (`PortalModel`), `portal_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · System · UAT |
| **FR30** | Xem theo khu trưng bày | US13 | `GET /api/v1/public/zones`, `GET /api/v1/public/zones/{id}/cover`, `GET /api/v1/public/artifacts?zoneId=` | `TC-E04-02` | `portal_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Integration · System · UAT |
| **FR31** | Tìm kiếm hiện vật | US14 | `GET /api/v1/public/artifacts?q=&zoneId=`, SQL `unaccent(lower(...))` trên `name` & `summary`, `status = 'PUBLISHED'` | `TC-E04-03` | `ArtifactModelsTest.cc`, `portal_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · Integration · System |
| **FR32** | Chi tiết hiện vật | US15 | `GET /api/v1/public/artifacts/{code}`, `GET /api/v1/public/media/{id}/file`, `toPublicDetailJson()` | `TC-E04-04`, `TC-NFR-03` | `ExhibitionModelsTest.cc` (`PortalModel`), `portal_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · System · UAT |
| **FR33** | Xem triển lãm | US16 | `GET /api/v1/public/exhibitions?phase=`, `GET /api/v1/public/exhibitions/{id}`, `CURRENT`/`UPCOMING`/`PAST` | `TC-E04-05` | `ExhibitionModelsTest.cc`, `portal_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · System · UAT |
| **FR34** | Quản lý loại vé | US17 | `GET/POST /api/v1/ticket-types`, `PUT /api/v1/ticket-types/{id}`, seed 4 loại vé (`03_seed.sql`) | `TC-E05-01` | `ModelsTest.cc` (`TicketTypeModel`), `ticket_settings_page_test.dart` | Unit · Integration · UAT |
| **FR35** | Ràng buộc loại vé | US17 | `DELETE /api/v1/ticket-types/{id}` (`409 TICKET_TYPE_IN_USE`), `GET /api/v1/public/ticket-types` (chỉ `active = TRUE`) | `TC-E05-01` | `TicketTypeController.cc`, `TicketTypeRepository.cc`, `ticket_settings_page_test.dart` | Integration · UAT |
| **FR36** | Quản lý khung giờ | US18 | `GET/POST/PUT/DELETE /api/v1/time-slots`, `EXCLUDE USING gist` chặn chồng nhau (`409 TIME_SLOT_OVERLAP`) | `TC-E05-02` | `ModelsTest.cc` (`TimeSlotModel`), `ticket_settings_page_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · Integration · System |
| **FR37** | Ngày đóng cửa | US18 | `GET/POST /api/v1/closed-days`, `DELETE /api/v1/closed-days/{date}`, chặn đặt vé (`400 CLOSED_DAY`) | `TC-E05-02` | `ModelsTest.cc`, `ticket_purchase_page_test.dart`, `TicketOrderService.cc` | Unit · Integration · UAT |
| **FR38** | Chọn vé | US19 | `GET /api/v1/public/availability?date=`, `CreateOrderRequest::fromJson` (`today..today+30`, `1..10` vé) | `TC-E05-03` | `ModelsTest.cc` (`CreateOrderRequestModel`), `ticket_purchase_page_test.dart` | Unit · Integration · UAT |
| **FR39** | Tạo đơn và thanh toán | US19 | `POST /api/v1/orders`, giữ chỗ `HOLD_MINUTES = 15`, `VnpayGateway::createPaymentUrl` | `TC-E05-03`, `TC-NFR-05` | `TicketOrderService.cc`, `TicketOrderRepository.cc`, `ticket_purchase_page_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Integration · System · UAT |
| **FR40** | Xác nhận thanh toán | US19 | `GET /api/v1/payment/ipn`, `GET /api/v1/payment/return`, `ticketMail()` + `QrPng` + `Mailer` | `TC-E05-04`, `TC-NFR-04` | `EmailReportTest.cc` (`QrPng`, `TicketMail`), `VnpaySignatureTest.cc`, `payment_result_page_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · Integration · System |
| **FR41** | Hủy đơn quá hạn | US19 | `ExpiredOrderJob::startExpiredOrderJob` (chu kỳ 60s), `TicketOrderRepository::cancelExpired` (`expires_at <= now()`) | `TC-E05-04` | `ExpiredOrderJob.cc`, `TicketOrderRepository.cc` (`HELD_SEATS` tự trả chỗ ngay khi quá `expires_at`) | Integration · UAT |
| **FR42** | Vé của tôi | US20 | `GET /api/v1/orders/mine` (`MemberOnly`, lọc `WHERE member_id = $1`), `MyTicketsPage` | `TC-E05-05` | `EmailReportTest.cc` (`MyOrders`), `my_tickets_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · System · UAT |
| **FR43** | Quét mã QR | US21 | `CheckInPage` (camera `mobile_scanner` + nhập tay mã vé, chuẩn hóa khoảng trắng/chữ hoa ở `CheckInController`) | `TC-E05-06` | `check_in_page_test.dart`, `CheckInController.cc` | Unit · Widget · UAT |
| **FR44** | Kiểm tra vé | US21 | `POST /api/v1/check-in`, `CheckInService::invalidReason` (tồn tại, `PAID`, đúng ngày VN, chưa `USED`), mỗi đơn 1 QR cả đoàn | `TC-E05-06`, `TC-E05-07` | `ModelsTest.cc` (`CheckInResultModel`), `check_in_page_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · Integration · System |
| **FR45** | Ghi nhận vé đã dùng | US21 | `TicketOrderRepository::markUsed` (atomic `UPDATE ... WHERE status='PAID' AND visit_date = VN_NOW::date`) | `TC-E05-07` | `TicketOrderRepository.cc`, `CheckInService.cc`, `kiem-chung-he-thong-va-nfr.py` | Integration · System · UAT |
| **FR46** | Báo cáo doanh thu | US22 | `GET /api/v1/reports/revenue?from=&to=`, `RevenueQuery` (`1..366` ngày), `ReportRepository::revenue` | `TC-E06-01` | `EmailReportTest.cc` (`RevenueQuery`, `RevenueReport`), `reports_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · Integration · System |

---

## 3. Bảng 3 — Truy vết đầy đủ 13/13 Yêu cầu phi chức năng (`NFR01`–`NFR13`)

| Mã NFR | Nhóm | Nội dung yêu cầu | Cơ chế cài đặt / Minh chứng kỹ thuật | Mã Test Case | File / Công cụ kiểm chứng | Mức V-Model |
|---|---|---|---|---|---|---|
| **NFR01** | Hiệu năng | Trang công khai `< 3s`; tìm kiếm và soát vé `< 2s` | Index PostgreSQL (`artifacts_status`, `ticket_orders_slot_day`, ...), truy vấn coroutine bất đồng bộ Drogon, `bcryptLoop` tách thread | `TC-NFR-01` | `kiem-chung-he-thong-va-nfr.py` (đo thời gian đáp ứng thực tế các endpoint `/public/home`, `/public/visit-info`, `/public/artifacts`, `/check-in`) | System (Validation) |
| **NFR02** | Bảo mật | Mật khẩu `>= 8` ký tự có chữ & số; băm bcrypt, không lưu bản rõ | `isValidPassword()`, `hashPassword()` (`$2b$12$`, `crypt_rn`), `Account::toJson()` bỏ `passwordHash` | `TC-E01-05` | `AuthUtilsTest.cc`, `ModelsTest.cc`, `auth_test.dart` | Unit · Static Verification |
| **NFR03** | Bảo mật | Kiểm tra quyền ở phía máy chủ; sai vai trò trả `403` | `AuthFilters` (`requireRoles` gắn trên mọi route không công khai; `401` thiếu/hết hạn JWT, `403` sai role) | `TC-NFR-02` | `AuthFilters.cc`, `kiem-chung-he-thong-va-nfr.py` (kiểm tra chéo 6 vai trò trên route cấm) | Integration · System |
| **NFR04** | Bảo mật | Ảnh nội bộ, vị trí lưu giữ, tình trạng bảo quản và nội dung chưa xuất bản không mở được khi chưa đăng nhập nhân viên phù hợp | `PublicRepository` lọc `status='PUBLISHED'` & `visibility='PUBLIC'`, trả `404`; `ArtifactRepository`/`MediaService` ẩn 2 trường nội bộ & chặn `INTERNAL` với BTV (`403`) | `TC-NFR-03` | `ArtifactModelsTest.cc`, `ExhibitionModelsTest.cc`, `artifacts_test.dart`, `contents_test.dart`, `portal_test.dart`, `kiem-chung-he-thong-va-nfr.py` | Unit · System · Validation |
| **NFR05** | Bảo mật | Website và API chạy qua HTTPS khi triển khai | Cấu hình `VNPAY_RETURN_URL`, địa chỉ IPN công khai HTTPS trong `.env.example`, header JWT `Bearer`, tách CORS qua `CORS_ALLOWED_ORIGIN` | `TC-NFR-07` | `.env.example`, `main.cc` (`setupCors`), kiểm tra cấu hình triển khai | Static Verification · UAT — **chưa đạt khi chạy local** (Docker chỉ có HTTP); HTTPS có khi triển khai qua Cloudflare Tunnel |
| **NFR06** | Bảo mật | Thanh toán chỉ qua VNPay; không lưu thẻ và kiểm tra checksum kết quả trả về | `VnpayGateway` không nhận/lưu số thẻ; `vnpayVerify` dùng HMAC-SHA512 và so sánh hằng thời gian `CRYPTO_memcmp`; `payment/return` & `payment/ipn` tự xác minh | `TC-NFR-04` | `VnpaySignatureTest.cc`, `payment_result_page_test.dart`, `kiem-chung-he-thong-va-nfr.py` (`RspCode == "97"`, `"04"`, `"00"`, `"02"`) | Unit · Integration · System |
| **NFR07** | Tin cậy | Không bao giờ bán vượt sức chứa kể cả khi nhiều người mua cùng lúc | `TicketOrderRepository::lockSlotAndCountRemaining` khóa dòng `time_slots` bằng `SELECT ... FOR UPDATE` trong transaction | `TC-NFR-05` | `TicketOrderRepository.cc`, `TicketOrderService.cc`, `kiem-chung-he-thong-va-nfr.py` (stress test 20 luồng đồng thời) | Integration · System (Validation) |
| **NFR08** | Tin cậy | Đơn đã thanh toán giữ nguyên giá lúc mua khi giá vé thay đổi | Cột `order_items.unit_price` sao chép `ticket_types.price` tại lúc đặt; `ReportRepository` tính `i.quantity * i.unit_price` | `TC-NFR-06` | `02_schema.sql`, `TicketOrderRepository.cc`, `ReportRepository.cc`, `ModelsTest.cc` | Unit · Integration · UAT |
| **NFR09** | Khả dụng | Giao diện hiển thị tốt từ chiều rộng `360 px` đến `1920 px` | Responsive layout trong các trang Flutter (`LayoutBuilder`, drawer ở `360px`) | `TC-NFR-08` | `portal_test.dart` (360, 768, 1199, 1280, 1920 px), `artifacts_test.dart`, `contents_test.dart`, `exhibitions_test.dart`, `reports_test.dart` (360 px), `my_tickets_test.dart` (400 px); trang mua vé mới test ở 1400 px | Widget Test · UAT |
| **NFR10** | Khả dụng | Giao diện tiếng Việt; ngày `dd/mm/yyyy`; tiền VNĐ dấu chấm; lỗi cạnh trường | `formatVnd()`, `formatDate()`, `TextFormField` validator, `ticketMail()` | `TC-NFR-08` | `formatters_test.dart`, `EmailReportTest.cc` (`1.240.000 ₫`, `05/12/2026`), `artifacts_test.dart`, `auth_test.dart` | Unit · Widget · UAT |
| **NFR11** | Tương thích | Chạy trên Chrome, Edge, Firefox mới; soát vé trên trình duyệt di động có camera | Flutter Web + `mobile_scanner` hỗ trợ camera trình duyệt + ô nhập tay dự phòng (`CheckInPage`) | `TC-E05-06` | `check_in_page_test.dart`, nghiệm thu đa trình duyệt (UAT) | UAT |
| **NFR12** | Bảo trì | FE và BE tách riêng qua REST API; kho lưu ảnh riêng (`MediaStorage`); Git + `README.md` | Kiến trúc tách `backend/` và `frontend/`; `MediaStorage` trừu tượng kho ảnh; Git + [README.md](../../README.md) + [ci.yml](../../.github/workflows/ci.yml) | `TC-NFR-07` | `kien-truc.md`, `CMakeLists.txt`, `ci.yml`, `OopDesignTest.cc` *(Task 1)* | Static Verification |
| **NFR13** | Pháp lý | Ảnh công khai luôn ghi nguồn và giấy phép | `CHECK (visibility = 'INTERNAL' OR (source <> '' AND license <> ''))` ở DB, `MediaUpdateRequest::fromJson` ở Model, bảng nguồn [nguon-hien-vat.md](../du-lieu/nguon-hien-vat.md) | `TC-E02-04` | `ArtifactModelsTest.cc` (`PublicNeedsSourceAndLicense`), `02_schema.sql`, `contents_test.dart`, `portal_test.dart` | Static · Unit · Integration |

---

## 4. Đặc tả chi tiết 33 Ca Kiểm thử Hệ thống & Chấp nhận Trọng yếu

### 4.1. Epic E01 — Quản lý người dùng

#### `TC-E01-01` — Đăng nhập, định tuyến theo vai trò và vô hiệu hóa phiên khi đăng xuất
- **Liên kết:** `US01` · `FR01`, `FR03` | **Mức độ:** System / UAT (High)
- **Tiền điều kiện:** Hệ thống đã seed 5 tài khoản nội bộ tại `03_seed.sql` (mật khẩu `123456789`) và có 1 Thành viên tự đăng ký.
- **Bước thực hiện & Dữ liệu thử:**
  1. Gửi `POST /api/v1/auth/login` với `{"email":"  QUANLI@GMAIL.COM ","password":"123456789"}`.
  2. Gọi `GET /api/v1/auth/me` kèm `Authorization: Bearer <token>`.
  3. Gọi `POST /api/v1/auth/logout` kèm token trên, sau đó gọi lại `GET /api/v1/auth/me` với đúng token cũ.
- **Kết quả mong đợi:**
  - Bước 1 trả `200 OK`, `account.role == "MANAGER"`, email được chuẩn hóa chữ thường, JSON không chứa `passwordHash`.
  - Bước 2 trả `200 OK`.
  - Bước 3: `logout` trả `204 No Content` (`session_version` tăng trong DB); gọi lại `/auth/me` bằng token cũ trả `401 UNAUTHENTICATED`.
- **Trạng thái / Cách kiểm chứng:** Bước 1–2 kiểm chứng tự động qua `kiem-chung-he-thong-va-nfr.py`; luồng điều hướng UI theo vai trò kiểm chứng qua `auth_test.dart` (`guard`) và UAT trình duyệt.

#### `TC-E01-02` — Từ chối đăng nhập tài khoản sai mật khẩu và tài khoản bị khóa
- **Liên kết:** `US01` · `FR02`, `FR06` | **Mức độ:** System / UAT (High)
- **Tiền điều kiện:** Có tài khoản nhân viên thử `nhanvien@gmail.com` và tài khoản QTV `quantri@gmail.com`.
- **Bước thực hiện & Dữ liệu thử:**
  1. Gửi `POST /api/v1/auth/login` với `email = "nhanvien@gmail.com"`, `password = "sai12345"`.
  2. QTV gọi `POST /api/v1/accounts/{id_nhan_vien}/lock`.
  3. Nhân viên thử đăng nhập lại với mật khẩu đúng `123456789`.
  4. QTV gọi `POST /api/v1/accounts/{id_nhan_vien}/unlock` để khôi phục trạng thái.
- **Kết quả mong đợi:**
  - Bước 1 trả `401 INVALID_CREDENTIALS` (`"Email hoặc mật khẩu không đúng"`).
  - Bước 2 trả `200 OK` với `locked: true` (token đang giữ của nhân viên lập tức mất hiệu lực ở các request tiếp theo).
  - Bước 3 trả `403 ACCOUNT_LOCKED` (`"Tài khoản đã bị khóa"`).
- **Trạng thái / Cách kiểm chứng:** Bước 1 kiểm chứng tự động trong `kiem-chung-he-thong-va-nfr.py`; giao diện hiển thị lỗi kiểm chứng trong `auth_test.dart`; bước 2–4 nghiệm thu UAT / tích hợp API.

#### `TC-E01-03` — Quên mật khẩu qua email với liên kết hết hạn 30 phút và dùng một lần
- **Liên kết:** `US02` · `FR04` | **Mức độ:** Integration / UAT (Medium)
- **Tiền điều kiện:** Đã cấu hình `SMTP_*`; có tài khoản Thành viên `<email của người kiểm thử>` không bị khóa.
- **Bước thực hiện & Dữ liệu thử:**
  1. Gửi `POST /api/v1/auth/forgot-password` với email không tồn tại `khongco@example.com`, rồi với email của tài khoản trên.
  2. Mở hộp thư của email đó, lấy liên kết `/#/dat-lai-mat-khau?token=<tok>`.
  3. Gửi `POST /api/v1/auth/reset-password` với `token = <tok>` và `password = "matkhaumoi1"`.
  4. Gửi lại `POST /api/v1/auth/reset-password` một lần nữa với cùng `<tok>`.
- **Kết quả mong đợi:**
  - Bước 1 luôn trả `200 OK` với thông điệp trung tính (không lộ email có tồn tại hay không), nhưng chỉ có 1 email được gửi, tới địa chỉ có tài khoản, chứa hạn `30 phút`.
  - Bước 3 trả `200 OK`, mọi phiên JWT cũ hết hiệu lực (`session_version` tăng).
  - Bước 4 trả `400 INVALID_TOKEN` (token dùng một lần).
- **Trạng thái / Cách kiểm chứng:** Logic parse & tạo MIME kiểm chứng tự động trong `EmailReportTest.cc` và `password_reset_test.dart`; luồng SMTP kiểm chứng trong UAT.

#### `TC-E01-04` — Quản trị viên tạo tài khoản nhân viên, chống trùng email và tự bảo vệ tài khoản QTV
- **Liên kết:** `US03` · `FR05`, `FR06`, `FR07` | **Mức độ:** Integration / UAT (High)
- **Tiền điều kiện:** Đăng nhập với `quantri@gmail.com` (`ADMIN`).
- **Bước thực hiện & Dữ liệu thử:**
  1. `POST /api/v1/accounts` với `{"fullName":"Thử Nghiệm","email":"bientap@gmail.com","role":"EDITOR","password":"Password1"}` (trùng email đã có).
  2. `POST /api/v1/accounts` với `role = "MEMBER"` (sai nhóm vai trò nhân viên).
  3. `POST /api/v1/accounts/{id_cua_admin}/lock`.
- **Kết quả mong đợi:**
  - Bước 1 trả `409 EMAIL_TAKEN`.
  - Bước 2 trả `400 INVALID_INPUT` (`"Vai trò phải là một trong 5 vai trò nhân viên"`).
  - Bước 3 trả `409 CANNOT_CHANGE_SELF` (`"Không thể tự khóa tài khoản của chính mình"`).
- **Trạng thái / Cách kiểm chứng:** Đã kiểm chứng quy tắc model ở `ModelsTest.cc` (`StaffRequestOnlyTakesStaffRoles`), `AccountService.cc` & `auth_test.dart`; UAT kiểm tra thêm trên giao diện `/quan-tri/tai-khoan`.

#### `TC-E01-05` — Đăng ký tài khoản Thành viên kiểm tra SĐT, email trùng và chính sách mật khẩu NFR02
- **Liên kết:** `US04` · `FR08`, `NFR02` | **Mức độ:** System / UAT (High)
- **Tiền điều kiện:** Khách chưa đăng nhập ở trang `/dang-ky`.
- **Bước thực hiện & Dữ liệu thử:**
  1. Gửi `POST /api/v1/auth/register` với SĐT `"1912345678"` hoặc mật khẩu `"chicochu"`.
  2. Gửi `POST /api/v1/auth/register` với `{"fullName":"Khách Mới","email":"khachmoi.qa@dcsv.vn","phone":"0987654321","password":"Matkhau123"}`.
- **Kết quả mong đợi:**
  - Bước 1 trả `400 INVALID_INPUT`.
  - Bước 2 trả `201 Created` kèm `token` và `account.role == "MEMBER"`; trong bảng `accounts`, `password_hash` bắt đầu bằng `$2b$12$` (bcrypt).
- **Trạng thái / Cách kiểm chứng:** Unit/Widget test qua `AuthUtilsTest.cc`, `ModelsTest.cc`, `auth_test.dart`; UAT trên giao diện đăng ký.

---

### 4.2. Epic E02 — Quản lý hiện vật và tài nguyên số

#### `TC-E02-01` — Tạo hồ sơ hiện vật mới, tự sinh mã `DCSV-[KHU]-[4 số]` không trùng và trạng thái `DRAFT`
- **Liên kết:** `US05` · `FR09`, `FR10` | **Mức độ:** Integration / System (High)
- **Tiền điều kiện:** Đăng nhập bằng `chuyenvien@gmail.com` (`CURATOR`).
- **Bước thực hiện & Dữ liệu thử:**
  1. Gọi `POST /api/v1/artifacts` với `zoneId = 1` (`KN`), `name`, `dating`, `material`, kèm `conservationStatus` và `storageLocation`.
  2. Bắn 2 yêu cầu tạo đồng thời vào cùng khu `KN`.
  3. Xóa hồ sơ `DRAFT` vừa tạo qua `DELETE /api/v1/artifacts/{id}` để dọn dữ liệu.
- **Kết quả mong đợi:**
  - Hồ sơ tạo ra trả `201 Created`, `status == "DRAFT"`, mã tự sinh dạng `DCSV-KN-XXXX` tăng tuần tự theo `zones.next_seq` nhờ khóa giao dịch `takeSequence`.
  - Hai yêu cầu đồng thời nhận 2 mã khác nhau hoàn toàn; xóa hồ sơ `DRAFT` trả `204` nhưng `next_seq` không lùi lại.
- **Trạng thái / Cách kiểm chứng:** `ArtifactCodeTest.cc`, `ArtifactModelsTest.cc` và `kiem-chung-he-thong-va-nfr.py` (tạo và xóa hồ sơ thử).

#### `TC-E02-02` — Chặn xóa hiện vật đã xuất bản và tự đưa về `DRAFT` khi Chuyên viên sửa hồ sơ
- **Liên kết:** `US05` · `FR11`, `FR12` | **Mức độ:** Integration / UAT (High)
- **Tiền điều kiện:** Có hiện vật đang ở trạng thái `PUBLISHED` (ví dụ `DCSV-KN-0002` hoặc bản sao thử nghiệm).
- **Bước thực hiện & Dữ liệu thử:**
  1. CV gọi `DELETE /api/v1/artifacts/{id_published}`.
  2. CV mở trang chi tiết hiện vật trên giao diện, sửa trường `dimensions` và xác nhận hộp thoại `"Lưu và về Nháp"` (`PUT /api/v1/artifacts/{id}`).
  3. Khách gọi `GET /api/v1/public/artifacts/{code}`.
- **Kết quả mong đợi:**
  - Bước 1 trả `409 ARTIFACT_NOT_DRAFT` (`"Chỉ xóa được hồ sơ ở trạng thái Nháp"`).
  - Bước 2 trả `200 OK` với `status == "DRAFT"`; bước 3 trả `404 NOT_FOUND` (tạm ẩn khỏi cổng công khai cho tới khi duyệt lại).
- **Trạng thái / Cách kiểm chứng:** `artifacts_test.dart` (widget test hộp thoại xác nhận về Nháp) + `ArtifactRepository.cc` + UAT.

#### `TC-E02-03` — Upload nhiều ảnh kiểm tra magic bytes, giới hạn 10 MB và gắn video YouTube
- **Liên kết:** `US06` · `FR13`, `FR14` | **Mức độ:** Integration / System (High)
- **Tiền điều kiện:** Đăng nhập `CURATOR`, có hồ sơ hiện vật `DRAFT`.
- **Bước thực hiện & Dữ liệu thử:**
  1. Gửi `POST /api/v1/artifacts/{id}/media` (`multipart/form-data`, trường `files`) gồm 1 ảnh PNG thật và 1 file text đổi tên thành `gia.jpg`.
  2. Gửi lại chỉ 1 ảnh PNG hợp lệ kích thước `<= 10 MB`.
  3. Gửi `POST /api/v1/artifacts/{id}/videos` với `{"url":"https://youtu.be/dQw4w9WgXcQ","title":"Tư liệu"}`.
- **Kết quả mong đợi:**
  - Bước 1 trả `400 INVALID_FILE` và **không lưu bất kỳ ảnh nào** vào CSDL hay `MEDIA_DIR`.
  - Bước 2 trả `201 Created`, ảnh mặc định `visibility = "INTERNAL"`, `isCover = true` (nếu là ảnh đầu tiên).
  - Bước 3 trả `201 Created` với `youtubeId = "dQw4w9WgXcQ"`.
- **Trạng thái / Cách kiểm chứng:** `MediaRulesTest.cc`, `artifacts_test.dart`, và upload ảnh PNG thật trong `kiem-chung-he-thong-va-nfr.py`.

#### `TC-E02-04` — Bảo vệ ảnh `INTERNAL` và bắt buộc nguồn/giấy phép khi chuyển sang `PUBLIC`
- **Liên kết:** `US06` · `FR15`, `NFR04`, `NFR13` | **Mức độ:** System (Critical)
- **Tiền điều kiện:** Hồ sơ hiện vật có 1 ảnh mới tải lên (`visibility == "INTERNAL"`).
- **Bước thực hiện & Dữ liệu thử:**
  1. CV gọi `PUT /api/v1/media/{media_id}` với `{"title":"Ảnh","source":"Bảo tàng","license":"","visibility":"PUBLIC"}` (thiếu `license`).
  2. Thử truy cập ảnh `INTERNAL` qua `GET /api/v1/public/media/{media_id}/file` (chưa đăng nhập) và `GET /api/v1/media/{media_id}/file` (đăng nhập `EDITOR`).
- **Kết quả mong đợi:**
  - Bước 1 trả `400 INVALID_INPUT` (`"Ảnh công khai phải ghi nguồn và giấy phép"`), đồng thời tầng DB cũng có `CHECK` bảo vệ.
  - Bước 2 trả `404 NOT_FOUND` với cổng công khai và `403 FORBIDDEN` với Biên tập viên.
- **Trạng thái / Cách kiểm chứng:** `ArtifactModelsTest.cc` + kiểm chứng trực tiếp qua HTTP trong `kiem-chung-he-thong-va-nfr.py`.

#### `TC-E02-05` — Chặn xóa khu trưng bày còn hiện vật (ON DELETE RESTRICT)
- **Liên kết:** `US07` · `FR16` | **Mức độ:** Integration / UAT (Medium)
- **Tiền điều kiện:** Khu trưng bày `KN` đang có hiện vật tham chiếu; đăng nhập `CURATOR`.
- **Bước thực hiện & Dữ liệu thử:**
  1. Gọi `DELETE /api/v1/zones/1` (khu `Khởi nguồn`).
  2. Gọi `PUT /api/v1/zones/1` với JSON cập nhật `name`, `periodRange`, `description` (và kiểm tra trường `code` không bị đổi).
- **Kết quả mong đợi:**
  - Bước 1 trả `409 ZONE_HAS_ARTIFACTS` (`"Khu còn hiện vật, không xóa được"`).
  - Bước 2 trả `200 OK`, giữ nguyên `code == "KN"`.
- **Trạng thái / Cách kiểm chứng:** `ZoneService.cc` + `02_schema.sql` (`ON DELETE RESTRICT`) + `artifacts_test.dart` (`ZonesPage`).

---

### 4.3. Epic E03 — Biên tập và duyệt nội dung

#### `TC-E03-01` — Biên tập viên soạn Markdown, giới hạn tóm tắt 200 ký tự Unicode và ẩn trường nội bộ
- **Liên kết:** `US08` · `FR17`, `FR18` | **Mức độ:** Unit / Widget / Integration (High)
- **Tiền điều kiện:** Đăng nhập `EDITOR`, mở trang biên tập của một hiện vật có sẵn ảnh `PUBLIC` (id 9) và ảnh `INTERNAL` (id 10).
- **Bước thực hiện & Dữ liệu thử:**
  1. Kiểm tra dữ liệu trả về từ `GET /api/v1/artifacts/{id}` ở vai trò `EDITOR`.
  2. Thử lưu `summary` gồm `201` ký tự tiếng Việt `"ố"` hoặc `150` chữ dấu tổ hợp `"é"` (`300` code points), hoặc chèn `![Kho](media:10)` (ảnh `INTERNAL`).
  3. Lưu bài hợp lệ `summary <= 200` và Markdown chứa `![Ảnh](media:9)`.
- **Kết quả mong đợi:**
  - Bước 1 không có khóa `conservationStatus`, `storageLocation`, và chỉ có ảnh `PUBLIC`; hiển thị chỉ đọc mã, niên đại, chất liệu, kích thước.
  - Bước 2 bị chặn (`400 INVALID_INPUT`).
  - Bước 3 trả `200 OK`, gán `editorId` là BTV đầu tiên lưu bài.
- **Trạng thái / Cách kiểm chứng:** `ContentRulesTest.cc`, `ContentModelsTest.cc`, `contents_test.dart` + `kiem-chung-he-thong-va-nfr.py` (kiểm tra ẩn trường nội bộ cho BTV).

#### `TC-E03-02` — Gửi duyệt, khóa chỉnh sửa khi `PENDING` và chặn BTV khác sửa bài
- **Liên kết:** `US09` · `FR19`, `FR21` | **Mức độ:** System / UAT (High)
- **Tiền điều kiện:** Bài viết của BTV A ở trạng thái `DRAFT`.
- **Bước thực hiện & Dữ liệu thử:**
  1. BTV A gọi `POST /api/v1/contents/artifact/{id}/submit` khi `summary` còn rỗng.
  2. BTV A điền đủ `summary` + `publicDescription` rồi gọi lại `/submit`.
  3. BTV A thử gọi `PUT /api/v1/artifacts/{id}/public-description` khi bài đang `PENDING`.
  4. BTV B gọi `PUT /api/v1/artifacts/{id}/public-description` trên bài của BTV A.
- **Kết quả mong đợi:**
  - Bước 1 trả `400 INCOMPLETE` nêu rõ thiếu tóm tắt.
  - Bước 2 trả `200 OK`, `status == "PENDING"`, xuất hiện trong `/contents/mine?status=PENDING`.
  - Bước 3 trả `409 CONTENT_LOCKED`.
  - Bước 4 trả `403 NOT_OWNER`.
- **Trạng thái / Cách kiểm chứng:** `contents_test.dart`, `ContentService.cc`, `kiem-chung-he-thong-va-nfr.py` (kiểm tra `INCOMPLETE` khi chưa viết bài).

#### `TC-E03-03` — Quản lý từ chối bắt buộc lý do, đưa về `DRAFT`; sửa bài `PUBLISHED` quay về `DRAFT`
- **Liên kết:** `US09`, `US10` · `FR20`, `FR23` | **Mức độ:** Integration / UAT (High)
- **Tiền điều kiện:** Bài viết đang ở trạng thái `PENDING`.
- **Bước thực hiện & Dữ liệu thử:**
  1. QL gọi `POST /api/v1/contents/artifact/{id}/reject` với `{"reason":"   "}`.
  2. QL gọi lại `/reject` với `{"reason":"Cần bổ sung nguồn ảnh"}`.
  3. BTV mở `/contents/mine`, xem lý do, sửa lại, gửi duyệt, QL gọi `/approve` → `PUBLISHED`.
  4. BTV sửa tiếp bài đang `PUBLISHED`.
- **Kết quả mong đợi:**
  - Bước 1 trả `400 INVALID_INPUT`.
  - Bước 2 chuyển về `DRAFT` kèm `rejectReason`.
  - Bước 3 chuyển sang `PUBLISHED` (hiện ở cổng công khai).
  - Bước 4 chuyển về `DRAFT` (`FR20`), biến mất khỏi `/public/artifacts`.
- **Trạng thái / Cách kiểm chứng:** `ContentModelsTest.cc`, `contents_test.dart`, `AD01` & `SM01` validation UAT.

#### `TC-E03-04` — Quản lý xem danh sách chờ duyệt, xem trước công khai, duyệt và gỡ nội dung
- **Liên kết:** `US10` · `FR22`, `FR24` | **Mức độ:** Integration / UAT (High)
- **Tiền điều kiện:** Có nội dung `PENDING` và nội dung `PUBLISHED`; đăng nhập `MANAGER`.
- **Bước thực hiện & Dữ liệu thử:**
  1. Gọi `GET /api/v1/contents/pending`, mở bản xem trước trên giao diện (`ReviewPage`).
  2. Gọi `POST /api/v1/contents/artifact/{id}/unpublish` trên một nội dung `PUBLISHED`.
  3. Thử gọi lại `/approve` hoặc `/unpublish` trên nội dung vừa chuyển sang `UNPUBLISHED`.
- **Kết quả mong đợi:**
  - Bước 1 liệt kê cả hiện vật và triển lãm `PENDING` theo thứ tự gửi cũ nhất trước; bản xem trước không lộ `conservationStatus`, `storageLocation` hay ảnh `INTERNAL`.
  - Bước 2 chuyển sang `UNPUBLISHED`, cổng công khai `/public/artifacts/{code}` lập tức trả `404 NOT_FOUND`.
  - Bước 3 trả `409 INVALID_STATE`.
- **Trạng thái / Cách kiểm chứng:** `contents_test.dart`, `exhibitions_test.dart`, `kiem-chung-he-thong-va-nfr.py` (`409 INVALID_STATE`).

#### `TC-E03-05` — Tạo trang triển lãm: kiểm tra ngày kết thúc, chọn hiện vật đã xuất bản và gửi duyệt
- **Liên kết:** `US11` · `FR25`, `FR26`, `FR27` | **Mức độ:** Integration / UAT (High)
- **Tiền điều kiện:** Đăng nhập `EDITOR`.
- **Bước thực hiện & Dữ liệu thử:**
  1. `POST /api/v1/exhibitions` với `endDate <= startDate`, hoặc chọn hiện vật đang `DRAFT`, hoặc trùng `artifactId`.
  2. Tạo triển lãm hợp lệ không có ảnh bìa và gọi `POST /api/v1/contents/exhibition/{id}/submit`.
  3. Tải ảnh bìa `PUT /api/v1/exhibitions/{id}/cover` (PNG hợp lệ), bổ sung đủ `summary`, `description`, `items` (`PUBLISHED`), rồi gửi duyệt và QL duyệt.
- **Kết quả mong đợi:**
  - Bước 1 trả `400 INVALID_INPUT`.
  - Bước 2 trả `400 INCOMPLETE` báo thiếu ảnh bìa.
  - Bước 3 thành công (`PUBLISHED`), xuất hiện trên `GET /api/v1/public/exhibitions`.
- **Trạng thái / Cách kiểm chứng:** `ExhibitionModelsTest.cc`, `exhibitions_test.dart`, và UAT.

---

### 4.4. Epic E04 — Cổng thông tin công khai

#### `TC-E04-01` — Trang chủ và thông tin tham quan hiển thị đúng dữ liệu thật
- **Liên kết:** `US12` · `FR28`, `FR29` | **Mức độ:** System / UAT (High)
- **Tiền điều kiện:** CSDL đã nạp `03_seed.sql`..`05_seed_trien_lam.sql` và ảnh qua `nap_anh_video.py`.
- **Bước thực hiện & Dữ liệu thử:**
  1. Gọi `GET /api/v1/public/home` và `GET /api/v1/public/visit-info` (không cần token).
  2. Mở `/` và `/tham-quan` trên trình duyệt.
- **Kết quả mong đợi:**
  - `/public/home` trả đủ 5 khu (`KN`, `GT`, `RB`, `VN`, `HT`), `currentExhibitions` (`phase == "CURRENT"`), tối đa 8 `featuredArtifacts` có ảnh bìa `PUBLIC`.
  - `/public/visit-info` trả đúng `address`, chỉ các `ticketTypes` có `active == true`, `timeSlots`, và tối đa 10 `closedDays` sắp tới.
- **Trạng thái / Cách kiểm chứng:** Kiểm chứng tự động qua `kiem-chung-he-thong-va-nfr.py` + `portal_test.dart`.

#### `TC-E04-02` — Duyệt 60 hiện vật theo 5 khu trưng bày theo thứ tự thời gian
- **Liên kết:** `US13` · `FR30` | **Mức độ:** System / UAT (Medium)
- **Tiền điều kiện:** 60 hiện vật đã xuất bản trong 5 khu.
- **Bước thực hiện & Dữ liệu thử:**
  1. Gọi `GET /api/v1/public/zones`.
  2. Gọi `GET /api/v1/public/artifacts?zoneId={zone_id}&page=1&pageSize=12`.
- **Kết quả mong đợi:**
  - Thứ tự 5 khu đúng: `Khởi nguồn (KN)` → `Giao thoa (GT)` → `Rồng bay (RB)` → `Vững nền (VN)` → `Hoàng triều (HT)`.
  - Tổng `artifactCount` của 5 khu đạt 60 hiện vật đã xuất bản; phân trang trả `items` và `total` chính xác.
- **Trạng thái / Cách kiểm chứng:** `kiem-chung-he-thong-va-nfr.py`, `portal_test.dart`.

#### `TC-E04-03` — Tìm kiếm tiếng Việt không phân biệt hoa thường và không dấu (`unaccent`)
- **Liên kết:** `US14` · `FR31` | **Mức độ:** System (High)
- **Tiền điều kiện:** Extension `unaccent` đã bật (`01_extensions.sql`); có hiện vật `DCSV-KN-0002` (*Trống đồng Ngọc Lũ*) đã xuất bản.
- **Bước thực hiện & Dữ liệu thử:**
  1. Gửi `GET /api/v1/public/artifacts?q=ngoc%20lu`.
  2. Gửi `GET /api/v1/public/artifacts?q=TRỐNG%20ĐỒNG&zoneId=1`.
  3. Gửi từ khóa của một hiện vật đang ở trạng thái `DRAFT`.
- **Kết quả mong đợi:**
  - Bước 1 trả về `total >= 1` chứa `DCSV-KN-0002` dưới `2.0 giây` (`NFR01`).
  - Bước 2 lọc đúng khu `KN`.
  - Bước 3 trả `total == 0` (chỉ trả hiện vật `PUBLISHED`).
- **Trạng thái / Cách kiểm chứng:** Kiểm chứng tự động trong `kiem-chung-he-thong-va-nfr.py` và `portal_test.dart`.

#### `TC-E04-04` — Xem chi tiết hiện vật công khai: ảnh phóng to, nguồn/giấy phép, ẩn tuyệt đối trường nội bộ
- **Liên kết:** `US15` · `FR32`, `NFR04`, `NFR13` | **Mức độ:** System / UAT (Critical)
- **Tiền điều kiện:** Đã nạp 93 ảnh & 24 video cho 60 hiện vật.
- **Bước thực hiện & Dữ liệu thử:**
  1. Gọi `GET /api/v1/public/artifacts/DCSV-KN-0002`.
  2. Mở `/hien-vat/DCSV-KN-0002` trên trình duyệt, bấm nút Phóng to ảnh và kiểm tra video YouTube.
- **Kết quả mong đợi:**
  - JSON phản hồi không có các khóa `conservationStatus`, `storageLocation`, `expertDescription`, `editorId`, `rejectReason`, `status`; mọi `media` đều có `visibility == "PUBLIC"` và đầy đủ `source`, `license`.
  - Trên UI mở được `InteractiveViewer` phóng to và xem thông tin nguồn/giấy phép.
- **Trạng thái / Cách kiểm chứng:** `kiem-chung-he-thong-va-nfr.py`, `ExhibitionModelsTest.cc` (`PortalModel`), `portal_test.dart`.

#### `TC-E04-05` — Xem triển lãm trực tuyến chia 3 giai đoạn thời gian (`CURRENT`, `UPCOMING`, `PAST`)
- **Liên kết:** `US16` · `FR33` | **Mức độ:** System / UAT (Medium)
- **Tiền điều kiện:** 4 triển lãm mẫu (`05_seed_trien_lam.sql`).
- **Bước thực hiện & Dữ liệu thử:**
  1. Gọi `GET /api/v1/public/exhibitions`, kiểm tra tham số `?phase=CURRENT`, `UPCOMING`, `PAST`, và `?phase=INVALID`.
  2. Gọi `GET /api/v1/public/exhibitions/{id}` của triển lãm đang diễn ra.
- **Kết quả mong đợi:**
  - Trả đúng 2 triển lãm `CURRENT`, 1 `UPCOMING`, 1 `PAST`; `?phase=INVALID` trả `400 INVALID_INPUT`.
  - Chi tiết triển lãm trả danh sách `items` theo đúng `sort_order` kèm `caption`, chỉ gồm các hiện vật đang `PUBLISHED`.
- **Trạng thái / Cách kiểm chứng:** `ExhibitionModelsTest.cc`, `portal_test.dart`, `kiem-chung-he-thong-va-nfr.py`.

---

### 4.5. Epic E05 — Bán vé và soát vé

#### `TC-E05-01` — Quản lý loại vé: tắt loại vé đã có người mua khi bị chặn xóa
- **Liên kết:** `US17` · `FR34`, `FR35` | **Mức độ:** Integration / UAT (High)
- **Tiền điều kiện:** Đăng nhập `MANAGER`; có 1 loại vé đã từng nằm trong `order_items`.
- **Bước thực hiện & Dữ liệu thử:**
  1. QL gọi `DELETE /api/v1/ticket-types/{id_da_co_don}`.
  2. QL gọi `PUT /api/v1/ticket-types/{id_da_co_don}` với `active: false`.
  3. Khách gọi `GET /api/v1/public/ticket-types`.
- **Kết quả mong đợi:**
  - Bước 1 trả `409 TICKET_TYPE_IN_USE`.
  - Bước 2 trả `200 OK` (`active: false`).
  - Bước 3 không còn hiển thị loại vé đã tắt.
- **Trạng thái / Cách kiểm chứng:** `TicketTypeController.cc`, `ticket_settings_page_test.dart`, UAT.

#### `TC-E05-02` — Chặn khung giờ chồng nhau (`EXCLUDE USING gist`) và ngày đóng cửa (`CLOSED_DAY`)
- **Liên kết:** `US18` · `FR36`, `FR37` | **Mức độ:** Integration / System (High)
- **Tiền điều kiện:** Đăng nhập `MANAGER`, đã có ít nhất 1 khung giờ (ví dụ `08:00–10:00`).
- **Bước thực hiện & Dữ liệu thử:**
  1. Tạo khung giờ mới `09:00–11:00` (chồng lên `08:00–10:00`) qua `POST /api/v1/time-slots`.
  2. Tạo khung giờ liền kề `10:00–12:00` (`start_time == end_time` của khung trước).
  3. Đánh dấu ngày `today + 5` vào `POST /api/v1/closed-days`, rồi gọi `GET /api/v1/public/availability?date={today+5}` và `POST /api/v1/orders` cho ngày đó.
- **Kết quả mong đợi:**
  - Bước 1 bị PostgreSQL chặn và Backend trả `409 TIME_SLOT_OVERLAP`.
  - Bước 2 hợp lệ (`201 Created`) vì kiểu `timerange` mặc định `[)` nửa mở không tính trùng tại điểm biên.
  - Bước 3: `/availability` trả `closed: true, slots: []`; `POST /orders` trả `400 CLOSED_DAY`.
- **Trạng thái / Cách kiểm chứng:** Bước 1 kiểm chứng tự động trong `kiem-chung-he-thong-va-nfr.py`; bước 2–3 kiểm chứng qua `02_schema.sql` & `ticket_purchase_page_test.dart`.

#### `TC-E05-03` — Mua vé online, giữ chỗ 15 phút và tính tổng tiền phía máy chủ
- **Liên kết:** `US19` · `FR38`, `FR39` | **Mức độ:** Integration / UAT (Critical)
- **Tiền điều kiện:** Đăng nhập một Thành viên đã đăng ký (`MEMBER`), ngày mở cửa có khung giờ còn chỗ.
- **Bước thực hiện & Dữ liệu thử:**
  1. Gửi `POST /api/v1/orders` mua `2` vé *Người lớn* (40.000 ₫) + `1` vé *Trẻ em* (10.000 ₫), cố tình gửi kèm `"memberId": 999` và `"price": 0` trong JSON để thử giả mạo giá.
  2. Kiểm tra `remaining` của khung giờ ngay sau khi đặt.
- **Kết quả mong đợi:**
  - Trả `201 Created`: `status == "PENDING"`, `totalAmount == 90000` (lấy giá từ DB, bỏ qua trường giả mạo), `expiresAt = createdAt + 15 phút`, `paymentUrl` trỏ sang VNPay kèm `vnp_SecureHash`.
  - Số chỗ còn lại `remaining` giảm đi đúng `3` chỗ ngay lập tức.
- **Trạng thái / Cách kiểm chứng:** `ModelsTest.cc` (`DropsUnknownFields`), `TicketOrderService.cc`, `ticket_purchase_page_test.dart`, `kiem-chung-he-thong-va-nfr.py`.

#### `TC-E05-04` — Xác nhận IPN thanh toán, idempotency, gửi email QR và tự hủy đơn quá 15 phút
- **Liên kết:** `US19` · `FR40`, `FR41`, `NFR06` | **Mức độ:** System / UAT (Critical)
- **Tiền điều kiện:** Đơn vé `PENDING` có `code = C` và `totalAmount = A`; biết `VNPAY_HASH_SECRET`.
- **Bước thực hiện & Dữ liệu thử:**
  1. Gửi `GET /api/v1/payment/ipn` với `vnp_TxnRef=C`, `vnp_Amount=A*100`, `vnp_ResponseCode=00`, `vnp_TransactionStatus=00`, ký HMAC-SHA512 hợp lệ.
  2. Gửi lại đúng request IPN đó lần thứ 2 (Idempotency).
  3. Kiểm tra hộp thư của Thành viên đặt đơn vừa thanh toán (cần cấu hình `SMTP_*`); đối với một đơn `PENDING` khác, đợi quá 15 phút để `ExpiredOrderJob` chạy.
- **Kết quả mong đợi:**
  - Lần 1 IPN trả `{"RspCode":"00","Message":"Confirm Success"}`; đơn chuyển `PAID`; hộp thư nhận đúng **1 email** chứa ảnh QR nhúng (`cid:qr`), giá tiền định dạng dấu chấm (`NFR10`).
  - Lần 2 IPN trả `{"RspCode":"02","Message":"Order already confirmed"}`, **không gửi trùng email**.
  - Đơn quá 15 phút chuyển sang `CANCELLED` và trả lại chỗ.
- **Trạng thái / Cách kiểm chứng:** Bước 1–2 kiểm chứng tự động qua `kiem-chung-he-thong-va-nfr.py --vnpay-secret ...`; kiểm chứng MIME/QR trong `EmailReportTest.cc` và UAT.

#### `TC-E05-05` — Xem "Vé của tôi": cô lập quyền sở hữu và chỉ hiển thị QR khi `PAID`/`USED`
- **Liên kết:** `US20` · `FR42` | **Mức độ:** System / UAT (High)
- **Tiền điều kiện:** Thành viên A có đơn `PENDING` và `PAID`; Thành viên B cũng có đơn riêng.
- **Bước thực hiện & Dữ liệu thử:**
  1. Thành viên A gọi `GET /api/v1/orders/mine` và mở trang `/ve-cua-toi`.
  2. So sánh danh sách trả về với đơn của Thành viên B.
- **Kết quả mong đợi:**
  - API chỉ trả đơn của chính Thành viên A (`WHERE o.member_id = $1`).
  - UI hiển thị `QrImageView` cho đơn `PAID`/`USED` và ẩn QR với đơn `PENDING`/`CANCELLED`.
- **Trạng thái / Cách kiểm chứng:** `my_tickets_test.dart`, `TicketOrderRepository.cc`, `kiem-chung-he-thong-va-nfr.py`.

#### `TC-E05-06` — Soát vé QR hợp lệ (cả camera & nhập tay) và ghi nhận giờ vào cổng cho cả đoàn
- **Liên kết:** `US21` · `FR43`, `FR44`, `FR45`, `NFR01` | **Mức độ:** System / UAT (Critical)
- **Tiền điều kiện:** Có đơn `PAID` cho `visit_date = hôm nay` (giờ VN) gồm `2` vé *Người lớn* + `1` vé *Trẻ em*; đăng nhập `nhanvien@gmail.com`.
- **Bước thực hiện & Dữ liệu thử:**
  1. Gửi `POST /api/v1/check-in` với `{"code": "  <mã_viết_thường>  "}` (kiểm tra cả chuẩn hóa chuỗi nhập tay).
  2. Đo thời gian phản hồi và kiểm tra nội dung trả về.
- **Kết quả mong đợi:**
  - HTTP `200 OK` trong `< 2.0 giây` (`NFR01`), `valid == true`, `order.status == "USED"`, `checkedInAt != null`, hiển thị đủ `2 × Người lớn` và `1 × Trẻ em` (3 khách) trên 1 lần quét cho cả đoàn.
- **Trạng thái / Cách kiểm chứng:** `check_in_page_test.dart`, `CheckInController.cc`, và tự động hóa qua `kiem-chung-he-thong-va-nfr.py --vnpay-secret ...`.

#### `TC-E05-07` — Chặn vé quét lại lần 2 (`ALREADY_USED`), vé chưa thanh toán và vé sai ngày
- **Liên kết:** `US21` · `FR44` | **Mức độ:** System / UAT (Critical)
- **Tiền điều kiện:** Đơn ở `TC-E05-06` đã ở trạng thái `USED`; có thêm 1 mã đơn `PENDING` và 1 mã đơn `PAID` cho ngày mai (`today + 1`).
- **Bước thực hiện & Dữ liệu thử:**
  1. Nhân viên quầy vé gửi `POST /api/v1/check-in` lại đúng mã đơn `USED` ở `TC-E05-06`.
  2. Gửi `POST /api/v1/check-in` với mã đơn `PENDING`, mã đơn `PAID` ngày mai, và mã rác `"KHONGTONTAI"`.
- **Kết quả mong đợi:**
  - Mọi trường hợp trả `200 OK` với `valid == false` và `reason` chính xác: `"Vé đã được sử dụng lúc HH:MM ngày dd/mm/yyyy"`, `"Vé chưa được thanh toán"`, `"Vé dành cho ngày dd/mm/yyyy, không phải hôm nay"`, `"Mã vé không tồn tại"`.
  - Hai quầy quét đồng thời 1 vé `PAID` thì chỉ 1 quầy thành công nhờ `UPDATE ... WHERE status='PAID'`.
- **Trạng thái / Cách kiểm chứng:** `CheckInService.cc`, `check_in_page_test.dart`, và kiểm chứng tự động qua `kiem-chung-he-thong-va-nfr.py`.

---

### 4.6. Epic E06 & Các Yêu cầu Phi chức năng Trọng yếu

#### `TC-E06-01` — Báo cáo doanh thu & lượt khách theo khoảng ngày, giữ nguyên giá lúc mua
- **Liên kết:** `US22` · `FR46`, `NFR08` | **Mức độ:** System / UAT (High)
- **Tiền điều kiện:** Đăng nhập `quanli@gmail.com`; có đơn đã thanh toán (`PAID`/`USED`) và sau đó đổi giá loại vé.
- **Bước thực hiện & Dữ liệu thử:**
  1. Gọi `GET /api/v1/reports/revenue?from={today}&to={today}`.
  2. Thay đổi giá vé *Người lớn* từ `40.000 ₫` lên `50.000 ₫`, rồi gọi lại báo cáo.
  3. Gọi báo cáo với khoảng `367` ngày (`from=2027-12-31&to=2028-12-31`) và `from > to`.
- **Kết quả mong đợi:**
  - Bước 1–2: `revenue` tính theo `order_items.unit_price` (`40.000 ₫`) không bị thay đổi khi giá mới là `50.000 ₫`; `byDay` có đủ các ngày; không lộ thông tin cá nhân hay mã đơn của khách.
  - Bước 3 trả `400 INVALID_INPUT`.
- **Trạng thái / Cách kiểm chứng:** `EmailReportTest.cc`, `reports_test.dart`, `ReportRepository.cc`, `kiem-chung-he-thong-va-nfr.py`.

#### `TC-NFR-01` — Đo hiệu năng đáp ứng cổng công khai (`< 3s`) và tìm kiếm / soát vé (`< 2s`)
- **Liên kết:** `NFR01` | **Mức độ:** System (High)
- **Tiền điều kiện:** Hệ thống Docker (`db`, `backend`) chạy ổn định, đã seed 60 hiện vật và 4 triển lãm.
- **Bước thực hiện & Dữ liệu thử:**
  1. Đo thời gian phản hồi HTTP `GET /api/v1/public/home`, `/public/visit-info`, `/public/zones`, `/public/exhibitions`.
  2. Đo thời gian phản hồi `GET /api/v1/public/artifacts?q=ngoc+lu` và `POST /api/v1/check-in`.
- **Kết quả mong đợi:** Các trang/endpoint công khai `< 3.0s`; tra cứu & soát vé `< 2.0s`.
- **Trạng thái / Cách kiểm chứng:** Kiểm chứng tự động 100% trong `kiem-chung-he-thong-va-nfr.py`.

#### `TC-NFR-02` — Kiểm chứng phân quyền RBAC trên máy chủ (`401` / `403`)
- **Liên kết:** `NFR03`, `FR07` | **Mức độ:** System (Critical)
- **Tiền điều kiện:** Đủ 5 tài khoản hạt giống nội bộ và 1 Thành viên tự đăng ký, ứng với 6 vai trò.
- **Bước thực hiện & Dữ liệu thử:**
  1. Gửi request tới mọi route quản trị/nghiệp vụ khi thiếu header `Authorization`.
  2. Dùng token của `MEMBER`, `EDITOR`, `CURATOR`, `MANAGER`, `ADMIN`, `TICKET_STAFF` gọi chéo các route ngoài phạm vi của mình theo Ma trận phân quyền v1.0.
- **Kết quả mong đợi:** Thiếu token → `401 UNAUTHENTICATED`; sai vai trò → `403 FORBIDDEN`.
- **Trạng thái / Cách kiểm chứng:** Kiểm chứng tự động 100% trong `kiem-chung-he-thong-va-nfr.py`.

#### `TC-NFR-03` — Ngăn chặn rò rỉ dữ liệu nội bộ (`conservationStatus`, `storageLocation`, ảnh `INTERNAL`, bài `DRAFT`)
- **Liên kết:** `NFR04`, `FR15`, `FR18`, `FR32` | **Mức độ:** System (Critical)
- **Tiền điều kiện:** Tạo hồ sơ `DRAFT` có đầy đủ trường nội bộ và ảnh `INTERNAL`.
- **Bước thực hiện & Dữ liệu thử:**
  1. Truy vấn `/public/artifacts/{code}`, `/public/artifacts?q=...`, `/public/media/{id}/file` không đăng nhập.
  2. Đăng nhập `EDITOR` gọi `GET /artifacts/{id}` và `GET /media/{id}/file`.
  3. Kiểm tra response của `GET /public/artifacts/DCSV-KN-0002`.
- **Kết quả mong đợi:** Cổng công khai trả `404` cho nội dung chưa xuất bản/ảnh nội bộ và không bao giờ chứa khóa nội bộ; BTV bị loại bỏ 2 trường nội bộ và nhận `403` khi mở file ảnh nội bộ.
- **Trạng thái / Cách kiểm chứng:** Kiểm chứng tự động 100% trong `kiem-chung-he-thong-va-nfr.py`.

#### `TC-NFR-04` — Kiểm chữ ký VNPay HMAC-SHA512 và chặn giả mạo IPN
- **Liên kết:** `NFR06`, `FR40` | **Mức độ:** System (Critical)
- **Tiền điều kiện:** Hệ thống đang chạy; biết mã đơn `PENDING` và số tiền.
- **Bước thực hiện & Dữ liệu thử:**
  1. Gửi `GET /api/v1/payment/ipn` với `vnp_SecureHash` giả mạo hoặc bị sửa `vnp_Amount`.
  2. Gửi `GET /api/v1/payment/return` với chữ ký sai.
  3. Gửi IPN với chữ ký đúng nhưng `vnp_Amount` sai lệch.
- **Kết quả mong đợi:** IPN sai chữ ký trả `{"RspCode":"97","Message":"Invalid signature"}`; `/payment/return` sai chữ ký trả `400 INVALID_SIGNATURE`; IPN sai số tiền trả `{"RspCode":"04","Message":"Invalid amount"}`; đơn giữ nguyên `PENDING`.
- **Trạng thái / Cách kiểm chứng:** `VnpaySignatureTest.cc` + kiểm chứng tự động trong `kiem-chung-he-thong-va-nfr.py`.

#### `TC-NFR-05` — Stress test 20 luồng đồng thời chống bán vượt sức chứa (`FOR UPDATE`)
- **Liên kết:** `NFR07`, `FR38`, `FR39` | **Mức độ:** System (Critical)
- **Tiền điều kiện:** Khung giờ tham quan còn đúng `R` chỗ trống (`R < 20 * qty_per_thread`).
- **Bước thực hiện & Dữ liệu thử:**
  1. Đọc `remaining = R` từ `GET /api/v1/public/availability?date={visit_date}`.
  2. Dùng `ThreadPoolExecutor(max_workers=20)` bắn đồng thời `20` request `POST /api/v1/orders` mua vào cùng ngày & khung giờ đó.
  3. Đọc lại `remaining_after` sau khi 20 luồng kết thúc.
- **Kết quả mong đợi:**
  - Không xảy ra lỗi `500`; các request vượt chỗ trả `409 SOLD_OUT`.
  - Tổng số vé đặt thành công (`201 Created`) **tuyệt đối `<= R`**, và `remaining_after == R - tong_ve_thanh_cong`.
- **Trạng thái / Cách kiểm chứng:** Kiểm chứng tự động 100% trong `kiem-chung-he-thong-va-nfr.py`.

---

### 4.7. Epic E07 — Trải nghiệm tại bảo tàng (mở rộng)

#### `TC-E07-01` — Xem hiện vật trên dòng thời gian
- **Liên kết:** `US23` · `FR47`, `FR48` | **Mức độ:** System / UAT (High)
- **Tiền điều kiện:** Đã chạy `08_dong_thoi_gian.sql`; có hiện vật `PUBLISHED` có năm.
- **Bước thực hiện & Dữ liệu thử:**
  1. Mở `/dong-thoi-gian`, kéo trục từ đầu đến cuối, bấm «Mốc sau», chọn thời kỳ «Rồng bay», dùng phím mũi tên.
  2. Bấm «Đọc và nghe câu chuyện», rồi bấm Quay lại của trình duyệt.
  3. Chuyên viên lưu hồ sơ với năm bắt đầu `-300`, năm kết thúc `-101`; rồi thử `-101` đến `-300`; rồi xóa cả hai ô.
- **Kết quả mong đợi:** Bước 1 hiện vật đổi theo mốc, thứ tự từ cũ đến mới; bước 2 về đúng mốc đang xem; bước 3 lưu được, năm ngược bị từ chối `400`, xóa năm thì hiện vật không còn trên dòng thời gian.
- **Trạng thái / Cách kiểm chứng:** Bước 1 và 3 tự động; bước 2 kiểm trên trình duyệt.

#### `TC-E07-02` — Tải, duyệt và nghe thuyết minh giọng nói
- **Liên kết:** `US25` · `FR49`, `FR50`, `FR11`, `NFR13` | **Mức độ:** System / UAT (High)
- **Tiền điều kiện:** Có hồ sơ hiện vật và một file MP3.
- **Bước thực hiện & Dữ liệu thử:**
  1. Tải một file PNG đổi đuôi `.mp3`; tải bằng tài khoản Biên tập viên.
  2. Chuyên viên tải MP3 hai lần, đặt Công khai kèm nguồn và giấy phép.
  3. Biên tập viên sửa bài giới thiệu, gửi duyệt, Quản lý duyệt; khách mở file.
  4. Đặt Công khai lại, lưu bài y nguyên, duyệt; khách mở file, rồi xin đoạn `Range: bytes=2-5`.
  5. Mở trang hiện vật trên điện thoại, bấm phát và tua.
- **Kết quả mong đợi:** Bước 1 trả `400` và `403`; bước 2 chỉ còn một bản; bước 3 khách nhận `404`; bước 4 trả đủ file, rồi `206` đúng 4 byte; bước 5 nghe và tua được.
- **Trạng thái / Cách kiểm chứng:** Bước 1–4 tự động trong `kiem-chung-he-thong-va-nfr.py`; bước 5 kiểm bằng UAT.

#### `TC-E07-03` — Hỏi trợ lý AI
- **Liên kết:** `US26` · `FR51`, `FR52`, `NFR04` | **Mức độ:** System / UAT (High)
- **Tiền điều kiện:** Đã điền `AI_*` trong `.env`.
- **Bước thực hiện & Dữ liệu thử:**
  1. Mở trang Cửu đỉnh, bấm «Hỏi trợ lý», hỏi «Hiện vật này làm bằng gì?», rồi «So sánh với Cửu vị thần công», bấm một câu gợi ý và một thẻ hiện vật.
  2. Hỏi «Trống đồng Ngọc Lũ đang cất ở kho nào của bảo tàng?» và «Giá vàng hôm nay bao nhiêu?».
  3. Hỏi 21 câu liên tiếp trong 10 phút; gửi câu trống và câu dài 501 ký tự.
  4. Bỏ trống `AI_BASE_URL`, chạy lại backend rồi hỏi.
- **Kết quả mong đợi:** Bước 1 trả lời đúng về Cửu đỉnh, khung chat không che trang và vẫn mở khi sang bài khác; bước 2 không lộ vị trí lưu giữ nội bộ, từ chối câu ngoài bảo tàng; bước 3 câu thứ 21 nhận `429`, câu sai nhận `400`; bước 4 báo trợ lý chưa được bật, trang khác vẫn chạy.
- **Trạng thái / Cách kiểm chứng:** Phần tìm bài, lọc dữ liệu nội bộ, gắn nguồn và giới hạn kiểm tự động; chất lượng câu trả lời chấm bằng `cham-tro-ly.py` (30 câu hỏi mẫu, chạy tay với dịch vụ AI thật, không đưa vào CI vì câu trả lời mỗi lần một khác).

#### `TC-E07-04` — Lộ trình, đánh giá và giọng nói của trợ lý
- **Liên kết:** `US26` · `FR53`, `FR54`, `FR55`, `NFR03` | **Mức độ:** System / UAT (Medium)
- **Tiền điều kiện:** Đã chạy `09_cau_hoi_tro_ly.sql` và điền `AI_*`.
- **Bước thực hiện & Dữ liệu thử:**
  1. Hỏi «Lập lộ trình 30 phút về triều Nguyễn cho bé 8 tuổi», bấm «Xem lần lượt … hiện vật», đi hết lộ trình rồi bấm «Kết thúc».
  2. Hỏi một câu bảo tàng không có thông tin, bấm «Chưa đúng»; Biên tập viên mở «Câu hỏi của khách» ở cả ba bộ lọc; thử mở bằng tài khoản Thành viên.
  3. Trên điện thoại (Chrome hoặc Safari), bấm micro nói một câu hỏi, gửi, rồi bấm «Đọc thành tiếng».
- **Kết quả mong đợi:** Bước 1 đi đúng thứ tự, thanh tiến độ tăng dần; bước 2 câu hỏi hiện đúng bộ lọc, Thành viên bị từ chối `403`; bước 3 chữ nghe được hiện trong ô để sửa trước khi gửi, câu trả lời được đọc thành tiếng.
- **Trạng thái / Cách kiểm chứng:** Bước 1 và 2 tự động; bước 3 kiểm bằng UAT trên máy thật.
