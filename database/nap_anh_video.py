#!/usr/bin/env python3
"""Nạp ảnh và video của bộ dữ liệu hiện vật (04 và 06_seed_hien_vat*.sql) vào hệ thống qua API.

Làm đúng như người dùng thật: Chuyên viên sưu tập tải ảnh, đặt Công khai kèm nguồn và giấy phép
(NFR13), gắn video YouTube; thêm tài nguyên đưa hiện vật về Nháp (FR11) nên Biên tập viên phụ
trách gửi duyệt lại và Quản lý duyệt. Hiện vật đã có ảnh hoặc video thì bỏ qua, nên chạy lại
nhiều lần vẫn an toàn.

Chạy (backend phải đang chạy):
  python3 database/nap_anh_video.py http://localhost:8110
Tài khoản mặc định là tài khoản thử trong 03_seed.sql; đổi bằng biến môi trường CV_EMAIL,
BTV_EMAIL, QL_EMAIL. Mật khẩu lấy từ DCSV_PASSWORD (dùng chung) hoặc hỏi khi chạy.
"""
import getpass
import json
import mimetypes
import os
import sys
import urllib.error
import urllib.parse
import urllib.request
import uuid

HERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "anh-hien-vat")
ZONE_COVER_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "anh-bia-khu")


ZONE_COVERS = {
    "KN": "KN.jpg",
    "GT": "GT.jpg",
    "RB": "RB.jpg",
    "VN": "VN.jpg",
    "HT": "HT.jpg",
}

EXHIBITION_COVERS = {
    "Trống đồng – Tiếng vọng Đông Sơn": "DCSV-KN-0004-1.jpg",
    "Báu vật cung đình Nguyễn": "DCSV-HT-0002-1.jpg",
    "Ký ức trên đá – Văn bia qua các triều đại": "DCSV-VN-0001-1.jpg",
    "Dấu ấn Phật giáo": "DCSV-VN-0005-1.jpg",
}


def call(base, method, path, token=None, body=None, files=None, field="files", base_dir=HERE):
    headers = {"Authorization": f"Bearer {token}"} if token else {}
    data = None
    if files is not None:
        boundary = uuid.uuid4().hex
        parts = []
        for name in files:
            ctype = mimetypes.guess_type(name)[0] or "application/octet-stream"
            parts.append(f'--{boundary}\r\nContent-Disposition: form-data; name="{field}"; '
                         f'filename="{name}"\r\nContent-Type: {ctype}\r\n\r\n'.encode())
            parts.append(open(os.path.join(base_dir, name), "rb").read() + b"\r\n")
        parts.append(f"--{boundary}--\r\n".encode())
        data = b"".join(parts)
        headers["Content-Type"] = f"multipart/form-data; boundary={boundary}"
    elif body is not None:
        data = json.dumps(body).encode()
        headers["Content-Type"] = "application/json"
    req = urllib.request.Request(base + "/api/v1" + path, data=data, method=method, headers=headers)
    try:
        with urllib.request.urlopen(req, timeout=120) as r:
            raw = r.read()
            return json.loads(raw) if raw else {}
    except urllib.error.HTTPError as e:
        sys.exit(f"{method} {path} lỗi {e.code}: {e.read().decode(errors='replace')}")


def login(base, email, password):
    return call(base, "POST", "/auth/login", body={"email": email, "password": password})["token"]


