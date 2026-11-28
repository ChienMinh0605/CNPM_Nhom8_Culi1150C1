#pragma once

#include <drogon/MultiPart.h>
#include <drogon/utils/coroutine.h>

#include <string>
#include <utility>
#include <vector>

#include "models/Account.h"
#include "models/Content.h"
#include "models/Exhibition.h"

namespace dcsv {

// US11 – Tạo trang triển lãm (FR25–FR27). Tạo, sửa, xóa, đổi ảnh bìa: Biên
// tập viên người tạo; xem: người tạo và Quản lý. Gửi duyệt, duyệt, từ chối,
// gỡ đi qua ContentService với type "exhibition". Lỗi ném ArtifactError:
// NOT_FOUND, NOT_OWNER, CONTENT_LOCKED, NOT_DRAFT, INVALID_INPUT,
// INVALID_FILE, INVALID_STATE.
class ExhibitionService {
 public:
  // Quản lý: mọi triển lãm; Biên tập viên: của mình.
  static drogon::Task<std::vector<Exhibition>> list(Account viewer,
                                                    ContentQuery query);

  static drogon::Task<Exhibition> detail(long id, Account viewer);

  static drogon::Task<Exhibition> create(ExhibitionRequest request, long editorId);

  static drogon::Task<Exhibition> update(long id, ExhibitionRequest request,
                                         long editorId);

  // Chỉ Nháp; xóa luôn ảnh bìa trong kho.
  static drogon::Task<> remove(long id, long editorId);

  // Cùng quy tắc ảnh như ảnh hiện vật; ảnh bìa cũ bị xóa.
  static drogon::Task<Exhibition> setCover(long id, drogon::HttpFile file,
                                           long editorId);

  // { khóa file, Content-Type } của ảnh bìa cho nhân viên xem trước.
  static drogon::Task<std::pair<std::string, std::string>> cover(long id,
                                                                 Account viewer);
};

}  // namespace dcsv
