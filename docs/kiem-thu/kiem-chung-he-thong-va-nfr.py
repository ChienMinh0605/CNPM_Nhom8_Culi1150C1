#!/usr/bin/env python3
"""Kiểm chứng hệ thống & Yêu cầu phi chức năng (NFR) cho DCSV Digital CMS.

Chỉ sử dụng thư viện chuẩn Python 3 (zero third-party dependencies).
Kiểm tra trực tiếp các endpoint thực tế của backend C++20/Drogon đang chạy:
  1. /api/health, /api/health/db và độ trễ NFR01 (< 3s cổng công khai, < 2s tra cứu).
  2. NFR03 RBAC: 401 khi thiếu JWT, 403 khi sai vai trò theo Ma trận phân quyền v1.0.
  3. NFR04 Bảo mật dữ liệu nội bộ: ẩn conservationStatus, storageLocation,
     expertDescription, ảnh INTERNAL và hồ sơ DRAFT khỏi cổng công khai & BTV.
  4. E02 & E03: Sinh mã hiện vật (FR10), từ chối submit thiếu bài (FR19),
     chuyển trạng thái sai (409 INVALID_STATE), tìm kiếm không dấu unaccent (FR31).
  5. FR36 Ràng buộc khung giờ không chồng nhau (EXCLUDE USING gist -> 409).
  6. NFR06 VNPay IPN & Return: từ chối chữ ký giả (RspCode == "97", 400);
     nếu truyền --vnpay-secret, kiểm chứng sai số tiền ("04"), xác nhận IPN ("00"),
     idempotency ("02"), và FR44/FR45 soát vé QR 1 lần (Hợp lệ -> Đã sử dụng).
  7. NFR07 Stress test đồng thời (20 luồng ThreadPoolExecutor) chống bán quá chỗ.
  8. FR47/FR48 Dòng thời gian; FR49/FR50 thuyết minh giọng nói (tải lên, duyệt, phát từng đoạn);
     FR51/FR54 trợ lý hỏi đáp và đánh giá câu trả lời.

Ví dụ chạy:
  python3 docs/kiem-thu/kiem-chung-he-thong-va-nfr.py --base-url http://localhost:8080
  python3 docs/kiem-thu/kiem-chung-he-thong-va-nfr.py --base-url http://localhost:8080 --vnpay-secret "<SECRET>" --threads 20
"""

from __future__ import annotations

import argparse
from concurrent.futures import ThreadPoolExecutor, as_completed
from datetime import datetime, timedelta, timezone
import hashlib
import hmac
import json
import os
import sys
import time
from typing import Any, Dict, List, Optional, Tuple
import urllib.error
import urllib.request
import uuid

# Ảnh PNG 1x1 byte hợp lệ (khớp magic bytes PNG trong MediaRules.cc).
TINY_PNG = (
    b"\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR\x00\x00\x00\x01\x00\x00\x00\x01"
    b"\x08\x06\x00\x00\x00\x1f\x15c4\x00\x00\x00\rIDATx\x9cc````\x00\x00"
    b"\x00\x05\x00\x01\xa5\xf6E@\x00\x00\x00\x00IEND\xaeB`\x82"
)

VN_TZ = timezone(timedelta(hours=7))


class VerificationSuite:
    def __init__(self, base_url: str, timeout: float) -> None:
        self.base_url = base_url.rstrip("/")
        self.timeout = timeout
        self.passed = 0
        self.failed = 0
        self.skipped = 0

    def record(self, name: str, ok: bool, detail: str = "") -> bool:
        tag = "PASS" if ok else "FAIL"
        suffix = f" — {detail}" if detail else ""
        print(f"[{tag}] {name}{suffix}")
        if ok:
            self.passed += 1
        else:
            self.failed += 1
        return ok

    def skip(self, name: str, reason: str) -> None:
        print(f"[SKIP] {name} — {reason}")
        self.skipped += 1

    def request(
        self,
        method: str,
        path: str,
        token: Optional[str] = None,
        json_body: Any = None,
        multipart_files: Optional[List[Tuple[str, str, bytes, str]]] = None,
    ) -> Tuple[int, Any, float]:
        url = f"{self.base_url}{path}"
        headers: Dict[str, str] = {}
        data: Optional[bytes] = None
        if token:
            headers["Authorization"] = f"Bearer {token}"
        if multipart_files is not None:
            boundary = f"----dcsvqa{uuid.uuid4().hex}"
            chunks: List[bytes] = []
            for field, filename, content, ctype in multipart_files:
                chunks.append(
                    (
                        f"--{boundary}\r\n"
                        f'Content-Disposition: form-data; name="{field}"; '
                        f'filename="{filename}"\r\n'
                        f"Content-Type: {ctype}\r\n\r\n"
                    ).encode("utf-8")
                )
                chunks.append(content)
                chunks.append(b"\r\n")
            chunks.append(f"--{boundary}--\r\n".encode("utf-8"))
            data = b"".join(chunks)
            headers["Content-Type"] = f"multipart/form-data; boundary={boundary}"
        elif json_body is not None:
            data = json.dumps(json_body).encode("utf-8")
            headers["Content-Type"] = "application/json"

        req = urllib.request.Request(url, data=data, method=method, headers=headers)
        t0 = time.perf_counter()
        try:
            with urllib.request.urlopen(req, timeout=self.timeout) as resp:
                elapsed = time.perf_counter() - t0
                raw = resp.read()
                ctype = resp.headers.get("Content-Type", "")
                parsed = _parse_payload(raw, ctype)
                return resp.status, parsed, elapsed
        except urllib.error.HTTPError as err:
            elapsed = time.perf_counter() - t0
            raw = err.read()
            ctype = err.headers.get("Content-Type", "") if err.headers else ""
            parsed = _parse_payload(raw, ctype)
            return err.code, parsed, elapsed


def _parse_payload(raw: bytes, content_type: str) -> Any:
    if not raw:
        return None
    if "application/json" in content_type or raw.lstrip().startswith((b"{", b"[")):
        try:
            return json.loads(raw.decode("utf-8"))
        except Exception:
            return raw.decode("utf-8", errors="replace")
    return raw


