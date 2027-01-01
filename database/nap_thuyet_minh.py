#!/usr/bin/env python3
"""Nạp các file thuyết minh trong database/thuyet-minh/ (tạo bằng tao_thuyet_minh.py) qua API (US25).

Làm như người dùng thật, giống nap_anh_video.py: Chuyên viên tải file, đặt Công khai kèm nguồn và
giấy phép; hiện vật về Nháp nên Biên tập viên gửi duyệt lại và Quản lý duyệt. Hiện vật đã có thuyết
minh Công khai thì bỏ qua, nên chạy lại nhiều lần vẫn an toàn. Chạy sau nap_anh_video.py:
  python3 database/nap_thuyet_minh.py http://localhost:8080
Tài khoản và mật khẩu lấy từ biến môi trường như nap_anh_video.py.
"""
import getpass
import glob
import os
import sys
import urllib.parse

from nap_anh_video import call, login

FOLDER = os.path.join(os.path.dirname(os.path.abspath(__file__)), "thuyet-minh")


def main(base):
    password = os.environ.get("DCSV_PASSWORD") or getpass.getpass("Mật khẩu tài khoản: ")
    cv = login(base, os.environ.get("CV_EMAIL", "chuyenvien@gmail.com"), password)
    btv = login(base, os.environ.get("BTV_EMAIL", "bientap@gmail.com"), password)
    ql = login(base, os.environ.get("QL_EMAIL", "quanli@gmail.com"), password)
    done = skipped = 0
    for path in sorted(glob.glob(os.path.join(FOLDER, "*.mp3"))):
        name = os.path.basename(path)
        code = name.removesuffix(".mp3")
        found = call(base, "GET", "/artifacts?q=" + urllib.parse.quote(code), cv)["items"]
        artifact = next((a for a in found if a["code"] == code), None)
        # Hiện vật đang Nháp hoặc Chờ duyệt là việc dở của người khác, không tự gửi duyệt thay.
        if artifact is None or artifact["status"] != "PUBLISHED":
            print(f"BỎ {code}: chưa có hoặc chưa xuất bản")
            continue
        aid = artifact["id"]
        media = call(base, "GET", f"/artifacts/{aid}", cv)["media"]
        if any(m["type"] == "AUDIO" and m["visibility"] == "PUBLIC" for m in media):
            skipped += 1
            continue
        audio = call(base, "POST", f"/artifacts/{aid}/narration", cv, files=[name],
                     field="file", base_dir=FOLDER)
        call(base, "PUT", f"/media/{audio['id']}", cv, body={
            "title": "Thuyết minh", "source": "Giọng đọc AI, tạo bằng VieNeu-TTS v3 Turbo",
            "license": "Apache 2.0", "visibility": "PUBLIC"})
        call(base, "POST", f"/contents/artifact/{aid}/submit", btv)
        call(base, "POST", f"/contents/artifact/{aid}/approve", ql)
        done += 1
        print(f"{code}: đã nạp thuyết minh")
    print(f"Xong thuyết minh: nạp {done}, bỏ qua {skipped} hiện vật đã có.")


if __name__ == "__main__":
    main(sys.argv[1].rstrip("/") if len(sys.argv) > 1 else "http://localhost:8080")
