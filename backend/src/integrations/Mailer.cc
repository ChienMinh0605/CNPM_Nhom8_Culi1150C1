#include "integrations/Mailer.h"

#include <curl/curl.h>
#include <drogon/drogon.h>
#include <trantor/net/EventLoopThread.h>

#include <algorithm>
#include <ctime>
#include <memory>

#include "utils/Env.h"

namespace dcsv {

namespace {

// Một luồng riêng cho mọi lần gửi: libcurl chặn luồng tới khi gửi xong.
trantor::EventLoop *mailLoop() {
  static auto *thread = [] {
    curl_global_init(CURL_GLOBAL_DEFAULT);
    auto *t = new trantor::EventLoopThread("mail");
    t->run();
    return t;
  }();
  return thread->getLoop();
}

std::string rfc5322Date() {
  const std::time_t now = std::time(nullptr);
  std::tm local{};
  localtime_r(&now, &local);
  char buffer[64];
  std::strftime(buffer, sizeof buffer, "%a, %d %b %Y %H:%M:%S %z", &local);
  return buffer;
}

struct Upload {
  std::string data;
  std::size_t offset = 0;
};

std::size_t readMessage(char *buffer, std::size_t size, std::size_t count,
                        void *userData) {
  auto *upload = static_cast<Upload *>(userData);
  const std::size_t n = std::min(size * count, upload->data.size() - upload->offset);
  upload->data.copy(buffer, n, upload->offset);
  upload->offset += n;
  return n;
}

void deliverSmtp(const MailContent &mail) {
  const std::string url = env("SMTP_URL");
  if (url.empty()) {
    LOG_ERROR << "Chưa cấu hình SMTP_URL nên không gửi thư \"" << mail.subject
              << "\"";
    return;
  }
  const std::string from = env("MAIL_FROM_ADDRESS", "no-reply@dcsv.test");
  unsigned char random[12];
  drogon::utils::secureRandomBytes(random, sizeof random);
  Upload upload{buildMime(mail, from,
                          env("MAIL_FROM_NAME", "Bảo tàng Dòng chảy Sử Việt"),
                          "dcsv-" + drogon::utils::binaryStringToHex(
                                        random, sizeof random, true),
                          rfc5322Date())};

  std::unique_ptr<CURL, decltype(&curl_easy_cleanup)> curl(curl_easy_init(),
                                                           &curl_easy_cleanup);
  if (!curl) {
    LOG_ERROR << "Không khởi tạo được libcurl để gửi thư";
    return;
  }
  const std::string user = env("SMTP_USER");
  const std::string password = env("SMTP_PASSWORD");
  const std::string mailFrom = "<" + from + ">";
  curl_slist *recipients =
      curl_slist_append(nullptr, ("<" + mail.toAddress + ">").c_str());
  curl_easy_setopt(curl.get(), CURLOPT_URL, url.c_str());
  if (!user.empty()) {
    // Có mật khẩu thì không bao giờ gửi qua kết nối chưa mã hóa.
    curl_easy_setopt(curl.get(), CURLOPT_USE_SSL, static_cast<long>(CURLUSESSL_ALL));
    curl_easy_setopt(curl.get(), CURLOPT_USERNAME, user.c_str());
    curl_easy_setopt(curl.get(), CURLOPT_PASSWORD, password.c_str());
  }
  curl_easy_setopt(curl.get(), CURLOPT_MAIL_FROM, mailFrom.c_str());
  curl_easy_setopt(curl.get(), CURLOPT_MAIL_RCPT, recipients);
  curl_easy_setopt(curl.get(), CURLOPT_READFUNCTION, readMessage);
  curl_easy_setopt(curl.get(), CURLOPT_READDATA, &upload);
  curl_easy_setopt(curl.get(), CURLOPT_UPLOAD, 1L);
  curl_easy_setopt(curl.get(), CURLOPT_TIMEOUT, 30L);
  const CURLcode result = curl_easy_perform(curl.get());
  curl_slist_free_all(recipients);
  if (result != CURLE_OK) {
    // Không ghi địa chỉ người nhận vào log.
    LOG_ERROR << "Gửi thư \"" << mail.subject
              << "\" thất bại: " << curl_easy_strerror(result);
  }
}

}  // namespace

const Mailer &Mailer::defaultInstance() {
  static const Mailer instance;
  return instance;
}

void Mailer::send(MailContent mail) const {
  mailLoop()->queueInLoop([mail = std::move(mail)] { deliverSmtp(mail); });
}

void Mailer::sendInBackground(MailContent mail) {
  defaultInstance().send(std::move(mail));
}

}  // namespace dcsv