def vnpay_encode(text: str) -> str:
    """URL-encode khớp 100% hàm urlEncode() trong VnpaySignature.cc."""
    out: List[str] = []
    for byte in text.encode("utf-8"):
        ch = chr(byte)
        if ("0" <= ch <= "9") or ("A" <= ch <= "Z") or ("a" <= ch <= "z") or ch in "-_.":
            out.append(ch)
        elif ch == " ":
            out.append("+")
        else:
            out.append(f"%{byte:02X}")
    return "".join(out)


def vnpay_query(params: Dict[str, str]) -> str:
    pairs = []
    for key in sorted(params.keys()):
        val = params[key]
        if not val:
            continue
        pairs.append(f"{vnpay_encode(key)}={vnpay_encode(val)}")
    return "&".join(pairs)


def vnpay_sign(params: Dict[str, str], secret: str) -> str:
    query = vnpay_query(params)
    return hmac.new(
        secret.encode("utf-8"), query.encode("utf-8"), hashlib.sha512
    ).hexdigest()


def login(suite: VerificationSuite, email: str, password: str) -> str:
    status, body, _ = suite.request(
        "POST", "/api/v1/auth/login", json_body={"email": email, "password": password}
    )
    if status != 200 or not isinstance(body, dict) or "token" not in body:
        raise RuntimeError(f"Đăng nhập thất bại cho {email}: HTTP {status} {body}")
    return str(body["token"])


def check_health_and_nfr01(suite: VerificationSuite) -> None:
    print("\n=== 1. Health & NFR01 Hiệu năng phản hồi ===")
    st, body, dt = suite.request("GET", "/api/health")
    suite.record(
        "Health endpoint (/api/health)",
        st == 200 and isinstance(body, dict) and body.get("status") == "ok",
        f"HTTP {st}, {dt:.3f}s",
    )

    st, body, dt = suite.request("GET", "/api/health/db")
    suite.record(
        "Database health (/api/health/db)",
        st == 200 and isinstance(body, dict) and body.get("database") == "ok",
        f"HTTP {st}, {dt:.3f}s",
    )

    for label, path, limit in [
        ("NFR01 Trang chủ (/api/v1/public/home)", "/api/v1/public/home", 3.0),
        ("NFR01 Thông tin tham quan (/api/v1/public/visit-info)", "/api/v1/public/visit-info", 3.0),
        ("NFR01 Danh sách khu (/api/v1/public/zones)", "/api/v1/public/zones", 3.0),
        ("NFR01 Triển lãm công khai (/api/v1/public/exhibitions)", "/api/v1/public/exhibitions", 3.0),
        ("NFR01+FR31 Tìm kiếm không dấu (?q=ngoc%20lu)", "/api/v1/public/artifacts?q=ngoc%20lu", 2.0),
    ]:
        st, body, dt = suite.request("GET", path)
        ok = st == 200 and dt < limit
        extra = ""
        if path.startswith("/api/v1/public/artifacts"):
            items = body.get("items", []) if isinstance(body, dict) else []
            has_ngoc_lu = any(a.get("code") == "DCSV-KN-0002" for a in items)
            ok = ok and has_ngoc_lu
            extra = f", found_DCSV-KN-0002={has_ngoc_lu}"
        suite.record(label, ok, f"HTTP {st}, {dt:.3f}s (ngưỡng < {limit:.1f}s){extra}")


def check_rbac_nfr03(
    suite: VerificationSuite, tokens: Dict[str, str], password: str
) -> None:
    print("\n=== 2. Bảo mật xác thực & NFR03 Phân quyền RBAC (401 / 403) ===")

    # Đăng nhập sai mật khẩu -> 401
    st, body, _ = suite.request(
        "POST",
        "/api/v1/auth/login",
        json_body={"email": "quantri@gmail.com", "password": password + "_sai"},
    )
    suite.record(
        "FR01 Từ chối sai mật khẩu (401)",
        st == 401 and isinstance(body, dict) and body.get("error", {}).get("code") == "INVALID_CREDENTIALS",
        f"HTTP {st}",
    )

    # Thiếu JWT -> 401
    unauth_routes = [
        ("GET", "/api/v1/auth/me", None),
        ("GET", "/api/v1/accounts", None),
        ("GET", "/api/v1/artifacts", None),
        ("GET", "/api/v1/contents/pending", None),
        ("GET", "/api/v1/orders/mine", None),
        ("POST", "/api/v1/check-in", {"code": "TEST123"}),
        ("GET", "/api/v1/reports/revenue?from=2026-11-01&to=2026-11-02", None),
    ]
    for method, path, payload in unauth_routes:
        st, _, _ = suite.request(method, path, json_body=payload)
        suite.record(f"401 thiếu JWT: {method} {path.split('?')[0]}", st == 401, f"HTTP {st}")

    # Sai vai trò -> 403 theo Ma trận phân quyền v1.0
    forbidden_cases = [
        ("MEMBER", "GET", "/api/v1/accounts", None),
        ("MEMBER", "GET", "/api/v1/artifacts", None),
        ("MEMBER", "GET", "/api/v1/contents/pending", None),
        ("MEMBER", "GET", "/api/v1/ticket-types", None),
        ("MEMBER", "POST", "/api/v1/check-in", {"code": "TEST123"}),
        ("MEMBER", "GET", "/api/v1/reports/revenue?from=2026-11-01&to=2026-11-02", None),
        ("EDITOR", "POST", "/api/v1/artifacts", {"zoneId": 1, "name": "X", "dating": "Y", "material": "Z"}),
        ("EDITOR", "POST", "/api/v1/contents/artifact/1/approve", None),
        ("CURATOR", "POST", "/api/v1/orders", {"visitDate": "2026-12-01", "timeSlotId": 1, "items": [{"ticketTypeId": 1, "quantity": 1}]}),
        ("MANAGER", "PUT", "/api/v1/artifacts/1/public-description", {"summary": "a", "publicDescription": "b"}),
        ("ADMIN", "GET", "/api/v1/artifacts", None),
        ("TICKET_STAFF", "GET", "/api/v1/reports/revenue?from=2026-11-01&to=2026-11-02", None),
    ]
    for role, method, path, payload in forbidden_cases:
        st, _, _ = suite.request(method, path, token=tokens[role], json_body=payload)
        suite.record(f"NFR03 403 {role} -> {method} {path.split('?')[0]}", st == 403, f"HTTP {st}")


