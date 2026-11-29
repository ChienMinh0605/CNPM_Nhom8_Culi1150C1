#include <gtest/gtest.h>

#include <map>
#include <memory>
#include <stdexcept>
#include <string>
#include <string_view>
#include <type_traits>
#include <vector>

#include "integrations/EmailSender.h"
#include "integrations/ImageStorage.h"
#include "integrations/PaymentGateway.h"
#include "models/Artifact.h"
#include "models/Content.h"
#include "models/Exhibition.h"
#include "models/TicketOrder.h"

namespace dcsv {
namespace {

class FakePaymentGateway final : public PaymentGateway {
 public:
  mutable bool signatureValid = true;
  mutable std::vector<std::string> createdOrderCodes;
  mutable int verifyCalls = 0;

  std::string createUrl(const std::string &orderCode, int amount,
                        const std::string &clientIp,
                        int holdMinutes) const override {
    createdOrderCodes.push_back(orderCode);
    return "https://fake-pay.test/pay?code=" + orderCode +
           "&amount=" + std::to_string(amount) + "&ip=" + clientIp +
           "&hold=" + std::to_string(holdMinutes);
  }

  bool verifySignature(const VnpayParams &) const override {
    ++verifyCalls;
    return signatureValid;
  }
};

class SpyEmailSender final : public EmailSender {
 public:
  mutable std::vector<MailContent> sentMails;

  void send(MailContent mail) const override {
    sentMails.push_back(std::move(mail));
  }
};

class InMemoryImageStorage final : public ImageStorage {
 public:
  mutable int nextId = 1;
  mutable std::map<std::string, std::string> blobs;

  std::string store(std::string_view data) const override {
    const std::string key = "img_" + std::to_string(nextId++);
    blobs[key] = std::string(data);
    return key;
  }

  void erase(const std::string &key) const override { blobs.erase(key); }
};

// Consumer mẫu minh họa Aggregation với ImageStorage (không sở hữu vòng đời).
class ScopedImageConsumer {
 public:
  explicit ScopedImageConsumer(const ImageStorage &storage)
      : storage_(storage) {}

  std::string upload(std::string_view bytes) const {
    return storage_.store(bytes);
  }

