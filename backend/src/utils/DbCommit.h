#pragma once

#include <drogon/orm/DbClient.h>

#include <coroutine>
#include <memory>
#include <stdexcept>

namespace dcsv {

// Giao dịch Drogon chỉ commit khi biến giao dịch bị hủy, và việc đó chạy nền:
// nếu trả kết quả ngay thì lệnh kế tiếp của người dùng có thể chưa thấy dữ liệu
// vừa ghi. Gọi `co_await commit(std::move(tx));` trước khi trả kết quả để chờ
// commit xong; ném lỗi nếu commit thất bại. Không dùng sau tx->rollback().
struct CommitAwaiter {
  std::shared_ptr<drogon::orm::Transaction> tx;
  bool committed = false;

  bool await_ready() const noexcept { return false; }
  void await_suspend(std::coroutine_handle<> handle) {
    tx->setCommitCallback([this, handle](bool ok) {
      committed = ok;
      handle.resume();
    });
    tx.reset();  // bỏ tham chiếu cuối: Drogon gửi COMMIT
  }
  void await_resume() const {
    if (!committed) throw std::runtime_error("Không lưu được thay đổi vào CSDL");
  }
};

inline CommitAwaiter commit(std::shared_ptr<drogon::orm::Transaction> tx) {
  return CommitAwaiter{std::move(tx)};
}

}  // namespace dcsv