def check_nfr04_and_content_workflow(
    suite: VerificationSuite, tokens: Dict[str, str]
) -> None:
    print("\n=== 3. NFR04 Bảo mật dữ liệu nội bộ & Quy trình E02/E03 ===")

    # Lấy zoneId đầu tiên từ danh sách khu
    st, zones_body, _ = suite.request("GET", "/api/v1/zones", token=tokens["CURATOR"])
    zones = zones_body.get("items", []) if isinstance(zones_body, dict) else []
    if st != 200 or not zones:
        suite.record("Lấy danh sách khu trưng bày (E02)", False, f"HTTP {st}")
        return
    zone_id = zones[0]["id"]

    # Kiểm tra công khai hiện vật đã xuất bản DCSV-KN-0002 không lộ trường nội bộ
    st, pub_art, _ = suite.request("GET", "/api/v1/public/artifacts/DCSV-KN-0002")
    forbidden_pub_keys = {
        "conservationStatus",
        "storageLocation",
        "expertDescription",
        "editorId",
        "editorName",
        "rejectReason",
        "status",
    }
    leaked_pub = (
        sorted(forbidden_pub_keys & set(pub_art.keys()))
        if isinstance(pub_art, dict)
        else ["NOT_DICT"]
    )
    suite.record(
        "NFR04+FR32 Chi tiết công khai DCSV-KN-0002 không rò trường nội bộ",
        st == 200 and not leaked_pub,
        f"HTTP {st}, leaked={leaked_pub}",
    )

    # Tạo hồ sơ hiện vật DRAFT tạm để kiểm chứng cô lập dữ liệu & chuyển trạng thái
    tag = uuid.uuid4().hex[:8]
    draft_id: Optional[int] = None
    try:
        st, created, _ = suite.request(
            "POST",
            "/api/v1/artifacts",
            token=tokens["CURATOR"],
            json_body={
                "zoneId": zone_id,
                "name": f"Hien vat kiem thu QA {tag}",
                "dating": "Thế kỷ 19",
                "material": "Đồng",
                "conservationStatus": f"INTERNAL_STATUS_{tag}",
                "storageLocation": f"SECRET_VAULT_{tag}",
                "expertDescription": f"SECRET_EXPERT_{tag}",
            },
        )
        ok_create = (
            st == 201
            and isinstance(created, dict)
            and created.get("status") == "DRAFT"
            and str(created.get("code", "")).startswith("DCSV-")
        )
        suite.record("FR09+FR10 Tạo hồ sơ DRAFT & tự sinh mã DCSV-*", ok_create, f"HTTP {st}, code={created.get('code') if isinstance(created, dict) else None}")
        if not ok_create:
            return
        draft_id = int(created["id"])
        draft_code = str(created["code"])

        # Upload ảnh PNG hợp lệ -> mặc định INTERNAL
        st_up, up_body, _ = suite.request(
            "POST",
            f"/api/v1/artifacts/{draft_id}/media",
            token=tokens["CURATOR"],
            multipart_files=[("files", "qa-internal.png", TINY_PNG, "image/png")],
        )
        media_items = up_body.get("items", []) if isinstance(up_body, dict) else []
        ok_up = (
            st_up == 201
            and len(media_items) == 1
            and media_items[0].get("visibility") == "INTERNAL"
        )
        suite.record("FR13+FR15 Upload PNG magic bytes -> mặc định INTERNAL", ok_up, f"HTTP {st_up}")
        media_id = int(media_items[0]["id"]) if media_items else None

        # Công khai không được thấy hồ sơ DRAFT hoặc ảnh INTERNAL
        st_pub_d, _, _ = suite.request("GET", f"/api/v1/public/artifacts/{draft_code}")
        suite.record("NFR04 Hồ sơ DRAFT trả 404 trên cổng công khai", st_pub_d == 404, f"HTTP {st_pub_d}")

        st_pub_q, pub_q_body, _ = suite.request("GET", f"/api/v1/public/artifacts?q={tag}")
        total_q = pub_q_body.get("total", -1) if isinstance(pub_q_body, dict) else -1
        suite.record("NFR04+FR31 Tìm kiếm công khai không trả hồ sơ DRAFT", st_pub_q == 200 and total_q == 0, f"HTTP {st_pub_q}, total={total_q}")

        if media_id is not None:
            st_pm, _, _ = suite.request("GET", f"/api/v1/public/media/{media_id}/file")
            suite.record("NFR04 Ảnh INTERNAL trả 404 trên cổng công khai", st_pm == 404, f"HTTP {st_pm}")

            st_em, _, _ = suite.request("GET", f"/api/v1/media/{media_id}/file", token=tokens["EDITOR"])
            suite.record("NFR04 Ảnh INTERNAL trả 403 đối với Biên tập viên", st_em == 403, f"HTTP {st_em}")

            st_cm, _, _ = suite.request("GET", f"/api/v1/media/{media_id}/file", token=tokens["CURATOR"])
            suite.record("Ảnh INTERNAL xem được bởi Chuyên viên sưu tập", st_cm == 200, f"HTTP {st_cm}")

        # BTV xem chi tiết hồ sơ không được thấy conservationStatus, storageLocation và ảnh INTERNAL
        st_ed, ed_detail, _ = suite.request("GET", f"/api/v1/artifacts/{draft_id}", token=tokens["EDITOR"])
        ed_ok = (
            st_ed == 200
            and isinstance(ed_detail, dict)
            and "conservationStatus" not in ed_detail
            and "storageLocation" not in ed_detail
            and len(ed_detail.get("media", [])) == 0
        )
        suite.record("NFR04+FR18 Biên tập viên bị ẩn trường nội bộ & ảnh INTERNAL", ed_ok, f"HTTP {st_ed}")

        # QL được xem chi tiết ở dạng chỉ đọc (bao gồm trường nội bộ) theo Ma trận phân quyền v1.0
        st_mg, mg_detail, _ = suite.request("GET", f"/api/v1/artifacts/{draft_id}", token=tokens["MANAGER"])
        mg_ok = (
            st_mg == 200
            and isinstance(mg_detail, dict)
            and mg_detail.get("storageLocation") == f"SECRET_VAULT_{tag}"
        )
        suite.record("Ma trận v1.0 Quản lý xem được thông tin nội bộ khi thẩm định", mg_ok, f"HTTP {st_mg}")

        # Chuyển trạng thái sai trên DRAFT: QL approve -> 409 INVALID_STATE; BTV submit khi thiếu bài -> 400 INCOMPLETE
        st_app, app_body, _ = suite.request(
            "POST", f"/api/v1/contents/artifact/{draft_id}/approve", token=tokens["MANAGER"]
        )
        suite.record(
            "SM01 Negative: Duyệt trực tiếp bài DRAFT -> 409 INVALID_STATE",
            st_app == 409 and isinstance(app_body, dict) and app_body.get("error", {}).get("code") == "INVALID_STATE",
            f"HTTP {st_app}",
        )

        st_sub, sub_body, _ = suite.request(
            "POST", f"/api/v1/contents/artifact/{draft_id}/submit", token=tokens["EDITOR"]
        )
        suite.record(
            "FR19 Negative: Gửi duyệt thiếu bài & tóm tắt -> 400 INCOMPLETE",
            st_sub == 400 and isinstance(sub_body, dict) and sub_body.get("error", {}).get("code") == "INCOMPLETE",
            f"HTTP {st_sub}",
        )
    finally:
        if draft_id is not None:
            st_del, _, _ = suite.request("DELETE", f"/api/v1/artifacts/{draft_id}", token=tokens["CURATOR"])
            suite.record("FR11 Dọn dẹp xóa hồ sơ DRAFT tạm", st_del == 204, f"HTTP {st_del}")


