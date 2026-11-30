#!/usr/bin/env python3
"""Build «الصحابة والقصص» (content/sahaba/dist/sahaba.v1.json).

Every story text is copied word for word from a published book (page text served by
api.turath.io, the al-Maktaba al-Shamela edition, printed page numbers kept). Nothing in
the stories is written by us. Allowed changes, all mechanical:
  * footnote markers are taken out of the text; for books whose footnotes explain words
    (al-Basha) the footnote is kept as a word meaning, other footnotes (variant readings,
    takhrij, editor cross references) are dropped;
  * the Unicode honorific ligatures U+FD40..FD4F are spelled out (e.g. ﵁ → رضي الله عنه),
    because the app fonts have no glyph for them.

Usage: python3 tools/sahaba_build.py [--fetch]
Pages are cached in content/sahaba/raw/<book>/<page>.json (not committed); --fetch fills
missing ones from the network.
"""
from __future__ import annotations

import html
import json
import re
import sys
import time
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "content/sahaba/sources.json"
RAW = ROOT / "content/sahaba/raw"
EXTRA = ROOT / "content/sahaba/extra.json"  # hand-checked additions: audio links, quizzes, sunnah stories
OUT = ROOT / "content/sahaba/dist/sahaba.v1.json"
API = "https://api.turath.io"
FETCH = "--fetch" in sys.argv

HONORIFICS = {
    "﵀": "رحمه الله", "﵁": "رضي الله عنه", "﵂": "رضي الله عنها", "﵃": "رضي الله عنهم",
    "﵄": "رضي الله عنهما", "﵅": "رضي الله عنهن", "﵆": "صلى الله عليه وآله", "﵇": "عليه السلام",
    "﵈": "عليهم السلام", "﵉": "عليهما السلام", "﵊": "عليه الصلاة والسلام", "﵋": "قدس سره",
    "﵌": "صلى الله عليه وآله وسلم", "﵍": "عليها السلام", "﵎": "تبارك وتعالى", "﵏": "رحمهم الله",
}
AR_DIGITS = str.maketrans("0123456789", "٠١٢٣٤٥٦٧٨٩")


def _get(url: str) -> dict:
    for attempt in range(5):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "rattil-content-build"})
            with urllib.request.urlopen(req, timeout=40) as r:
                return json.loads(r.read().decode("utf-8"))
        except Exception:  # noqa: BLE001 - network retry
            if attempt == 4:
                raise
            time.sleep(2 + attempt * 3)
    raise RuntimeError(url)


def book_index(key: str, tid: int) -> dict:
    p = RAW / key / "index.json"
    if not p.exists():
        if not FETCH:
            raise SystemExit(f"missing {p}; run with --fetch")
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(json.dumps(_get(f"{API}/book?id={tid}&include=indexes"), ensure_ascii=False))
    return json.loads(p.read_text())


def page(key: str, tid: int, pg: int) -> dict | None:
    p = RAW / key / f"{pg}.json"
    if not p.exists():
        if not FETCH:
            raise SystemExit(f"missing {p}; run with --fetch")
        p.parent.mkdir(parents=True, exist_ok=True)
        try:
            d = _get(f"{API}/page?book_id={tid}&pg={pg}")
        except Exception:  # noqa: BLE001
            d = None
        p.write_text(json.dumps(d, ensure_ascii=False))
        time.sleep(0.15)
    return json.loads(p.read_text())


FOOT_SPLIT = re.compile(r"\n_{5,}\n")
TITLE_SPAN = re.compile(r"<span data-type=[\"']?title[\"']? id=toc-(\d+)>(.*?)</span>", re.S)
MARK_BASHA = re.compile(r"\s?\(\^([٠-٩0-9]+)\)")
NOTE_LINE = re.compile(r"^\(\^([٠-٩0-9]+)\)\s*(.+)$")


def clean(t: str) -> str:
    t = html.unescape(re.sub(r"<[^>]+>", "", t))
    for k, v in HONORIFICS.items():
        t = t.replace(k, v)
    t = re.sub(r"[ \t]+", " ", t)
    return t.strip()


