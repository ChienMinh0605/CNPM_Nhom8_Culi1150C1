#include "utils/Mail.h"

#include <openssl/evp.h>

namespace dcsv {

namespace {

std::string base64(std::string_view data) {
  std::string out(4 * ((data.size() + 2) / 3), '\0');
  const int written = EVP_EncodeBlock(
      reinterpret_cast<unsigned char *>(out.data()),
      reinterpret_cast<const unsigned char *>(data.data()),
      static_cast<int>(data.size()));
  out.resize(static_cast<std::size_t>(written));
  return out;
}

// Chữ có dấu trong tiêu đề thư (RFC 2047).
std::string encodedWord(const std::string &text) {
  return "=?UTF-8?B?" + base64(text) + "?=";
}

std::string address(const std::string &name, const std::string &email) {
  return name.empty() ? "<" + email + ">" : encodedWord(name) + " <" + email + ">";
}

std::string part(const std::string &contentType, const std::string &body) {
  return "Content-Type: " + contentType +
         "\r\nContent-Transfer-Encoding: base64\r\n\r\n" + base64Mime(body);
}

}  // namespace

std::string htmlEscape(std::string_view text) {
  std::string out;
  for (const char c : text) {
    switch (c) {
      case '&': out += "&amp;"; break;
      case '<': out += "&lt;"; break;
      case '>': out += "&gt;"; break;
      case '"': out += "&quot;"; break;
      default: out.push_back(c);
    }
  }
  return out;
}

std::string base64Mime(std::string_view data) {
  const std::string encoded = base64(data);
  std::string out;
  for (std::size_t i = 0; i < encoded.size(); i += 76) {
    out += encoded.substr(i, 76) + "\r\n";
  }
  return out;
}

std::string buildMime(const MailContent &mail, const std::string &fromAddress,
                      const std::string &fromName, const std::string &boundary,
                      const std::string &date) {
  const std::string alternative = boundary + "-a";
  const std::string related = boundary + "-r";
  std::string html = part("text/html; charset=UTF-8", mail.html);
  if (!mail.images.empty()) {
    std::string body = "--" + related + "\r\n" + html;
    for (const auto &image : mail.images) {
      body += "--" + related + "\r\nContent-ID: <" + image.contentId +
              ">\r\nContent-Disposition: inline\r\n" +
              part(image.contentType, image.data);
    }
    html = "Content-Type: multipart/related; boundary=\"" + related +
           "\"\r\n\r\n" + body + "--" + related + "--\r\n";
  }
  return "From: " + address(fromName, fromAddress) +
         "\r\nTo: " + address(mail.toName, mail.toAddress) +
         "\r\nSubject: " + encodedWord(mail.subject) + "\r\nDate: " + date +
         "\r\nMIME-Version: 1.0\r\nContent-Type: multipart/alternative; "
         "boundary=\"" + alternative + "\"\r\n\r\n--" + alternative + "\r\n" +
         part("text/plain; charset=UTF-8", mail.text) + "--" + alternative +
         "\r\n" + html + "--" + alternative + "--\r\n";
}

}  // namespace dcsv
