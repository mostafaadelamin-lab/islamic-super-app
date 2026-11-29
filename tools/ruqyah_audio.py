#!/usr/bin/env python3
"""Assembles one recording for ruqyah lists that have no single published one (owner 2026-11-29):
Mishary Alafasy's verse recitation (everyayah.com, the reciter the app already uses) + the Hisn al-Muslim
recordings of the duas (hisnmuslim.com). Nothing is re-recorded or changed: files are only joined.

  python3 tools/ruqyah_audio.py OUT_DIR   # writes OUT_DIR/made/<id>.mp3 and content/ruqyah/made-audio.json
Upload OUT_DIR/* to rattilwasalli.com/ruqyah-audio/ (with the Habashi files in habashi/).
"""
import json, os, subprocess, sys, tempfile, urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
EVERY = 'https://everyayah.com/data/Alafasy_128kbps/{s:03d}{a:03d}.mp3'
HISN = 'https://www.hisnmuslim.com/audio/ar/{id}.mp3'
BY = 'مشاري العفاسي (الآيات) وتسجيلات حصن المسلم (الأدعية)'


def q(s, a, b, n=1):
    out = []
    for _ in range(n):
        if a == 1 and s not in (1, 9):
            out.append(EVERY.format(s=1, a=1))  # the basmala before a whole surah
        out += [EVERY.format(s=s, a=x) for x in range(a, b + 1)]
    return out


def h(i):
    return [HISN.format(id=i)]


LISTS = {
    'kids-short': h(146) + q(112, 1, 4, 3) + q(113, 1, 5, 3) + q(114, 1, 6, 3),
    'kids-full': h(146) + q(1, 1, 7) + q(2, 255, 255) + q(2, 285, 286) + q(112, 1, 4) + q(113, 1, 5) + q(114, 1, 6),
    'ibnbaz': q(1, 1, 7) + q(2, 255, 255) + q(7, 117, 119) + q(10, 79, 82) + q(20, 65, 69) + q(109, 1, 6)
              + q(112, 1, 4, 3) + q(113, 1, 5, 3) + q(114, 1, 6, 3),
    'jamia': q(2, 255, 255) + q(7, 117, 122) + q(10, 79, 82) + q(20, 65, 70) + q(109, 1, 6) + q(112, 1, 4)
             + q(113, 1, 5) + q(114, 1, 6) + q(1, 1, 7) + q(2, 255, 255) + q(2, 285, 286)
             + q(112, 1, 4, 3) + q(113, 1, 5, 3) + q(114, 1, 6, 3) + h(148) + h(243),
}


def main():
    out = Path(sys.argv[1]); (out / 'made').mkdir(parents=True, exist_ok=True)
    cache = Path(tempfile.gettempdir()) / 'ruqyah-audio-cache'; cache.mkdir(exist_ok=True)
    meta = {}
    for key, urls in LISTS.items():
        files = []
        for u in urls:
            f = cache / u.split('//', 1)[1].replace('/', '_')
            if not f.exists():
                req = urllib.request.Request(u, headers={'User-Agent': 'Mozilla/5.0'})
                f.write_bytes(urllib.request.urlopen(req, timeout=60).read())
            w = f.with_suffix('.wav')  # every part decoded to one format first (hisnmuslim files are 24 kHz)
            if not w.exists():
                subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(f), '-ac', '1', '-ar', '44100', str(w)], check=True)
            files.append(w)
        lst = cache / f'{key}.txt'
        lst.write_text(''.join(f"file '{f}'\n" for f in files))
        dst = out / 'made' / f'{key}.mp3'
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'concat', '-safe', '0', '-i', str(lst),
                        '-ac', '1', '-ar', '44100', '-b:a', '64k', '-map_metadata', '-1', str(dst)], check=True)
        sec = float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0',
                                    str(dst)], capture_output=True, text=True, check=True).stdout)
        meta[key] = {'file': f'made/{key}.mp3', 'bytes': dst.stat().st_size, 'seconds': round(sec), 'by': BY}
        print(key, len(files), 'parts', round(sec), 's')
    (ROOT / 'content/ruqyah/made-audio.json').write_text(json.dumps(meta, ensure_ascii=False, indent=1) + '\n')


if __name__ == '__main__':
    main()