def main(base, force_zone_covers=False):
    images = json.load(open(os.path.join(HERE, "anh.json"), encoding="utf-8"))
    video_path = os.path.join(HERE, "video.json")
    videos = json.load(open(video_path, encoding="utf-8")) if os.path.exists(video_path) else []
    codes = sorted({e["code"] for e in images} | {v["code"] for v in videos})

    password = os.environ.get("DCSV_PASSWORD") or getpass.getpass("Mật khẩu tài khoản: ")
    cv = login(base, os.environ.get("CV_EMAIL", "chuyenvien@gmail.com"), password)
    btv = login(base, os.environ.get("BTV_EMAIL", "bientap@gmail.com"), password)
    ql = login(base, os.environ.get("QL_EMAIL", "quanli@gmail.com"), password)

    done = skipped = 0
    for code in codes:
        found = call(base, "GET", "/artifacts?q=" + urllib.parse.quote(code), cv)["items"]
        artifact = next((a for a in found if a["code"] == code), None)
        if artifact is None:
            print(f"BỎ {code}: không có hiện vật này")
            continue
        aid = artifact["id"]
        if call(base, "GET", f"/artifacts/{aid}", cv)["media"]:
            skipped += 1
            continue
        mine = [e for e in images if e["code"] == code]
        if mine:
            uploaded = call(base, "POST", f"/artifacts/{aid}/media", cv,
                            files=[e["file"] for e in mine])["items"]
            for media, e in zip(uploaded, mine):
                call(base, "PUT", f"/media/{media['id']}", cv, body={
                    "title": e["title"], "source": e["source"], "license": e["license"],
                    "visibility": "PUBLIC"})
            # Không đánh dấu "cover" thì ảnh tải lên đầu tiên là ảnh đại diện.
            cover = next((m["id"] for m, e in zip(uploaded, mine) if e.get("cover")), None)
            if cover:
                call(base, "PUT", f"/artifacts/{aid}/media-order", cv,
                     body={"ids": [m["id"] for m in uploaded], "coverId": cover})
        for v in (v for v in videos if v["code"] == code):
            media = call(base, "POST", f"/artifacts/{aid}/videos", cv,
                         body={"url": f"https://www.youtube.com/watch?v={v['youtube_id']}",
                               "title": v["title"]})
            call(base, "PUT", f"/media/{media['id']}", cv, body={
                "title": v["title"], "source": f"Kênh YouTube {v['channel']}",
                "license": "Nhúng từ YouTube theo điều khoản của YouTube", "visibility": "PUBLIC"})
        # Thêm tài nguyên đưa hiện vật về Nháp (FR11): duyệt lại để hiện trên cổng công khai.
        call(base, "POST", f"/contents/artifact/{aid}/submit", btv)
        call(base, "POST", f"/contents/artifact/{aid}/approve", ql)
        done += 1
        print(f"{code}: {len(mine)} ảnh, {sum(v['code'] == code for v in videos)} video")
    print(f"Xong hiện vật: nạp {done} hiện vật, bỏ qua {skipped} hiện vật đã có tài nguyên.")

    zone_done = 0
    for zone in call(base, "GET", "/zones", cv)["items"]:
        cover = ZONE_COVERS.get(zone["code"])
        if cover and (force_zone_covers or not zone.get("hasCover")):
            call(base, "PUT", f"/zones/{zone['id']}/cover", cv, files=[cover], field="file", base_dir=ZONE_COVER_DIR)
            zone_done += 1
            print(f"Ảnh bìa khu {zone['code']}: {cover}")
    print(f"Xong ảnh bìa khu trưng bày: nạp {zone_done} khu.")

    ex_done = 0
    for ex in call(base, "GET", "/exhibitions", btv)["items"]:
        cover = EXHIBITION_COVERS.get(ex["title"])
        if not cover or ex.get("hasCover"):
            continue
        eid = ex["id"]
        was_published = ex.get("status") == "PUBLISHED"
        if was_published:
            call(base, "POST", f"/contents/exhibition/{eid}/unpublish", ql)
        call(base, "PUT", f"/exhibitions/{eid}/cover", btv, files=[cover], field="file")
        if was_published:
            call(base, "POST", f"/contents/exhibition/{eid}/submit", btv)
            call(base, "POST", f"/contents/exhibition/{eid}/approve", ql)
        ex_done += 1
        print(f"Ảnh bìa triển lãm #{eid}: {cover}")
    print(f"Xong ảnh bìa triển lãm: nạp {ex_done} triển lãm.")


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if a != "--force-zone-covers"]
    force = "--force-zone-covers" in sys.argv[1:]
    main(args[0].rstrip("/") if args else "http://localhost:8080", force_zone_covers=force)
