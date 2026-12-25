# Tài liệu dự án – DCSV Digital CMS

| Thư mục | Nội dung |
|---|---|
| [yeu-cau/](yeu-cau/) | Tài liệu đặc tả yêu cầu (22 User Stories, 46 FR, 13 NFR) và [Ma trận phân quyền v1.0](yeu-cau/MaTranPhanQuyen_DCSV_DigitalCMS_v10.docx) |
| [thiet-ke/](thiet-ke/) | [Kiến trúc 4+1](thiet-ke/kien-truc.md), [Đặc tả API](thiet-ke/api.md), [Mô hình dữ liệu ERD](thiet-ke/erd.md), [ERD_DCSV.png](thiet-ke/ERD_DCSV.png), sơ đồ tổng quan (Hình 1) và 12 sơ đồ UML (Hình 2–13) |
| [kiem-thu/](kiem-thu/) | [VModel_DCSV.png](kiem-thu/VModel_DCSV.png), [Kế hoạch kiểm thử V-Model](kiem-thu/ke-hoach-kiem-thu-v-model.md), [Ma trận truy vết RTM & Test Case](kiem-thu/ma-tran-truy-vet-va-test-case.md), script kiểm chứng tự động [kiem-chung-he-thong-va-nfr.py](kiem-thu/kiem-chung-he-thong-va-nfr.py) |
| [du-lieu/](du-lieu/) | [nguon-hien-vat.md](du-lieu/nguon-hien-vat.md) (nguồn, ảnh và giấy phép của 36 hiện vật thật trong 5 khu) |
| [quan-ly/](quan-ly/) | [Backlog theo sprint](quan-ly/backlog.md) (trạng thái hoàn thiện E01–E06), [Quản lý rủi ro](quan-ly/quan-ly-rui-ro.md) |
| [bao-cao/](bao-cao/) | [Báo cáo cuối kỳ](bao-cao/bao-cao-cuoi-ky.pdf) và [slide cuối kỳ](bao-cao/slide-cuoi-ky.pdf) (PDF, đã lược mã số sinh viên) |

---

## Danh sách sơ đồ & hình vẽ

| Hình | Nội dung | Tệp ảnh | Nguồn / Tài liệu liên quan |
|---|---|---|---|
| 1 | Tổng quan hệ thống mức cao | [HighLevel_SystemOverview_DCSV.png](thiet-ke/HighLevel_SystemOverview_DCSV.png) | [HighLevel_SystemOverview_DCSV.drawio](thiet-ke/HighLevel_SystemOverview_DCSV.drawio) |
| 2 | Use case tổng quát | [UC01_TongQuat.png](thiet-ke/uml/UseCase/UC01_TongQuat.png) | `thiet-ke/uml/UseCase/` |
| 3 | Use case quản lý nội dung (E02, E03) | [UC02_QuanLyNoiDung_E02_E03.png](thiet-ke/uml/UseCase/UC02_QuanLyNoiDung_E02_E03.png) | `thiet-ke/uml/UseCase/` |
| 4 | Use case bán vé và soát vé (E05) | [UC03_BanVe_SoatVe_E05.png](thiet-ke/uml/UseCase/UC03_BanVe_SoatVe_E05.png) | `thiet-ke/uml/UseCase/` |
| 5 | Activity biên tập và duyệt nội dung | [AD01_BienTap_DuyetNoiDung_E03.png](thiet-ke/uml/Activity/AD01_BienTap_DuyetNoiDung_E03.png) | `thiet-ke/uml/Activity/` |
| 6 | Activity mua vé online | [AD02_MuaVeOnline_E05.png](thiet-ke/uml/Activity/AD02_MuaVeOnline_E05.png) | `thiet-ke/uml/Activity/` |
| 7 | Activity soát vé QR | [AD03_SoatVeQR_E05.png](thiet-ke/uml/Activity/AD03_SoatVeQR_E05.png) | `thiet-ke/uml/Activity/` |
| 8 | State vòng đời nội dung | [SM01_VongDoiNoiDung.png](thiet-ke/uml/State/SM01_VongDoiNoiDung.png) | `thiet-ke/uml/State/` |
| 9 | State vòng đời đơn vé | [SM02_VongDoiDonVe.png](thiet-ke/uml/State/SM02_VongDoiDonVe.png) | `thiet-ke/uml/State/` |
| 10 | Class – mô hình khái niệm | [CD01_MoHinhKhaiNiem.png](thiet-ke/uml/Class/CD01_MoHinhKhaiNiem.png) | `thiet-ke/uml/Class/` |
| 11 | Class – thiết kế phân hệ bán vé | [CD02_ThietKe_BanVe_E05.png](thiet-ke/uml/Class/CD02_ThietKe_BanVe_E05.png) | `thiet-ke/uml/Class/` |
| 12 | Sequence mua vé online qua VNPay | [SD01_MuaVeOnline_VNPay.png](thiet-ke/uml/Sequence/SD01_MuaVeOnline_VNPay.png) | `thiet-ke/uml/Sequence/` |
| 13 | Sequence soát vé QR | [SD02_SoatVeQR.png](thiet-ke/uml/Sequence/SD02_SoatVeQR.png) | `thiet-ke/uml/Sequence/` |
| 14 | Sơ đồ thực thể – liên kết vật lý (PostgreSQL 17) | [ERD_DCSV.png](thiet-ke/ERD_DCSV.png) | [ERD_DCSV.drawio](thiet-ke/ERD_DCSV.drawio) · [thiet-ke/erd.md](thiet-ke/erd.md) |
| 15 | Quy trình chữ V (V-Model) & V&V | [VModel_DCSV.png](kiem-thu/VModel_DCSV.png) | [VModel_DCSV.drawio](kiem-thu/VModel_DCSV.drawio) · [ke-hoach-kiem-thu-v-model.md](kiem-thu/ke-hoach-kiem-thu-v-model.md) |

Mỗi sơ đồ UML và thiết kế đều có file nguồn `.drawio` (chỉnh sửa bằng draw.io) và file `.puml` (cho các sơ đồ UML) đi kèm cùng thư mục.

---

## Trạng thái hoàn thiện giai đoạn thiết kế & kiểm thử

- [x] ERD vật lý 12 bảng và lược đồ PostgreSQL 17 ([database/init/02_schema.sql](../database/init/02_schema.sql), [thiet-ke/erd.md](thiet-ke/erd.md), [thiet-ke/ERD_DCSV.png](thiet-ke/ERD_DCSV.png))
- [x] Giao diện Flutter Web đầy đủ 4 nhóm chức năng (`portal`, `auth`, `admin`, `checkin`) và responsive `360px`–`1920px`
- [x] Đặc tả REST API chính thức cho toàn bộ E01–E06 ([thiet-ke/api.md](thiet-ke/api.md))
- [x] Chuẩn hóa kiểu dữ liệu C++20 và kiến trúc phân lớp + 4+1 Views ([CD02_ThietKe_BanVe_E05.png](thiet-ke/uml/Class/CD02_ThietKe_BanVe_E05.png), [thiet-ke/kien-truc.md](thiet-ke/kien-truc.md))
- [x] Hoàn thiện bộ tài liệu V-Model, ma trận truy vết 100% US/FR/NFR và script kiểm chứng tự động ([kiem-thu/](kiem-thu/))
