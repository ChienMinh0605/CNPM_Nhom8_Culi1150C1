#pragma once

#include <chrono>
#include <deque>
#include <mutex>
#include <string>
#include <unordered_map>

namespace dcsv {

// Mỗi khóa được tối đa limit lần trong khoảng window gần nhất (FR52).
// shortcut: đếm trong bộ nhớ, khởi động lại là về 0 và mỗi tiến trình đếm
// riêng; chạy nhiều bản backend thì chuyển sang đếm trong CSDL.
class RateLimit {
 public:
  using Clock = std::chrono::steady_clock;

  RateLimit(std::size_t limit, Clock::duration window)
      : limit_(limit), window_(window) {}

  // Ghi nhận một lần của key; false nếu đã hết lượt (lần đó không tính).
  bool allow(const std::string &key, Clock::time_point now = Clock::now()) {
    const std::lock_guard lock(mutex_);
    // Dọn khóa cũ để nhiều địa chỉ khác nhau không làm đầy bộ nhớ.
    if (hits_.size() > MAX_KEYS) {
      std::erase_if(hits_, [&](const auto &entry) {
        return entry.second.empty() || entry.second.back() <= now - window_;
      });
    }
    auto &times = hits_[key];
    while (!times.empty() && times.front() <= now - window_) times.pop_front();
    if (times.size() >= limit_) return false;
    times.push_back(now);
    return true;
  }

 private:
  static constexpr std::size_t MAX_KEYS = 10000;

  const std::size_t limit_;
  const Clock::duration window_;
  std::mutex mutex_;
  std::unordered_map<std::string, std::deque<Clock::time_point>> hits_;
};

}  // namespace dcsv
