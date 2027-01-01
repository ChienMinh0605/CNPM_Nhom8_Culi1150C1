#include "repositories/AssistantRepository.h"

#include "repositories/VnTime.h"

namespace dcsv {

drogon::Task<std::string> AssistantRepository::insert(
    drogon::orm::DbClientPtr db, std::string question, std::string answer,
    bool unanswered) {
  const auto rows = co_await db->execSqlCoro(
      "WITH old AS (DELETE FROM assistant_questions "
      "WHERE asked_at < now() - make_interval(days => " +
          std::to_string(KEEP_DAYS) +
          ")) INSERT INTO assistant_questions (question, answer, unanswered) "
          "VALUES ($1, $2, $3) RETURNING id::text",
      question, answer, unanswered);
  co_return rows[0]["id"].as<std::string>();
}

drogon::Task<bool> AssistantRepository::setHelpful(drogon::orm::DbClientPtr db,
                                                   std::string id,
                                                   bool helpful) {
  // So dạng chữ: id sai dạng thì không khớp dòng nào, không làm PostgreSQL báo lỗi.
  const auto result = co_await db->execSqlCoro(
      "UPDATE assistant_questions SET helpful = $2 WHERE id::text = $1", id,
      helpful);
  co_return result.affectedRows() > 0;
}

drogon::Task<std::vector<AssistantQuestion>> AssistantRepository::findRecent(
    drogon::orm::DbClientPtr db, std::string filter) {
  const auto rows = co_await db->execSqlCoro(
      "SELECT id::text, " + vnTime("asked_at") +
          " AS asked_at, question, answer, unanswered, helpful "
          "FROM assistant_questions q WHERE $1::text = '' "
          "OR ($1::text = 'unanswered' AND unanswered) "
          "OR ($1::text = 'unhelpful' AND helpful IS FALSE) "
          "ORDER BY q.asked_at DESC LIMIT 200",
      filter);
  std::vector<AssistantQuestion> items;
  for (const auto &row : rows) {
    AssistantQuestion item;
    item.id = row["id"].as<std::string>();
    item.askedAt = row["asked_at"].as<std::string>();
    item.question = row["question"].as<std::string>();
    item.answer = row["answer"].as<std::string>();
    item.unanswered = row["unanswered"].as<bool>();
    if (!row["helpful"].isNull()) item.helpful = row["helpful"].as<bool>();
    items.push_back(std::move(item));
  }
  co_return items;
}

}  // namespace dcsv
