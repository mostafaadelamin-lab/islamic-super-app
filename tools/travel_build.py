#!/usr/bin/env python3
"""Build the texts of «دعاء الركوب» in the car and the traveller's notice (owner 2026-11-29).

Nothing here is written by us. Every text is copied from a published source already in the repo:
  * the riding / travel / return duas: «حصن المسلم» as hisnmuslim.com publishes it with its recordings
    (content/adhkar/hisnmuslim-audio-source.json, recordings 206 / 207 / 217, bundled in
    apps/mobile/assets/audio/travel/ so the car plays them without internet);
  * the hadith «صدقة تصدق الله بها عليكم»: Sahih Muslim 686 from content/hadith/dist (sunnah.com numbering),
    the chain of narrators before the Companion left out;
  * the simple explanation and the distance (about 80 km): Ibn Baz fatwas already in «الرخص الشرعية»
    (content/rukhas/upstream/binbaz-*.json), referenced by id; the app and the website read their text there.
Only titles and the grouping are ours.

  python3 tools/travel_build.py           # write content/travel/travel.v1.json (+ app asset)
  python3 tools/travel_build.py --check   # fail if it is stale or a source text changed
"""
import json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DIST = ROOT / 'content/travel/travel.v1.json'
APP = ROOT / 'apps/mobile/assets/content/travel.v1.json'
HISN = ROOT / 'content/adhkar/hisnmuslim-audio-source.json'
HADITH = ROOT / 'content/hadith/dist'
RUKHAS = ROOT / 'content/rukhas/upstream'

# (id, hisnmuslim recording, titles, sources as [book, dataset index]) — the indexes are checked below
# against the sunnah.com numbers shown to the reader.
DUAS = [
    ('ride', 206, 'دعاء الركوب', 'Dua for riding', [('abudawud', 2603, '2602'), ('tirmidhi', 3530, '3446')]),
    ('travel', 207, 'دعاء السفر', 'Dua for travelling', [('muslim', 3244, '1342')]),
    ('return', 217, 'دعاء الرجوع من السفر', 'Dua on returning', [('bukhari', 1729, '1797'), ('muslim', 3247, '1344a')]),
]
BOOK_AR = {'abudawud': 'أبو داود', 'tirmidhi': 'الترمذي', 'muslim': 'مسلم', 'bukhari': 'البخاري'}
BOOK_EN = {'abudawud': 'Abu Dawud', 'tirmidhi': 'al-Tirmidhi', 'muslim': 'Muslim', 'bukhari': 'al-Bukhari'}

# Sahih Muslim 686: «صدقة تصدق الله بها عليكم فاقبلوا صدقته».
HADITH_REF = ('muslim', 1559, '686a')
HADITH_FROM = 'عَنْ يَعْلَى'

# Ibn Baz: 10143 = the distance (about 80 km) and what shortening is; 21301 = combining while on the road.
EXPLAIN = [10143, 21301]
DISTANCE_FATWA = 10143
DISTANCE_KM = 80
# The rukhas topics the traveller page links to (content/rukhas/rukhas.src.json).
TOPICS = ['qasr', 'jam', 'distance', 'travel-fast', 'vehicle', 'jumuah']

AR_DIGITS = str.maketrans('0123456789', '٠١٢٣٤٥٦٧٨٩')


def hadith(book, n):
    chunk = (n - 1) // 500
    d = json.loads((HADITH / book / f'{chunk}.json').read_text())
    return d['ahadith'][n - d['from']]


def ref(book, n):
    return json.loads((HADITH / book / 'refs.json').read_text())['refs'][n - 1]


def clean(s):
    # Only marks of the digital edition (right-to-left marks, doubled spaces) go; letters are not touched.
    return re.sub(r'\s+', ' ', s.replace('‏', '').replace('‎', '')).strip()


def label(srcs, ar):
    names = BOOK_AR if ar else BOOK_EN
    parts = []
    for book, _, num in srcs:
        num = re.sub(r'[a-z]$', '', num)
        parts.append(f'{names[book]} ({num.translate(AR_DIGITS) if ar else num})')
    if ar:
        return 'رواه ' + ' و'.join(parts)
    return 'Narrated by ' + ' and '.join(parts)


def build():
    hisn = {it['id']: (ch, it) for ch in json.loads(HISN.read_text()) for it in ch['items']}
    duas = []
    for did, rec, ar, en, srcs in DUAS:
        ch, it = hisn[rec]
        for book, n, num in srcs:
            if ref(book, n) != num:
                raise SystemExit(f'{did}: {book} #{n} is {ref(book, n)}, not {num}')
        duas.append({
            'id': did,
            'titleAr': ar,
            'titleEn': en,
            'text': it['text'],
            'hisnChapter': ch['title'],
            'url': it['audio'].replace('http://', 'https://'),
            'asset': f'assets/audio/travel/{rec}.mp3',
            'sourceAr': label(srcs, True) + ' · حصن المسلم',
            'sourceEn': label(srcs, False) + ' · Hisn al-Muslim',
        })
    book, n, num = HADITH_REF
    if ref(book, n) != num:
        raise SystemExit(f'hadith: {book} #{n} is {ref(book, n)}, not {num}')
    full = clean(hadith(book, n))
    at = full.find(HADITH_FROM)
    if at < 0:
        raise SystemExit('hadith: Companion not found')
    dist = json.loads((RUKHAS / f'binbaz-{DISTANCE_FATWA}.json').read_text())
    if 'بثمانين كيلو' not in json.dumps(dist['answer'], ensure_ascii=False):
        raise SystemExit('distance fatwa no longer says about 80 km')
    out = {
        'version': 1,
        'distanceKm': DISTANCE_KM,
        'distanceFatwa': DISTANCE_FATWA,
        'duas': duas,
        'hadith': {
            'text': full[at:],
            'sourceAr': 'رواه مسلم (٦٨٦)',
            'sourceEn': 'Sahih Muslim 686',
            'url': 'https://sunnah.com/muslim:686a',
        },
        'explain': EXPLAIN,
        'topics': TOPICS,
    }
    return json.dumps(out, ensure_ascii=False, indent=1) + '\n'


def main():
    text = build()
    if '--check' in sys.argv[1:]:
        for f in (DIST, APP):
            if not f.exists() or f.read_text() != text:
                raise SystemExit(f'{f} is stale: run python3 tools/travel_build.py')
        print('travel: up to date')
        return
    for f in (DIST, APP):
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_text(text)
    print('wrote', DIST, len(text), 'bytes')


if __name__ == '__main__':
    main()