def pick_or_create_test_slot(
    suite: VerificationSuite, manager_token: str
) -> Tuple[Optional[int], str, Optional[int]]:
    """Tìm hoặc tạo khung giờ thử nghiệm không chồng lấn; trả về (slot_id, visit_date, remaining)."""
    now_vn = datetime.now(VN_TZ)
    chosen_slot_id: Optional[int] = None

    # Thử tạo một khung giờ tách biệt có sức chứa nhỏ (5 chỗ) ở cuối ngày hoặc đầu ngày để stress test chính xác
    candidate_windows = [
        ("23:40", "23:55"),
        ("23:20", "23:35"),
        ("22:30", "22:45"),
        ("05:00", "05:15"),
    ]
    for start_t, end_t in candidate_windows:
        st_new, new_slot, _ = suite.request(
            "POST",
            "/api/v1/time-slots",
            token=manager_token,
            json_body={"startTime": start_t, "endTime": end_t, "capacity": 5},
        )
        if st_new == 201 and isinstance(new_slot, dict) and "id" in new_slot:
            chosen_slot_id = int(new_slot["id"])
            break

    # Tìm ngày mở cửa (ưu tiên hôm nay nếu khung giờ chưa qua, sau đó today+1..today+25)
    for offset in range(0, 26):
        day_str = (now_vn + timedelta(days=offset)).strftime("%Y-%m-%d")
        st_av, av_body, _ = suite.request("GET", f"/api/v1/public/availability?date={day_str}")
        if st_av != 200 or not isinstance(av_body, dict) or av_body.get("closed"):
            continue
        slots = av_body.get("slots", [])
        if chosen_slot_id is not None:
            match = next((s for s in slots if int(s["id"]) == chosen_slot_id), None)
            if match and int(match["remaining"]) >= 1:
                return chosen_slot_id, day_str, int(match["remaining"])
        elif slots:
            best = max(slots, key=lambda s: int(s["remaining"]))
            if int(best["remaining"]) >= 1:
                return int(best["id"]), day_str, int(best["remaining"])

    return None, "", 0


