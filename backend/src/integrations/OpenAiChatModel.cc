#include "integrations/OpenAiChatModel.h"

#include <drogon/drogon.h>

#include "utils/Env.h"

namespace dcsv {

namespace {

constexpr double TIMEOUT_SECONDS = 45;
constexpr double TEMPERATURE = 0.2;  // thấp để bám dữ liệu, ít bịa
constexpr int MAX_TOKENS = 2048;  // gồm cả phần mô hình tự suy luận

ChatModelError unavailable() {
  return ChatModelError("AI_UNAVAILABLE",
                        "Trợ lý đang bận, bạn thử lại sau ít phút");
}

}  // namespace

const OpenAiChatModel &OpenAiChatModel::defaultInstance() {
  static const OpenAiChatModel instance;
  return instance;
}

drogon::Task<std::string> OpenAiChatModel::reply(
    std::vector<ChatMessage> messages) const {
  const std::string baseUrl = env("AI_BASE_URL");
  const std::string model = env("AI_MODEL");
  const auto scheme = baseUrl.find("://");
  if (model.empty() || scheme == std::string::npos) {
    throw ChatModelError("AI_NOT_CONFIGURED", "Trợ lý chưa được bật");
  }
  const auto slash = baseUrl.find('/', scheme + 3);
  const std::string host = baseUrl.substr(0, slash);
  std::string path = slash == std::string::npos ? "" : baseUrl.substr(slash);
  while (!path.empty() && path.back() == '/') path.pop_back();

  Json::Value body;
  body["model"] = model;
  body["max_tokens"] = MAX_TOKENS;
  body["temperature"] = TEMPERATURE;
  const std::string effort = env("AI_REASONING_EFFORT");
  if (!effort.empty()) body["reasoning_effort"] = effort;
  for (const auto &message : messages) {
    Json::Value item;
    item["role"] = message.role;
    item["content"] = message.content;
    body["messages"].append(item);
  }
  auto request = drogon::HttpRequest::newHttpJsonRequest(body);
  request->setMethod(drogon::Post);
  request->setPath(path + "/chat/completions");
  const std::string key = env("AI_API_KEY");
  if (!key.empty()) request->addHeader("Authorization", "Bearer " + key);

  drogon::HttpResponsePtr response;
  try {
    const auto client = drogon::HttpClient::newHttpClient(
        host, trantor::EventLoop::getEventLoopOfCurrentThread());
    response = co_await client->sendRequestCoro(request, TIMEOUT_SECONDS);
  } catch (const std::exception &e) {
    LOG_ERROR << "Không gọi được dịch vụ AI: " << e.what();
    throw unavailable();
  }
  if (response->statusCode() != drogon::k200OK) {
    // Chỉ ghi mã HTTP: nội dung lỗi có thể nhắc lại khóa hoặc câu hỏi của khách.
    LOG_ERROR << "Dịch vụ AI trả mã " << response->statusCode();
    throw unavailable();
  }
  const auto json = response->getJsonObject();
  if (json && json->isObject() && (*json)["choices"].isArray() &&
      !(*json)["choices"].empty()) {
    const Json::Value &content = (*json)["choices"][0]["message"]["content"];
    if (content.isString() && !content.asString().empty()) {
      co_return content.asString();
    }
  }
  LOG_ERROR << "Dịch vụ AI trả câu trả lời rỗng hoặc sai dạng";
  throw unavailable();
}

}  // namespace dcsv