def story_text(key: str, book: dict, idx: dict, start: int, end: int | None) -> tuple[list[dict], dict, int, int, str]:
    """Paragraphs + word notes for headings[start] .. headings[end] (exclusive)."""
    heads = idx["indexes"]["headings"]
    tid = book["turath"]
    p0 = heads[start]["page"]
    p1 = heads[end]["page"] if end is not None and end < len(heads) else p0 + 6
    start_id = start + 1
    end_id = (end + 1) if end is not None else None
    body_parts: list[tuple[int, str]] = []
    notes: dict[str, str] = {}
    printed = None
    vol = None
    started = False
    for pg in range(p0, p1 + 1):
        d = page(key, tid, pg)
        if not d:
            continue
        meta = json.loads(d["meta"]) if isinstance(d.get("meta"), str) else d.get("meta", {})
        text = d["text"]
        parts = FOOT_SPLIT.split(text, maxsplit=1)
        main, foot = parts[0], (parts[1] if len(parts) > 1 else "")
        if not started:
            m = re.search(rf"<span data-type=[\"']?title[\"']? id=toc-{start_id}>", main)
            # some books mark only part of their headings in the text: start at the page top then
            if m:
                main = main[m.start():]
            started = True
            printed, vol = meta.get("page"), meta.get("vol")
        stop = False
        # stop at the next heading of equal or higher rank (or the given end)
        for m in TITLE_SPAN.finditer(main):
            tid_ = int(m.group(1))
            if tid_ == start_id:
                continue
            if end_id is not None and tid_ >= end_id:
                main = main[: m.start()]
                stop = True
                break
            if end_id is None:
                main = main[: m.start()]
                stop = True
                break
        if not stop and end_id is not None and pg == p1 and pg > p0:
            # the next heading starts on this page without a marker in the text: it starts the page
            break
        body_parts.append((pg, main))
        if book.get("notes") == "meanings":
            for ln in foot.splitlines():
                nm = NOTE_LINE.match(ln.strip())
                if nm:
                    n = nm.group(1).translate(str.maketrans("٠١٢٣٤٥٦٧٨٩", "0123456789"))
                    val = clean(nm.group(2))
                    if "انظر" in val or "ص " in val or len(val) > 160:
                        continue
                    notes[f"{pg}.{n}"] = val
        if stop:
            break
    paras: list[dict] = []
    for pg, main in body_parts:
        # heading spans become their own lines
        main = TITLE_SPAN.sub(lambda m: "\n" + m.group(2) + "\n", main)
        for raw in main.split("\n"):
            refs: list[str] = []

            def mark(m: re.Match) -> str:
                n = m.group(1).translate(str.maketrans("٠١٢٣٤٥٦٧٨٩", "0123456789"))
                k = f"{pg}.{n}"
                if k in notes:
                    refs.append(k)
                    return "⁠" + "[" + k + "]"
                return ""

            line = MARK_BASHA.sub(mark, raw)
            if book.get("notes") != "meanings":
                # plain footnote digits glued to a word (Sifat al-Safwa): «والكتم١» → «والكتم»
                line = re.sub(r"(?<=[ء-يً-ْ.»\"])[١-٩][٠-٩]?(?=[\s.,،:؛»\"]|$)", "", line)
            line = clean(line)
            if re.fullmatch(r"\*[ *]*\*", line):
                line = "* * *"
            if not line or line in ("...", ".", "*", "ويليه"):
                continue
            # page furniture, not story text: next entry numbers («١٣٧-»), book/volume section titles
            if re.fullmatch(r"[٠-٩0-9]+\s*-", line) or re.fullmatch(r"(الكتاب|المجلد) \S+( \S+)?", line):
                continue
            p: dict = {"t": line}
            paras.append(p)
    # merge the heading line duplicates and empty separators
    used = {k: v for k, v in notes.items() if any(f"[{k}]" in p["t"] for p in paras)}
    # word meaning markers: keep as {k} so clients can underline the word before it
    for p in paras:
        p["t"] = p["t"].replace("⁠[", "{").replace("]", "}") if "⁠[" in p["t"] else p["t"]
    return paras, used, printed, vol, heads[start]["title"]


def find_heading(idx: dict, title: str) -> int:
    for i, h in enumerate(idx["indexes"]["headings"]):
        if h["title"].strip() == title.strip():
            return i
    raise SystemExit(f"heading not found: {title}")


def next_same_or_higher(idx: dict, i: int) -> int | None:
    heads = idx["indexes"]["headings"]
    lv = heads[i]["level"]
    for j in range(i + 1, len(heads)):
        if heads[j]["level"] <= lv:
            return j
    return None


