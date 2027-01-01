#pragma once

#include <drogon/HttpController.h>
#include <drogon/utils/coroutine.h>

// US06 – Quản lý ảnh và tài nguyên số (FR13–FR15, NFR13); US25 – gắn bản
// thuyết minh giọng nói (FR49). Chỉ Chuyên viên sưu
// tập sửa. File ảnh: Quản lý, Chuyên viên xem mọi ảnh; Biên tập viên chỉ ảnh
// Công khai.
class MediaController : public drogon::HttpController<MediaController> {
 public:
  METHOD_LIST_BEGIN
  ADD_METHOD_TO(MediaController::upload, "/api/v1/artifacts/{1}/media",
                drogon::Post, "dcsv::CuratorOnly");
  ADD_METHOD_TO(MediaController::addVideo, "/api/v1/artifacts/{1}/videos",
                drogon::Post, "dcsv::CuratorOnly");
  ADD_METHOD_TO(MediaController::setNarration,
                "/api/v1/artifacts/{1}/narration", drogon::Post,
                "dcsv::CuratorOnly");
  ADD_METHOD_TO(MediaController::reorder, "/api/v1/artifacts/{1}/media-order",
                drogon::Put, "dcsv::CuratorOnly");
  ADD_METHOD_TO(MediaController::update, "/api/v1/media/{1}", drogon::Put,
                "dcsv::CuratorOnly");
  ADD_METHOD_TO(MediaController::remove, "/api/v1/media/{1}", drogon::Delete,
                "dcsv::CuratorOnly");
  ADD_METHOD_TO(MediaController::file, "/api/v1/media/{1}/file", drogon::Get,
                "dcsv::ContentStaff");
  METHOD_LIST_END

  drogon::Task<drogon::HttpResponsePtr> upload(drogon::HttpRequestPtr req,
                                               long artifactId);
  drogon::Task<drogon::HttpResponsePtr> addVideo(drogon::HttpRequestPtr req,
                                                 long artifactId);
  drogon::Task<drogon::HttpResponsePtr> setNarration(drogon::HttpRequestPtr req,
                                                     long artifactId);
  drogon::Task<drogon::HttpResponsePtr> reorder(drogon::HttpRequestPtr req,
                                                long artifactId);
  drogon::Task<drogon::HttpResponsePtr> update(drogon::HttpRequestPtr req,
                                               long id);
  drogon::Task<drogon::HttpResponsePtr> remove(drogon::HttpRequestPtr req,
                                               long id);
  drogon::Task<drogon::HttpResponsePtr> file(drogon::HttpRequestPtr req,
                                             long id);
};
