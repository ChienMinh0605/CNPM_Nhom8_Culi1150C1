#include "integrations/OpenAiChatModel.h"

#include <drogon/drogon.h>

#include <sstream>

#include "utils/AccountRules.h"
#include "utils/Env.h"

namespace dcsv {

namespace {

constexpr double TIMEOUT_SECONDS = 20;  // cho mỗi model
constexpr double TEMPERATURE = 0.2;  // thấp để bám dữ liệu, ít bịa
constexpr int MAX_TOKENS = 8192;  // gồm cả phần mô hình tự suy luận

// Chữ trả lời trong phản hồi, "" nếu lỗi. Chỉ ghi mã HTTP vào log: nội dung lỗi có
// thể nhắc lại khóa hoặc câu hỏi của khách.
std::string contentOf(const drogon::HttpResponsePtr &response,
                      const std::string &model) {
  if (response->statusCode() != drogon::k200OK) {
    LOG_ERROR << model << " trả mã " << response->statusCode();
    return "";
  }
  const auto json = response->getJsonObject();
  if (json && json->isObject() && (*json)["choices"].isArray() &&
      !(*json)["choices"].empty()) {
    const Json::Value &choice = (*json)["choices"][0];
    if (choice["finish_reason"].isString() &&
        choice["finish_reason"].asString() == "length") {
      LOG_ERROR << model << " trả câu bị cắt ngang vì quá MAX_TOKENS";
      return "";
    }
    const Json::Value &content = choice["message"]["content"];
    if (content.isString() && !content.asString().empty()) {
      return content.asString();
    }
  }
  LOG_ERROR << model << " trả câu trả lời rỗng hoặc sai dạng";
  return "";
}

}  // namespace

const OpenAiChatModel &OpenAiChatModel::defaultInstance() {
  static const OpenAiChatModel instance;
  return instance;
}

drogon::Task<std::string> OpenAiChatModel::reply(
    std::vector<ChatMessage> messages, bool careful) const {
  const std::string baseUrl = env("AI_BASE_URL");
  const auto scheme = baseUrl.find("://");
  // Nhiều model cách nhau bằng dấu phẩy: model trước bận hay hết lượt thì thử
  // model sau.
  std::vector<std::string> models;
  std::istringstream names(env("AI_MODEL"));
  for (std::string name; std::getline(names, name, ',');) {
    name = trim(name);
    if (!name.empty()) models.push_back(name);
  }
  if (models.empty() || scheme == std::string::npos) {
    throw ChatModelError("AI_NOT_CONFIGURED", "Trợ lý chưa được bật");
  }
  const auto slash = baseUrl.find('/', scheme + 3);
  const std::string host = baseUrl.substr(0, slash);
  std::string path = slash == std::string::npos ? "" : baseUrl.substr(slash);
  while (!path.empty() && path.back() == '/') path.pop_back();
  path += "/chat/completions";

  Json::Value body;
  body["max_tokens"] = MAX_TOKENS;
  body["temperature"] = TEMPERATURE;
  const std::string normal = env("AI_REASONING_EFFORT");
  const std::string effort =
      careful ? env("AI_REASONING_EFFORT_HARD", normal) : normal;
  if (!effort.empty()) body["reasoning_effort"] = effort;
  for (const auto &message : messages) {
    Json::Value item;
    item["role"] = message.role;
    item["content"] = message.content;
    body["messages"].append(item);
  }
  const std::string authorization = "Bearer " + env("AI_API_KEY");
  const auto client = drogon::HttpClient::newHttpClient(
      host, trantor::EventLoop::getEventLoopOfCurrentThread());
  for (const auto &model : models) {
    body["model"] = model;
    auto request = drogon::HttpRequest::newHttpJsonRequest(body);
    request->setMethod(drogon::Post);
    request->setPath(path);
    request->addHeader("Authorization", authorization);
    drogon::HttpResponsePtr response;
    try {
      response = co_await client->sendRequestCoro(request, TIMEOUT_SECONDS);
    } catch (const std::exception &e) {
      LOG_ERROR << "Không gọi được " << model << ": " << e.what();
      continue;
    }
    std::string answer = contentOf(response, model);
    if (!answer.empty()) co_return answer;
  }
  throw ChatModelError("AI_UNAVAILABLE",
                       "Trợ lý đang bận, bạn thử lại sau ít phút");
}

}  // namespace dcsv