def build() -> None:
    cfg = json.loads(SRC.read_text())
    books = cfg["books"]
    idx = {k: book_index(k, b["turath"]) for k, b in books.items()}
    stories: list[dict] = []

    def add(group: str, e: dict) -> None:
        key = e["book"]
        b = books[key]
        i = e["heading"] if "heading" in e else find_heading(idx[key], e["title"])
        end = e.get("to")
        if end is None and not e.get("toEnd"):
            end = next_same_or_higher(idx[key], i)
        if e.get("toEnd"):
            end = None
        paras, notes, printed, vol, htitle = story_text(key, b, idx[key], i, end)
        paras = paras[e.get("skip", 0):]
        if e.get("cutAt"):
            cut = next((n for n, p in enumerate(paras) if p["t"].startswith(e["cutAt"])), None)
            if cut is not None:
                paras = paras[:cut]
        if len(paras) < 2:
            raise SystemExit(f"empty story {e.get('id')} ({htitle})")
        words = sum(len(p["t"].split()) for p in paras)
        stories.append({
            "id": e["id"],
            "group": group,
            "ar": e["ar"],
            "sub": e.get("sub", ""),
            "book": key,
            "vol": vol,
            "page": printed,
            "url": f"https://shamela.ws/book/{b['turath']}/{idx[key]['indexes']['headings'][i]['page']}",
            "minutes": max(2, round(words / 130)),
            "paras": paras,
            "notes": notes,
        })
        print(f"  {group:8} {e['id']:22} {len(paras):4} paras {words:6} words  p.{printed}")

    ten_ids = set()
    for e in cfg["ten"]:
        add("ten", e)
        if e["book"] == "basha":
            ten_ids.add(e["title"])
    # famous Companions: every chapter of al-Basha's book except the Ten above
    heads = idx["basha"]["indexes"]["headings"]
    seen: dict[str, int] = {}
    for i, h in enumerate(heads):
        m = re.match(r"^([٠-٩]+) - (.+)$", h["title"].strip())
        if not m or h["title"] in ten_ids:
            continue
        num = int(m.group(1).translate(str.maketrans("٠١٢٣٤٥٦٧٨٩", "0123456789")))
        name = m.group(2).replace('"', "«", 1).replace('"', "»", 1).replace("عبد الله عبد الله", "عبد الله")
        base = re.sub(r"\s*«.*»\s*$", "", name).replace(" صاحب", "").strip()
        sub = ""
        q = re.search(r"«(.*)»", name)
        if q:
            sub = q.group(1)
        if base == "القعقاع بن عمرو مع خالد بن الوليد":
            base, sub = "القعقاع بن عمرو", "مع خالد بن الوليد"
        seen[base] = seen.get(base, 0) + 1
        sid = f"basha-{num}"
        add("sahaba", {"id": sid, "ar": base, "sub": sub, "book": "basha", "heading": i})
    for e in cfg["women"]:
        add("women", e)
    for e in cfg["tabiin"]:
        add("tabiin", e)
    for e in cfg["seerah"]:
        add("seerah", e)

    extra = json.loads(EXTRA.read_text()) if EXTRA.exists() else {}
    by_id = {s["id"]: s for s in stories}

    # «استمع»: episodes from series already approved in «افهم دينك» (lessons catalog)
    lessons = json.loads((ROOT / "content/lessons/dist/lessons.v1.json").read_text())
    sheikhs = {x["id"]: x["ar"] for x in lessons["sheikhs"]}
    series = {x["id"]: x for x in lessons["series"] + lessons.get("sharawi", [])}

    def track(sid: str, n: int) -> dict:
        se = series[sid]
        e = se["episodes"][n - 1]
        t = e.get("t") or f"الحلقة {str(n).translate(AR_DIGITS)}"
        return {"series": sid, "n": n, "u": e["u"], "s": e.get("s", 0), "t": t, "sa": se["ar"], "by": sheikhs.get(se["sheikh"], "")}

    def norm(x: str) -> str:
        x = re.sub("[\u064B-\u0652\u0670\u0640]", "", x)
        return x.replace("أ", "ا").replace("إ", "ا").replace("آ", "ا").replace("عبدالله", "عبد الله").replace("ابوعبيدة", "ابو عبيدة")

    for sid, lst in cfg.get("audio", {}).items():
        if sid in by_id:
            by_id[sid]["audio"] = [track(a, n) for a, n in lst]
    for ser_id in cfg.get("audioAuto", []):
        for n, e in enumerate(series[ser_id]["episodes"], 1):
            t = norm(e.get("t") or "")
            for st in stories:
                if st["group"] not in ("ten", "sahaba", "women"):
                    continue
                full = norm(st["ar"])
                base = full.split(" (")[0]
                cands = {base, base.replace("عبد الله بن عباس", "بن عباس")}
                if "(" in full:
                    cands.add(full.split("(")[1].rstrip(")"))
                w = base.split()
                if len(w) >= 3 and w[-1].startswith("ال"):
                    cands.add(" ".join(w[:-1]))
                if any(len(c) > 6 and c in t for c in cands):
                    lst = st.setdefault("audio", [])
                    if not any(x["u"] == e["u"] for x in lst):
                        lst.insert(0, track(ser_id, n))
    def quiz_for(sid: str, text: str):
        """Attach to every question the full sentence of the published text that proves the answer (verbatim)."""
        qz = extra.get("quiz", {}).get(sid)
        if not qz:
            return None
        text = re.sub(r"\{[0-9.]+\}", "", text)
        keep = [i for i, ch in enumerate(text) if not re.match("[\u064B-\u0652\u0670\u0640]", ch)]
        flat = "".join(text[i] for i in keep)
        out = []
        for q in qz:
            f = re.sub("[\u064B-\u0652\u0670\u0640]", "", q["f"])
            k = flat.find(f)
            if k < 0:
                k = norm(flat).find(norm(f))
            if k < 0:
                raise SystemExit(f"quiz proof not found in {sid}: {q['f']}")
            a, b = keep[k], keep[k + len(f) - 1] + 1
            lo = max(text.rfind(c, 0, a) for c in "\n.؟!")
            hi = min([x for x in (text.find(c, b) for c in "\n.؟!") if x >= 0] or [len(text)])
            lo = max(lo + 1, a - 160)
            hi = min(hi + (1 if hi < len(text) and text[hi] in ".؟!" else 0), b + 160)
            pre = post = ""
            if lo == a - 160 and lo > 0:
                lo = text.find(" ", lo) + 1
                pre = "… "
            if hi == b + 160 and hi < len(text):
                hi = text.rfind(" ", b, hi)
                post = " …"
            out.append({"q": q["q"], "o": q["o"], "a": q["a"], "proof": pre + text[lo:hi].strip() + post})
        # The owner reviews every quiz; extra.json "quizReview" records the decision (approved 2026-11-30).
        return {"review": extra.get("quizReview", "pending"), "items": out}

    for st in stories:
        qz = quiz_for(st["id"], "\n".join(p["t"] for p in st["paras"]))
        if qz:
            st["quiz"] = qz

    # stories from the Sunnah: hadith text + simplified explanation, HadeethEnc (already a source of the app)
    henc = {h["id"]: h for h in json.loads((ROOT / "content/hadith/hadeethenc-ar.json").read_text())}
    sunnah = []
    for e in cfg.get("sunnah", []):
        h = henc[e["hadeethenc"]]
        sunnah.append({"id": e["id"], "ar": e["ar"], "hadith": h["hadeeth"], "attribution": h["attribution"], "grade": h["grade"],
                       "explanation": h["explanation"], "url": f"https://hadeethenc.com/ar/browse/hadith/{h['id']}",
                       "audio": [track(a, n) for a, n in cfg.get("audio", {}).get(e["id"], [])], "quiz": quiz_for(e["id"], h["hadeeth"])})
    # prophets: the Quranic story (verse ranges of «قصص قرآنية») + Sheikh al-Sha'rawi's episodes
    sh = series["anbiya-shaarawi"]
    prophets = []
    for e in cfg.get("prophets", []):
        tracks = [track("anbiya-shaarawi", n) for n, ep in enumerate(sh["episodes"], 1)
                  if any(norm(k) in norm(ep.get("t", "")) for k in e.get("sharawi", []))]
        prophets.append({"id": e["id"], "ar": e["ar"], "story": e["story"], "audio": tracks, "quiz": extra.get("quiz", {}).get(e["id"])})
    out = {
        "version": 1,
        "groups": cfg["groups"],
        "books": {k: {kk: v[kk] for kk in ("ar", "author", "publisher", "en")} | {"url": f"https://shamela.ws/book/{v['turath']}"} for k, v in books.items()},
        "tenHadith": cfg.get("tenHadith"),
        "stories": stories,
        "sunnah": sunnah,
        "prophets": prophets,
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(out, ensure_ascii=False, separators=(",", ":")))
    print(f"wrote {OUT.relative_to(ROOT)}: {len(stories)} stories, {OUT.stat().st_size // 1024} KB")


if __name__ == "__main__":
    build()