 private:
  const ImageStorage &storage_;
};

Artifact makeReadyArtifact() {
  Artifact artifact;
  artifact.id = 10;
  artifact.code = "DCSV-KN-0001";
  artifact.name = "Trống đồng Ngọc Lũ";
  artifact.summary = "Hiện vật tiêu biểu thời Đông Sơn";
  artifact.publicDescription = "Bài giới thiệu chi tiết về trống đồng.";
  artifact.editorId = 4;
  artifact.editorName = "Lan";
  artifact.updatedAt = "2026-11-28T09:00:00+07:00";
  return artifact;
}

Exhibition makeReadyExhibition() {
  Exhibition exhibition;
  exhibition.id = 20;
  exhibition.title = "Âm vang Đông Sơn";
  exhibition.summary = "Triển lãm chuyên đề văn hóa Đông Sơn";
  exhibition.description = "# Giới thiệu triển lãm";
  exhibition.hasCover = true;
  exhibition.editorId = 5;
  exhibition.editorName = "Minh";
  exhibition.updatedAt = "2026-11-28T09:30:00+07:00";
  ExhibitionItem item;
  item.artifactId = 10;
  item.name = "Trống đồng Ngọc Lũ";
  exhibition.items.push_back(item);
  return exhibition;
}

}  // namespace

TEST(OopGeneralization, ContentIsAbstractAndPolymorphic) {
  static_assert(std::is_abstract_v<Content>);
  static_assert(std::is_base_of_v<Content, Artifact>);
  static_assert(std::is_base_of_v<Content, Exhibition>);
  EXPECT_TRUE(std::is_abstract_v<Content>);
  EXPECT_TRUE((std::is_base_of_v<Content, Artifact>));
  EXPECT_TRUE((std::is_base_of_v<Content, Exhibition>));

  std::vector<std::unique_ptr<Content>> contents;
  contents.push_back(std::make_unique<Artifact>(makeReadyArtifact()));
  contents.push_back(std::make_unique<Exhibition>(makeReadyExhibition()));

  EXPECT_EQ(contents[0]->contentType(), "artifact");
  EXPECT_EQ(contents[0]->displayTitle(), "Trống đồng Ngọc Lũ");
  EXPECT_EQ(contents[0]->displayCode(), "DCSV-KN-0001");
  EXPECT_EQ(contents[0]->assignedEditorId(), std::optional<long>(4));

  EXPECT_EQ(contents[1]->contentType(), "exhibition");
  EXPECT_EQ(contents[1]->displayTitle(), "Âm vang Đông Sơn");
  EXPECT_EQ(contents[1]->displayCode(), "");
  EXPECT_EQ(contents[1]->assignedEditorId(), std::optional<long>(5));

  const ContentItem artifactItem = contents[0]->toContentItem();
  EXPECT_EQ(artifactItem.type, "artifact");
  EXPECT_EQ(artifactItem.id, 10);
  EXPECT_EQ(artifactItem.title, "Trống đồng Ngọc Lũ");
  EXPECT_EQ(artifactItem.code, "DCSV-KN-0001");

  const ContentItem exhibitionItem = contents[1]->toContentItem();
  EXPECT_EQ(exhibitionItem.type, "exhibition");
  EXPECT_EQ(exhibitionItem.id, 20);
  EXPECT_EQ(exhibitionItem.title, "Âm vang Đông Sơn");
  EXPECT_EQ(exhibitionItem.code, "");
}

TEST(OopGeneralization, ContentLifecycleTransitionsEnforceRules) {
  Artifact incompleteArtifact;
  incompleteArtifact.id = 1;
  incompleteArtifact.name = "Bình gốm";
  std::string why;
  EXPECT_FALSE(incompleteArtifact.readyForReview(&why));
  EXPECT_NE(why.find("tóm tắt"), std::string::npos);
  EXPECT_THROW(incompleteArtifact.submitForReview("2026-11-28T10:00:00+07:00"),
               std::logic_error);

  Exhibition incompleteExhibition;
  incompleteExhibition.id = 2;
  incompleteExhibition.title = "Gốm cổ";
  incompleteExhibition.summary = "Tóm tắt";
  incompleteExhibition.description = "Nội dung";
  incompleteExhibition.hasCover = false;
  EXPECT_FALSE(incompleteExhibition.readyForReview(&why));
  EXPECT_NE(why.find("ảnh bìa"), std::string::npos);
  EXPECT_THROW(incompleteExhibition.submitForReview("2026-11-28T10:00:00+07:00"),
               std::logic_error);

  std::vector<std::unique_ptr<Content>> contents;
  contents.push_back(std::make_unique<Artifact>(makeReadyArtifact()));
  contents.push_back(std::make_unique<Exhibition>(makeReadyExhibition()));

  for (auto &content : contents) {
    EXPECT_EQ(content->status, "DRAFT");
    EXPECT_THROW(content->approve("2026-11-28T10:00:00+07:00"), std::logic_error);

    content->submitForReview("2026-11-28T10:00:00+07:00");
    EXPECT_EQ(content->status, "PENDING");
    EXPECT_EQ(content->submittedAt,
              std::optional<std::string>("2026-11-28T10:00:00+07:00"));
    EXPECT_EQ(content->rejectReason, std::nullopt);

    EXPECT_THROW(content->edit(), std::logic_error);
    EXPECT_THROW(content->reject("   "), std::logic_error);

    content->reject("  Thiếu nguồn ảnh  ");
    EXPECT_EQ(content->status, "DRAFT");
    EXPECT_EQ(content->rejectReason,
              std::optional<std::string>("Thiếu nguồn ảnh"));

    content->submitForReview("2026-11-28T11:00:00+07:00");
    EXPECT_EQ(content->status, "PENDING");
    EXPECT_EQ(content->rejectReason, std::nullopt);

    content->approve("2026-11-28T12:00:00+07:00");
    EXPECT_EQ(content->status, "PUBLISHED");
    EXPECT_EQ(content->publishedAt,
              std::optional<std::string>("2026-11-28T12:00:00+07:00"));

    content->unpublish();
    EXPECT_EQ(content->status, "UNPUBLISHED");
    EXPECT_THROW(content->unpublish(), std::logic_error);

    content->edit();
    EXPECT_EQ(content->status, "DRAFT");

    content->submitForReview("2026-11-28T13:00:00+07:00");
    content->approve("2026-11-28T14:00:00+07:00");
    content->edit();
    EXPECT_EQ(content->status, "DRAFT");
  }
}

TEST(OopComposition, ParentsOwnChildCollectionsByValue) {
  Artifact artifact = makeReadyArtifact();
  MediaAsset media1;
  media1.id = 101;
  media1.title = "Mặt trống";
  MediaAsset media2;
  media2.id = 102;
  media2.title = "Tang trống";
  artifact.media = {media1, media2};

  Artifact artifactCopy = artifact;
  artifactCopy.media[0].title = "Đã sửa trên bản sao";
  artifactCopy.media.pop_back();
  ASSERT_EQ(artifact.media.size(), 2u);
  EXPECT_EQ(artifact.media[0].title, "Mặt trống");

  Exhibition exhibition = makeReadyExhibition();
  ExhibitionItem extraItem;
  extraItem.artifactId = 11;
  extraItem.caption = "Chú thích 2";
  exhibition.items.push_back(extraItem);

  Exhibition exhibitionCopy = exhibition;
  exhibitionCopy.items.clear();
  EXPECT_EQ(exhibition.items.size(), 2u);

  TicketOrder order;
  order.code = "ORD001";
  order.items = {{"Người lớn", 2, 40000}, {"Trẻ em", 1, 20000}};
  TicketOrder orderCopy = order;
  orderCopy.items.push_back({"Sinh viên", 3, 25000});
  EXPECT_EQ(order.items.size(), 2u);
  EXPECT_EQ(order.guestCount(), 3);
  EXPECT_EQ(orderCopy.guestCount(), 6);
}

TEST(OopAggregation, InjectedInterfacesOutliveConsumers) {
  static_assert(std::is_abstract_v<PaymentGateway>);
  static_assert(std::is_abstract_v<EmailSender>);
  static_assert(std::is_abstract_v<ImageStorage>);

  FakePaymentGateway gateway;
  SpyEmailSender mailer;
  InMemoryImageStorage storage;
  std::string uploadedKey;

  {
    OrderPaymentNotifier notifier(gateway, mailer);
    TicketOrder order;
    order.code = "DCSV20261128";
    order.status = OrderStatus::Pending;
    order.visitDate = "2026-12-05";
    order.startTime = "08:00";
    order.endTime = "10:00";
    order.totalAmount = 80000;
    order.items = {{"Người lớn", 2, 40000}};

    const std::string paymentUrl =
        notifier.buildPaymentUrl(order, "127.0.0.1", 15);
    EXPECT_NE(paymentUrl.find("DCSV20261128"), std::string::npos);
    EXPECT_NE(paymentUrl.find("80000"), std::string::npos);

    VnpayParams validParams = {
        {"vnp_TxnRef", "DCSV20261128"},
        {"vnp_Amount", "8000000"},
        {"vnp_ResponseCode", "00"},
        {"vnp_TransactionStatus", "00"},
    };

    gateway.signatureValid = false;
    EXPECT_FALSE(notifier.verifyAndNotifyTicket(
        validParams, order, "khach@example.com", "Nguyễn An",
        "http://localhost:5180/#/ve-cua-toi"));
    EXPECT_EQ(order.status, OrderStatus::Pending);
    EXPECT_TRUE(mailer.sentMails.empty());

    gateway.signatureValid = true;
    VnpayParams wrongAmount = validParams;
    wrongAmount["vnp_Amount"] = "1000";
    EXPECT_FALSE(notifier.verifyAndNotifyTicket(
        wrongAmount, order, "khach@example.com", "Nguyễn An",
        "http://localhost:5180/#/ve-cua-toi"));

    EXPECT_TRUE(notifier.verifyAndNotifyTicket(
        validParams, order, "khach@example.com", "Nguyễn An",
        "http://localhost:5180/#/ve-cua-toi"));
    EXPECT_EQ(order.status, OrderStatus::Paid);

    ScopedImageConsumer consumer(storage);
    uploadedKey = consumer.upload("PNGDATA");
  }

  // Khi notifier và consumer đã bị hủy ở cuối block, các phụ thuộc được tiêm
  // vẫn sống độc lập trên stack và giữ nguyên trạng thái đã ghi.
  EXPECT_EQ(gateway.createdOrderCodes,
            (std::vector<std::string>{"DCSV20261128"}));
  EXPECT_EQ(gateway.verifyCalls, 3);
  ASSERT_EQ(mailer.sentMails.size(), 1u);
  EXPECT_EQ(mailer.sentMails[0].toAddress, "khach@example.com");
  ASSERT_EQ(mailer.sentMails[0].images.size(), 1u);
  EXPECT_EQ(mailer.sentMails[0].images[0].contentId, "qr");

  EXPECT_EQ(storage.blobs.size(), 1u);
  EXPECT_EQ(storage.blobs[uploadedKey], "PNGDATA");
  storage.erase(uploadedKey);
  EXPECT_TRUE(storage.blobs.empty());
}

}  // namespace dcsv
