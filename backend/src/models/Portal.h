#pragma once

#include <json/json.h>

#include <string>
#include <vector>

#include "models/Artifact.h"
#include "models/Exhibition.h"
#include "models/TicketType.h"
#include "models/TimeSlot.h"
#include "models/Zone.h"

namespace dcsv {

// Trang chủ cổng công khai (FR28).
struct PublicHome {
  std::vector<Zone> zones;
  std::vector<Exhibition> currentExhibitions;
  std::vector<Artifact> featuredArtifacts;

  // { zones: [Khu], currentExhibitions: [thẻ triển lãm], featuredArtifacts:
  //   [thẻ hiện vật] }
  Json::Value toJson() const;
};

// Danh sách triển lãm công khai (FR33).
struct PublicExhibitionList {
  std::vector<Exhibition> items;

  // { items: [thẻ triển lãm], total }
  Json::Value toJson() const;
};

// Thông tin tham quan (FR29).
struct VisitInfo {
  std::string address;
  std::vector<TicketType> ticketTypes;  // chỉ loại vé đang bán
  std::vector<TimeSlot> timeSlots;
  std::vector<ClosedDay> closedDays;    // sắp tới

  // { address, ticketTypes, timeSlots, closedDays }
  Json::Value toJson() const;
};

// Trang HTML in nhãn đặt cạnh hiện vật (US23, FR47): mỗi nhãn có mã QR mở trang
// giới thiệu {baseUrl}/#/hien-vat/{mã}, tên và mã hiện vật.
std::string qrLabelsHtml(const std::vector<Artifact> &artifacts,
                         const std::string &baseUrl);

}  // namespace dcsv
