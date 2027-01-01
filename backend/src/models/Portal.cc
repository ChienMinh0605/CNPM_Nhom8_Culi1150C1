#include "models/Portal.h"

#include "utils/Mail.h"
#include "utils/QrPng.h"

namespace dcsv {

namespace {

template <typename Model, typename ToJson>
Json::Value arrayOf(const std::vector<Model> &models, ToJson toJson) {
  Json::Value json(Json::arrayValue);
  for (const auto &model : models) json.append(toJson(model));
  return json;
}

}  // namespace

Json::Value PublicHome::toJson() const {
  Json::Value json;
  json["zones"] = arrayOf(zones, [](const Zone &z) { return z.toJson(); });
  json["currentExhibitions"] = arrayOf(
      currentExhibitions, [](const Exhibition &e) { return e.toPublicJson(); });
  json["featuredArtifacts"] = arrayOf(
      featuredArtifacts, [](const Artifact &a) { return a.toPublicJson(); });
  return json;
}

Json::Value PublicExhibitionList::toJson() const {
  Json::Value json;
  json["items"] =
      arrayOf(items, [](const Exhibition &e) { return e.toPublicJson(); });
  json["total"] = static_cast<Json::UInt64>(items.size());
  return json;
}

Json::Value VisitInfo::toJson() const {
  Json::Value json;
  json["address"] = address;
  json["ticketTypes"] =
      arrayOf(ticketTypes, [](const TicketType &t) { return t.toJson(); });
  json["timeSlots"] = arrayOf(timeSlots, [](const TimeSlot &t) { return t.toJson(); });
  json["closedDays"] =
      arrayOf(closedDays, [](const ClosedDay &d) { return d.toJson(); });
  return json;
}

std::string qrLabelsHtml(const std::vector<Artifact> &artifacts,
                         const std::string &baseUrl) {
  std::string html =
      "<!DOCTYPE html><html lang=\"vi\"><head><meta charset=\"utf-8\">"
      "<meta name=\"viewport\" content=\"width=device-width\">"
      "<title>Nhãn QR hiện vật</title><style>"
      "body{font-family:sans-serif;margin:16px;color:#2b1a12}"
      "main{display:grid;grid-template-columns:repeat(auto-fill,minmax(200px,1fr));"
      "gap:12px}"
      "section{border:1px solid #8a1c1c;border-radius:6px;padding:12px;"
      "text-align:center;break-inside:avoid}"
      "img{width:150px;height:150px}h2{font-size:15px;margin:6px 0}"
      "p{font-size:12px;margin:2px 0}@media print{button{display:none}}"
      "</style></head><body><p><button onclick=\"print()\">In nhãn</button></p>"
      "<main>";
  for (const auto &artifact : artifacts) {
    html += "<section><img alt=\"Mã QR " + htmlEscape(artifact.code) +
            "\" src=\"data:image/png;base64," +
            base64Mime(qrPng(baseUrl + "/#/hien-vat/" + artifact.code)) +
            "\"><h2>" + htmlEscape(artifact.name) + "</h2><p>" +
            htmlEscape(artifact.code) + " · " + htmlEscape(artifact.zoneName) +
            "</p><p>Quét để đọc câu chuyện</p></section>";
  }
  return html + "</main></body></html>";
}

}  // namespace dcsv
