# filters

Bộ lọc của Drogon chạy trước controller: kiểm tra JWT và vai trò (NFR03).
Chưa đăng nhập hoặc token hết hiệu lực trả 401, sai vai trò trả 403.

Các bộ lọc có sẵn trong `AuthFilters.h`: `dcsv::LoggedIn`, `dcsv::AdminOnly`, `dcsv::ManagerOnly`,
`dcsv::CuratorOnly`, `dcsv::EditorOnly`, `dcsv::ContentStaff` (QL, CV, BTV), `dcsv::ReviewStaff` (QL, BTV), `dcsv::TicketStaffOnly`, `dcsv::MemberOnly`. Gắn vào route ở tham số cuối của `ADD_METHOD_TO`.
