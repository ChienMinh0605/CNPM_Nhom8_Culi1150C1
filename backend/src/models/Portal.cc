#include "models/Portal.h"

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

}  // namespace dcsv
