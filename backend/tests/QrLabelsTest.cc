#include <gtest/gtest.h>

#include "models/Portal.h"

using namespace dcsv;

TEST(QrLabels, EscapesNamesAndEmbedsOneQrPerArtifact) {  // FR47
  Artifact artifact;
  artifact.code = "DCSV-KN-0002";
  artifact.name = "Trống <Ngọc Lũ>";
  const std::string html =
      qrLabelsHtml({artifact, artifact}, "https://example.test");
  EXPECT_NE(html.find("Trống &lt;Ngọc Lũ&gt;"), std::string::npos);
  EXPECT_EQ(html.find("<Ngọc Lũ>"), std::string::npos);
  const auto first = html.find("data:image/png;base64,");
  ASSERT_NE(first, std::string::npos);
  EXPECT_NE(html.find("data:image/png;base64,", first + 1), std::string::npos);
}
