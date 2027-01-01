#!/usr/bin/env python3
"""Tạo file thuyết minh giọng nói (US25) cho hiện vật đã xuất bản, bằng VieNeu-TTS v3 Turbo.

Model mã nguồn mở (Apache 2.0) chạy ngay trên máy, không cần card đồ họa và không cần khóa API.
Lời đọc lấy từ bài giới thiệu trên cổng công khai, bỏ phần nguồn tham khảo. Mỗi hiện vật một file
database/thuyet-minh/{mã}.mp3; đã có file thì bỏ qua, muốn đọc lại bài nào thì xóa file của bài đó.

Cài một lần (Python 3.10+, có ffmpeg):  pip install vieneu==3.9.2
Chạy (backend phải đang chạy):
  python3 database/tao_thuyet_minh.py http://localhost:8080 --giong "Thục Đoan" [mã hiện vật ...]
Sau đó nạp vào hệ thống bằng nap_thuyet_minh.py.
"""
import argparse
import json
import os
import re
import subprocess
import tempfile
import urllib.request

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "thuyet-minh")
RATE = 48000  # tần số lấy mẫu của VieNeu-TTS v3 Turbo


def narration(name, summary, description):
    """Lời đọc từ bài Markdown: chữ thường, câu nào cũng có dấu ngắt."""
    text = description.split("### Nguồn tham khảo")[0]
    text = re.sub(r"^!\[.*$", "", text, flags=re.M)          # ảnh chèn trong bài
    text = re.sub(r"^## .*$", "", text, count=1, flags=re.M)  # tiêu đề bài, đã đọc tên và tóm tắt
    text = f"{name}.\n{summary}\n{text}"
    text = re.sub(r"[*\"“”]", "", text)
    text = re.sub(r"\s*\((?:theo )?Quyết định số [^)]*\)", "", text)
    text = re.sub(r",? theo Quyết định số \S+/QĐ-TTg(?: ngày [\d/]+)?", "", text)
    text = re.sub(r",?\s*\(?(?:mang )?số hiệu [A-Za-z]+[. ]?\d+\)?", "", text)
    text = re.sub(r"\b(\d+)/(\d+)/(\d{4})\b", r"\1 tháng \2 năm \3", text)
    text = re.sub(r"\b(\d+)/(\d{4})\b", r"\1 năm \2", text)
    text = text.replace("×", "nhân")
    text = re.sub(r"(?<=\d)\s*–\s*(?=\d)", " đến ", text)
    text = text.replace(" – ", ", ").replace("–", " ")
    for short, full in (("TP.HCM", "Thành phố Hồ Chí Minh"), ("TCN", "trước Công nguyên"),
                        ("DCSV", "Bảo tàng Dòng chảy Sử Việt")):
        text = re.sub(rf"\b{re.escape(short)}\b", full, text)
    text = text.replace("(", ", ").replace(")", ", ")
    text = re.sub(r"\s*,(?:\s*,)*\s*(?=[.;:?!,])", "", text)  # dấu phẩy thừa sau khi bỏ ngoặc
    lines = []
    for line in text.split("\n"):
        line = re.sub(r"^(?:#+|-|\d+\.)\s+", "", line.strip()).strip()
        line = re.sub(r"[ \t]+", " ", re.sub(r"\s+,", ",", line))
        if line:
            lines.append(re.sub(r"[;,:]$", ".", line) if line[-1] in ".?!;,:" else line + ".")
    return "\n".join(lines)


def to_mp3(tts, audio, path):
    """MP3 một kênh 48 kbps: đủ rõ cho giọng nói, khoảng 0,35 MB mỗi phút."""
    with tempfile.TemporaryDirectory() as folder:
        wav = os.path.join(folder, "a.wav")
        tts.save(audio, wav)
        part = path + ".part"
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", wav, "-af", "loudnorm=I=-16:TP=-1.5",
                        "-ar", "24000", "-ac", "1", "-b:a", "48k", "-f", "mp3", part], check=True)
        os.replace(part, path)


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("base", nargs="?", default="http://localhost:8080")
    parser.add_argument("codes", nargs="*", help="chỉ tạo các mã này; bỏ trống là mọi hiện vật")
    parser.add_argument("--giong", default="Thục Đoan", help="tên giọng có sẵn của VieNeu-TTS")
    args = parser.parse_args()

    def get(path):
        with urllib.request.urlopen(f"{args.base.rstrip('/')}/api/v1/public{path}", timeout=30) as r:
            return json.load(r)

    codes = args.codes
    if not codes:
        first = get("/artifacts?pageSize=50")
        pages = -(-first["total"] // 50)
        codes = [a["code"] for p in range(1, pages + 1)
                 for a in get(f"/artifacts?pageSize=50&page={p}")["items"]]
    os.makedirs(OUT, exist_ok=True)
    todo = [c for c in codes if not os.path.exists(os.path.join(OUT, c + ".mp3"))]
    print(f"Tạo {len(todo)} bài, bỏ qua {len(codes) - len(todo)} bài đã có file.")
    if not todo:
        return
    # Lấy hết bài trước: đọc 60 bài mất vài giờ, không cần giữ backend chạy suốt.
    texts = {}
    for code in todo:
        a = get("/artifacts/" + code)
        texts[code] = narration(a["name"], a["summary"], a["publicDescription"])
    from vieneu import Vieneu  # nạp model lâu nên chỉ nạp khi có việc
    tts = Vieneu()
    print(f"Đã lấy nội dung {len(texts)} bài, bắt đầu đọc bằng giọng {args.giong}.", flush=True)
    for code, text in texts.items():
        audio = tts.infer(text, voice=args.giong)
        to_mp3(tts, audio, os.path.join(OUT, code + ".mp3"))
        print(f"{code}: {len(audio) / RATE:.0f} giây", flush=True)


if __name__ == "__main__":
    main()