def check_ticketing_nfr06_nfr07_fr44(
    suite: VerificationSuite,
    tokens: Dict[str, str],
    vnpay_secret: str,
    threads: int,
) -> None:
    print("\n=== 4. Bán vé, Khung giờ (FR36), VNPay IPN (NFR06), Stress Test (NFR07) & QR Check-in (FR44) ===")

    # Kiểm tra loại vé đang bán
    st_tt, tt_body, _ = suite.request("GET", "/api/v1/public/ticket-types")
    ticket_types = tt_body.get("items", []) if isinstance(tt_body, dict) else []
    if st_tt != 200 or not ticket_types:
        suite.record("FR34+FR35 Danh sách loại vé công khai", False, f"HTTP {st_tt}")
        return
    ticket_type_id = int(ticket_types[0]["id"])
    suite.record("FR34+FR35 Danh sách loại vé công khai", True, f"{len(ticket_types)} loại vé đang bán")

    slot_id, visit_date, remaining = pick_or_create_test_slot(
        suite, tokens["MANAGER"]
    )
    if slot_id is None:
        suite.record("FR36+FR38 Tìm/tạo khung giờ còn chỗ để kiểm thử đặt vé", False, "Không có khung giờ trống")
        return

    # Kiểm tra FR36 EXCLUDE USING gist (tạo khung giờ trùng đúng khoảng của slot vừa chọn)
    st_all, all_slots, _ = suite.request("GET", "/api/v1/time-slots", token=tokens["MANAGER"])
    slot_obj = next(
        (s for s in (all_slots.get("items", []) if isinstance(all_slots, dict) else []) if int(s["id"]) == slot_id),
        None,
    )
    if slot_obj:
        st_ov, ov_body, _ = suite.request(
            "POST",
            "/api/v1/time-slots",
            token=tokens["MANAGER"],
            json_body={
                "startTime": slot_obj["startTime"],
                "endTime": slot_obj["endTime"],
                "capacity": 10,
            },
        )
        suite.record(
            "FR36 Ràng buộc EXCLUDE USING gist chặn khung giờ chồng nhau (409)",
            st_ov == 409 and isinstance(ov_body, dict) and ov_body.get("error", {}).get("code") == "TIME_SLOT_OVERLAP",
            f"HTTP {st_ov}",
        )

    # NFR06: IPN & Return chữ ký giả phải bị từ chối
    st_ipn_bad, ipn_bad, _ = suite.request(
        "GET",
        "/api/v1/payment/ipn?vnp_TxnRef=FAKE999&vnp_Amount=4000000&vnp_ResponseCode=00&vnp_TransactionStatus=00&vnp_SecureHash=deadbeef",
    )
    suite.record(
        'NFR06 IPN từ chối chữ ký giả (RspCode == "97")',
        st_ipn_bad == 200 and isinstance(ipn_bad, dict) and ipn_bad.get("RspCode") == "97",
        f"HTTP {st_ipn_bad}, body={ipn_bad}",
    )

    st_ret_bad, ret_bad, _ = suite.request(
        "GET", "/api/v1/payment/return?vnp_TxnRef=FAKE999&vnp_SecureHash=deadbeef"
    )
    suite.record(
        "NFR06 /payment/return từ chối chữ ký giả (400 INVALID_SIGNATURE)",
        st_ret_bad == 400 and isinstance(ret_bad, dict) and ret_bad.get("error", {}).get("code") == "INVALID_SIGNATURE",
        f"HTTP {st_ret_bad}",
    )

    # NFR07 Concurrency Stress Test: phóng N luồng đặt vé đồng thời vào cùng (visit_date, slot_id)
    qty_per_req = 1 if remaining < threads else max(1, min(10, (remaining // threads) + 1))
    print(
        f"  -> Stress test NFR07: ngày {visit_date}, slot {slot_id}, remaining={remaining}, "
        f"{threads} luồng × {qty_per_req} vé/luồng (tổng nhu cầu={threads * qty_per_req})..."
    )

    def place_one(_: int) -> Tuple[int, Any]:
        return suite.request(
            "POST",
            "/api/v1/orders",
            token=tokens["MEMBER"],
            json_body={
                "visitDate": visit_date,
                "timeSlotId": slot_id,
                "items": [{"ticketTypeId": ticket_type_id, "quantity": qty_per_req}],
            },
        )[:2]

    created_orders: List[Dict[str, Any]] = []
    sold_out_count = 0
    unexpected_errors: List[Tuple[int, Any]] = []
    with ThreadPoolExecutor(max_workers=threads) as pool:
        futures = [pool.submit(place_one, idx) for idx in range(threads)]
        for fut in as_completed(futures):
            st_o, body_o = fut.result()
            if st_o == 201 and isinstance(body_o, dict):
                created_orders.append(body_o)
            elif st_o == 409 and isinstance(body_o, dict) and body_o.get("error", {}).get("code") == "SOLD_OUT":
                sold_out_count += 1
            else:
                unexpected_errors.append((st_o, body_o))

    sold_tickets = len(created_orders) * qty_per_req
    st_av2, av_after, _ = suite.request("GET", f"/api/v1/public/availability?date={visit_date}")
    slot_after = next(
        (s for s in (av_after.get("slots", []) if isinstance(av_after, dict) else []) if int(s["id"]) == slot_id),
        None,
    )
    rem_after = int(slot_after["remaining"]) if slot_after else -1

    nfr07_ok = (
        len(unexpected_errors) == 0
        and len(created_orders) >= 1
        and sold_tickets <= remaining
        and rem_after == remaining - sold_tickets
        and (sold_out_count > 0 or remaining >= threads * qty_per_req)
    )
    suite.record(
        f"NFR07 Không bán vượt sức chứa dưới {threads} luồng đồng thời",
        nfr07_ok,
        f"thành công={len(created_orders)} đơn ({sold_tickets}/{remaining} vé), "
        f"SOLD_OUT={sold_out_count}, remaining_sau={rem_after}, lỗi_lạ={unexpected_errors}",
    )

    # FR42 Vé của tôi chứa đơn vừa đặt
    st_mine, mine_body, _ = suite.request("GET", "/api/v1/orders/mine", token=tokens["MEMBER"])
    mine_codes = {o.get("code") for o in (mine_body.get("items", []) if isinstance(mine_body, dict) else [])}
    first_order = created_orders[0] if created_orders else None
    suite.record(
        "FR42 /orders/mine trả về đơn của Thành viên vừa đặt",
        st_mine == 200 and (first_order is None or first_order["code"] in mine_codes),
        f"HTTP {st_mine}, total_mine={len(mine_codes)}",
    )

    # Nếu có --vnpay-secret, kiểm chứng IPN hợp lệ + sai số tiền + idempotency + FR44 check-in
    if not vnpay_secret:
        suite.skip(
            "NFR06+FR40+FR44 IPN hợp lệ, idempotency & Soát vé QR 1 lần",
            "Truyền --vnpay-secret <VNPAY_HASH_SECRET từ .env> để chạy kiểm chứng đầy đủ",
        )
        return

    if not first_order:
        suite.record("NFR06+FR40 IPN hợp lệ", False, "Không có đơn nào được tạo để thanh toán")
        return

    code = str(first_order["code"])
    amount_vnp = str(int(first_order["totalAmount"]) * 100)

    # 1. IPN sai số tiền -> "04"
    bad_amt_params = {
        "vnp_TxnRef": code,
        "vnp_Amount": str(int(first_order["totalAmount"]) * 100 + 100),
        "vnp_ResponseCode": "00",
        "vnp_TransactionStatus": "00",
        "vnp_TransactionNo": "990001",
    }
    bad_amt_params["vnp_SecureHash"] = vnpay_sign(bad_amt_params, vnpay_secret)
    st_ba, body_ba, _ = suite.request("GET", "/api/v1/payment/ipn?" + vnpay_query(bad_amt_params))
    suite.record(
        'NFR06 IPN chữ ký đúng nhưng sai số tiền -> RspCode == "04"',
        st_ba == 200 and isinstance(body_ba, dict) and body_ba.get("RspCode") == "04",
        f"HTTP {st_ba}, body={body_ba}",
    )

    # 2. IPN hợp lệ lần 1 -> "00"
    ok_params = {
        "vnp_TxnRef": code,
        "vnp_Amount": amount_vnp,
        "vnp_ResponseCode": "00",
        "vnp_TransactionStatus": "00",
        "vnp_TransactionNo": "990002",
    }
    ok_params["vnp_SecureHash"] = vnpay_sign(ok_params, vnpay_secret)
    ipn_qs = vnpay_query(ok_params)
    st_ok1, body_ok1, _ = suite.request("GET", "/api/v1/payment/ipn?" + ipn_qs)
    suite.record(
        'FR40+NFR06 IPN hợp lệ lần 1 -> RspCode == "00"',
        st_ok1 == 200 and isinstance(body_ok1, dict) and body_ok1.get("RspCode") == "00",
        f"HTTP {st_ok1}, body={body_ok1}",
    )

    # 3. IPN lặp lại lần 2 -> "02" (Idempotency)
    st_ok2, body_ok2, _ = suite.request("GET", "/api/v1/payment/ipn?" + ipn_qs)
    suite.record(
        'SD01 Idempotency IPN lần 2 -> RspCode == "02"',
        st_ok2 == 200 and isinstance(body_ok2, dict) and body_ok2.get("RspCode") == "02",
        f"HTTP {st_ok2}, body={body_ok2}",
    )

    # 4. FR44 Soát vé QR 1 lần (chỉ hợp lệ khi visit_date == hôm nay giờ VN)
    today_vn = datetime.now(VN_TZ).strftime("%Y-%m-%d")
    if visit_date == today_vn:
        st_ci1, ci1, dt_ci1 = suite.request(
            "POST",
            "/api/v1/check-in",
            token=tokens["TICKET_STAFF"],
            json_body={"code": code.lower()},
        )
        suite.record(
            "FR44+FR45+NFR01 Soát vé QR lần 1 hợp lệ (< 2s)",
            st_ci1 == 200 and dt_ci1 < 2.0 and isinstance(ci1, dict) and ci1.get("valid") is True,
            f"HTTP {st_ci1}, {dt_ci1:.3f}s, body={ci1}",
        )

        st_ci2, ci2, dt_ci2 = suite.request(
            "POST",
            "/api/v1/check-in",
            token=tokens["TICKET_STAFF"],
            json_body={"code": code},
        )
        reason2 = ci2.get("reason", "") if isinstance(ci2, dict) else ""
        suite.record(
            "FR44 Soát vé QR lần 2 bị chặn (đã sử dụng)",
            st_ci2 == 200 and dt_ci2 < 2.0 and isinstance(ci2, dict) and ci2.get("valid") is False and "đã được sử dụng" in reason2,
            f"HTTP {st_ci2}, {dt_ci2:.3f}s, reason={reason2!r}",
        )

        # Kiểm tra báo cáo doanh thu hôm nay FR46
        st_rep, rep, _ = suite.request(
            "GET",
            f"/api/v1/reports/revenue?from={today_vn}&to={today_vn}",
            token=tokens["MANAGER"],
        )
        suite.record(
            "FR46 Báo cáo doanh thu & lượt khách ghi nhận đơn PAID/USED",
            st_rep == 200
            and isinstance(rep, dict)
            and int(rep.get("revenue", 0)) >= int(first_order["totalAmount"])
            and int(rep.get("visitors", 0)) >= qty_per_req,
            f"HTTP {st_rep}, revenue={rep.get('revenue') if isinstance(rep, dict) else None}",
        )
    else:
        # Khung giờ đặt nằm ở ngày tương lai -> soát hôm nay phải trả valid: false (sai ngày)
        st_ci_wrong, ci_wrong, dt_wrong = suite.request(
            "POST",
            "/api/v1/check-in",
            token=tokens["TICKET_STAFF"],
            json_body={"code": code},
        )
        reason_w = ci_wrong.get("reason", "") if isinstance(ci_wrong, dict) else ""
        suite.record(
            "FR44 Soát vé sai ngày tham quan bị từ chối kèm lý do",
            st_ci_wrong == 200 and dt_wrong < 2.0 and isinstance(ci_wrong, dict) and ci_wrong.get("valid") is False and "không phải hôm nay" in reason_w,
            f"HTTP {st_ci_wrong}, reason={reason_w!r}",
        )


def check_timeline(suite: VerificationSuite, tokens: Dict[str, str]) -> None:
    print("\n=== 5. Dòng thời gian (FR47, FR48) ===")
    st, body, _ = suite.request("GET", "/api/v1/public/timeline")
    items = body.get("items", []) if isinstance(body, dict) else []
    years = [(i["yearFrom"], i["yearTo"]) for i in items]
    suite.record(
        "FR47 Dòng thời gian xếp từ cũ đến mới, không lộ thông tin nội bộ",
        st == 200 and len(years) > 0 and years == sorted(years)
        and not any("storageLocation" in i or "status" in i for i in items),
        f"HTTP {st}, {len(years)} hiện vật",
    )
    curator = tokens["CURATOR"]
    _, zones, _ = suite.request("GET", "/api/v1/zones", token=curator)
    record = {
        "zoneId": zones["items"][0]["id"],
        "name": f"Hien vat nam QA {uuid.uuid4().hex[:8]}",
        "dating": "Thế kỷ 3–2 TCN",
        "material": "Đồng",
    }
    st_bad, _, _ = suite.request(
        "POST", "/api/v1/artifacts", token=curator, json_body={**record, "yearFrom": -101, "yearTo": -300}
    )
    st, created, _ = suite.request(
        "POST", "/api/v1/artifacts", token=curator, json_body={**record, "yearFrom": -300, "yearTo": -101}
    )
    if st != 201:
        suite.record("FR48 Lưu năm của hiện vật", False, f"HTTP {st}")
        return
    path = f"/api/v1/artifacts/{created['id']}"
    st_put, saved, _ = suite.request("PUT", path, token=curator, json_body=record)
    _, after, _ = suite.request("GET", "/api/v1/public/timeline")
    suite.record(
        "FR48 Lưu, xóa được năm; năm ngược bị từ chối (400); hồ sơ Nháp không lên dòng thời gian",
        st_bad == 400 and created["yearFrom"] == -300 and created["yearTo"] == -101
        and st_put == 200 and saved["yearFrom"] is None and len(after["items"]) == len(items),
        f"HTTP {st_bad}, {st}, {st_put}",
    )
    suite.request("DELETE", path, token=curator)


def check_narration(suite: VerificationSuite, tokens: Dict[str, str]) -> None:
    """Hồ sơ tạm đi hết quy trình: tải thuyết minh, duyệt, phát, sửa bài, gỡ và xóa."""
    print("\n=== 6. Thuyết minh giọng nói (FR49, FR50) ===")
    curator, editor, manager = tokens["CURATOR"], tokens["EDITOR"], tokens["MANAGER"]
    _, zones, _ = suite.request("GET", "/api/v1/zones", token=curator)
    st, created, _ = suite.request(
        "POST",
        "/api/v1/artifacts",
        token=curator,
        json_body={
            "zoneId": zones["items"][0]["id"],
            "name": f"Hien vat thuyet minh QA {uuid.uuid4().hex[:8]}",
            "dating": "Thế kỷ 15",
            "material": "Gốm",
        },
    )
    if st != 201:
        suite.record("FR49 Tạo hồ sơ tạm để thử thuyết minh", False, f"HTTP {st}")
        return
    art_id = created["id"]
    try:
        path = f"/api/v1/artifacts/{art_id}/narration"
        mp3 = b"ID3\x04" + bytes(range(256)) * 4
        st_bad, _, _ = suite.request(
            "POST", path, token=curator, multipart_files=[("file", "a.mp3", TINY_PNG, "audio/mpeg")]
        )
        st_role, _, _ = suite.request(
            "POST", path, token=editor, multipart_files=[("file", "a.mp3", mp3, "audio/mpeg")]
        )
        suite.record(
            "FR49 Từ chối file không phải MP3 (400) và người không phải Chuyên viên (403)",
            st_bad == 400 and st_role == 403,
            f"HTTP {st_bad}, {st_role}",
        )
        suite.request("POST", path, token=curator, multipart_files=[("file", "a.mp3", mp3[:500], "audio/mpeg")])
        st, audio, _ = suite.request(
            "POST", path, token=curator, multipart_files=[("file", "a.mp3", mp3, "audio/mpeg")]
        )
        _, detail, _ = suite.request("GET", f"/api/v1/artifacts/{art_id}", token=curator)
        suite.record(
            "FR49 Tải lần hai thay bản cũ, mặc định INTERNAL",
            st == 201 and audio["visibility"] == "INTERNAL" and [m["id"] for m in detail["media"]] == [audio["id"]],
            f"HTTP {st}, {len(detail['media'])} tài nguyên",
        )
        suite.request(
            "PUT",
            f"/api/v1/media/{audio['id']}",
            token=curator,
            json_body={"title": "", "source": "QA", "license": "QA", "visibility": "PUBLIC"},
        )
        text = {"summary": "Tóm tắt", "publicDescription": "Bài giới thiệu"}
        text_path = f"/api/v1/artifacts/{art_id}/public-description"
        st_text, _, _ = suite.request("PUT", text_path, token=editor, json_body=text)
        suite.request("POST", f"/api/v1/contents/artifact/{art_id}/submit", token=editor)
        st_app, _, _ = suite.request("POST", f"/api/v1/contents/artifact/{art_id}/approve", token=manager)

        # Lưu bài lần đầu cũng là đổi chữ, nên thuyết minh đã về Nội bộ.
        file_path = f"/api/v1/public/media/{audio['id']}/file"
        st_hidden, _, _ = suite.request("GET", file_path)
        suite.record(
            "FR49 Sửa bài giới thiệu thì thuyết minh về Nội bộ, khách không nghe được bản cũ",
            st_text == 200 and st_app == 200 and st_hidden == 404,
            f"HTTP {st_text}, {st_app}, {st_hidden}",
        )
        suite.request(
            "PUT",
            f"/api/v1/media/{audio['id']}",
            token=curator,
            json_body={"title": "", "source": "QA", "license": "QA", "visibility": "PUBLIC"},
        )
        suite.request("PUT", text_path, token=editor, json_body=text)  # lưu lại y nguyên
        suite.request("POST", f"/api/v1/contents/artifact/{art_id}/submit", token=editor)
        suite.request("POST", f"/api/v1/contents/artifact/{art_id}/approve", token=manager)
        st_full, body, _ = suite.request("GET", file_path)
        suite.record(
            "FR50 Khách nghe được thuyết minh sau khi duyệt",
            st_full == 200 and body == mp3,
            f"HTTP {st_full}, {len(body or b'')}/{len(mp3)} byte",
        )
        req = urllib.request.Request(suite.base_url + file_path, headers={"Range": "bytes=2-5"})
        with urllib.request.urlopen(req, timeout=suite.timeout) as resp:
            part, rng = resp.read(), resp.headers.get("Content-Range", "")
            suite.record(
                "FR50 Trả đúng từng đoạn khi trình duyệt tua (206)",
                resp.status == 206 and part == mp3[2:6] and rng == f"bytes 2-5/{len(mp3)}",
                f"HTTP {resp.status}, {rng}",
            )
    finally:
        # Đưa về Nháp mới xóa được: sửa thông tin thuyết minh là một thay đổi hồ sơ (FR11).
        _, detail, _ = suite.request("GET", f"/api/v1/artifacts/{art_id}", token=curator)
        for media in detail.get("media", []):
            suite.request("DELETE", f"/api/v1/media/{media['id']}", token=curator)
        st_del, _, _ = suite.request("DELETE", f"/api/v1/artifacts/{art_id}", token=curator)
        suite.record("FR11 Dọn dẹp xóa hồ sơ tạm của phần thuyết minh", st_del == 204, f"HTTP {st_del}")


def check_assistant(suite: VerificationSuite, tokens: Dict[str, str]) -> None:
    print("\n=== 7. Trợ lý hỏi đáp (FR51) ===")
    path = "/api/v1/public/questions"
    st_empty, _, _ = suite.request("POST", path, json_body={"question": " "})
    st_long, _, _ = suite.request("POST", path, json_body={"question": "a" * 501})
    suite.record(
        "FR51 Từ chối câu hỏi trống hoặc quá 500 ký tự (400)",
        st_empty == 400 and st_long == 400,
        f"HTTP {st_empty}, {st_long}",
    )
    suite.timeout, old = 60.0, suite.timeout
    st, body, _ = suite.request("POST", path, json_body={"question": "Trống đồng Ngọc Lũ có gì đặc biệt?"})
    suite.timeout = old
    off = st == 503 and body["error"]["code"] == "AI_NOT_CONFIGURED"
    suite.record(
        "FR51 Trợ lý trả lời kèm nguồn, hoặc báo chưa bật khi chưa cấu hình AI_*",
        off or (st == 200 and bool(body["answer"]) and "DCSV-KN-0002" in [s["code"] for s in body["sources"]]),
        f"HTTP {st}{', chưa cấu hình' if off else ''}",
    )
    review = "/api/v1/assistant/questions"
    st_guest, _, _ = suite.request("GET", review)
    st_member, _, _ = suite.request("GET", review, token=tokens["MEMBER"])
    st_staff, _, _ = suite.request("GET", review, token=tokens["EDITOR"])
    st_bad, _, _ = suite.request("POST", f"{path}/khong-co/feedback", json_body={"helpful": True})
    suite.record(
        "FR54 Chỉ nhân viên nội dung xem được câu hỏi của khách; đánh giá câu lạ bị từ chối (404)",
        (st_guest, st_member, st_staff, st_bad) == (401, 403, 200, 404),
        f"HTTP {st_guest}, {st_member}, {st_staff}, {st_bad}",
    )
    if off or st != 200:
        return
    st_rate, _, _ = suite.request("POST", f"{path}/{body['id']}/feedback", json_body={"helpful": False})
    _, listed, _ = suite.request("GET", review + "?filter=unhelpful", token=tokens["MANAGER"])
    suite.record(
        "FR54 Câu khách báo chưa đúng hiện trong danh sách của nhân viên",
        st_rate == 204 and body["id"] in [q["id"] for q in listed["items"]],
        f"HTTP {st_rate}, {listed['total']} câu",
    )


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Kiểm chứng hệ thống & NFR cho DCSV Digital CMS"
    )
    parser.add_argument(
        "--base-url",
        default="http://localhost:8080",
        help="URL gốc của backend (mặc định: http://localhost:8080)",
    )
    parser.add_argument(
        "--vnpay-secret",
        default=os.environ.get("VNPAY_HASH_SECRET", ""),
        help="Khóa VNPAY_HASH_SECRET để test trọn luồng IPN hợp lệ & soát QR",
    )
    parser.add_argument(
        "--threads",
        type=int,
        default=20,
        help="Số luồng đồng thời cho stress test NFR07 (mặc định: 20)",
    )
    parser.add_argument(
        "--password",
        default=os.environ.get("DCSV_PASSWORD", "123456789"),
        help="Mật khẩu 5 tài khoản nội bộ trong 03_seed.sql (mặc định: 123456789)",
    )
    parser.add_argument(
        "--timeout",
        type=float,
        default=10.0,
        help="Timeout mỗi HTTP request (giây, mặc định: 10)",
    )
    args = parser.parse_args()

    suite = VerificationSuite(args.base_url, args.timeout)
    print(f"Bắt đầu kiểm chứng DCSV Digital CMS tại {suite.base_url}")

    check_health_and_nfr01(suite)

    print("\n=== Đăng nhập các vai trò hạt giống (03_seed.sql) ===")
    seed_accounts = {
        "ADMIN": "quantri@gmail.com",
        "MANAGER": "quanli@gmail.com",
        "CURATOR": "chuyenvien@gmail.com",
        "EDITOR": "bientap@gmail.com",
        "TICKET_STAFF": "nhanvien@gmail.com",
    }
    tokens: Dict[str, str] = {}
    for role, email in seed_accounts.items():
        try:
            tokens[role] = login(suite, email, args.password)
            suite.record(f"Đăng nhập {role} ({email})", True)
        except Exception as exc:
            suite.record(f"Đăng nhập {role} ({email})", False, str(exc))

    # Seed không có Thành viên: đăng ký mới mỗi lần chạy, tên miền .test không
    # nhận thư nên không làm phiền ai.
    status, body, _ = suite.request(
        "POST",
        "/api/v1/auth/register",
        json_body={
            "fullName": "Thành viên kiểm thử",
            "email": f"kiemthu{time.time_ns()}@dcsv.test",
            "phone": "0912345678",
            "password": "kiemthu123",
        },
    )
    if status == 201 and isinstance(body, dict) and "token" in body:
        tokens["MEMBER"] = str(body["token"])
    suite.record("FR08 Đăng ký Thành viên mới (201)", "MEMBER" in tokens, f"HTTP {status}")

    if len(tokens) == len(seed_accounts) + 1:
        check_rbac_nfr03(suite, tokens, args.password)
        check_nfr04_and_content_workflow(suite, tokens)
        check_ticketing_nfr06_nfr07_fr44(suite, tokens, args.vnpay_secret, args.threads)
        check_timeline(suite, tokens)
        check_narration(suite, tokens)
        check_assistant(suite, tokens)
    else:
        print("[ABORT] Thiếu token đăng nhập hạt giống, dừng các kiểm tra phía sau.")

    print(
        f"\n=== TỔNG KẾT: PASS={suite.passed}, FAIL={suite.failed}, SKIP={suite.skipped} ==="
    )
    return 0 if suite.failed == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
