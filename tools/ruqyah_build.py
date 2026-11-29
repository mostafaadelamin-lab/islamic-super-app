#!/usr/bin/env python3
"""Builds the «الرقية الشرعية» section (owner 2026-11-29): content/ruqyah/dist/ruqyah.v1.json + app asset.

Nothing here is written by us:
  * Sheikh Khalid al-Habashi's types: his recordings (alroqya.com, free download) and, for the five that have
    one, the text the owner transcribed from them (upstream/habashi-text.json). Quran passages are kept as
    references only; the app and the site show them from the KFGQPC text.
  * «الرقية الجامعة»: al-Qahtani, «العلاج بالرقى من الكتاب والسنة» (shamela 96469, pp. 19-29), copied.
  * «طريقة علاج السحر»: Ibn Baz, fatwa 2096 (upstream/binbaz-2096.json, copied by tools/rukhas_build.py's parser).
  * Hisn al-Muslim duas: content/adhkar/hisn.json + their hisnmuslim.com recordings.
Audio we assembled (kids, Ibn Baz list, al-Jami'a): tools/ruqyah_audio.py -> content/ruqyah/made-audio.json.

  python3 tools/ruqyah_build.py          # rebuild
  python3 tools/ruqyah_build.py --check  # fail if dist is stale
"""
import json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
from rukhas_build import plain  # noqa: E402

SRC = ROOT / 'content/ruqyah/ruqyah.src.json'
DIST = ROOT / 'content/ruqyah/dist/ruqyah.v1.json'
APP = ROOT / 'apps/mobile/assets/content/ruqyah.v1.json'
MADE = ROOT / 'content/ruqyah/made-audio.json'

QURAN = json.loads((ROOT / 'content/quran/dist/quran.v1.json').read_text())['surahs']
HISN = json.loads((ROOT / 'content/adhkar/hisn.json').read_text(encoding='utf-8'))
HAUDIO = json.loads((ROOT / 'apps/mobile/assets/content/adhkar-audio.v1.json').read_text())


def bare(s):
    """Letters only (no harakat, tatweel, punctuation, spaces): for matching the sheikh's duas to their hadith."""
    return re.sub(r'[^\u0621-\u063A\u0641-\u064A]', '', s)


def check_q(it):
    s, a, b = it['s'], it['from'], it['to']
    if not (1 <= s <= 114 and 1 <= a <= b <= QURAN[s - 1]['ayahCount']):
        raise SystemExit(f'bad ayah range {it}')


def item(it, dua_src=None):
    t = it['t']
    if t == 'q':
        check_q(it)
        return {'t': 'q', 's': it['s'], 'from': it['from'], 'to': it['to'], 'repeat': it.get('repeat', 1)}
    if t == 'p':
        return {'t': 'p', 'text': it['text']}
    if t == 'd':
        out = {'t': 'd', 'repeat': it.get('repeat', 1)}
        if 'hisn' in it:
            c, i = it['hisn']
            out['text'] = it.get('text') or HISN[c][1][i]
            a = HAUDIO['hisn'].get(f'{c}:{i}')
            if a:
                out['audio'] = HAUDIO['base'].replace('{id}', str(a))
        else:
            out['text'] = it['text']
        src = it.get('src')
        if src is None and dua_src is not None:
            src = next((v for k, v in dua_src.items() if bare(out['text']).startswith(bare(k))), 'من دعاء الشيخ')
        out['src'] = src or ''
        return out
    raise SystemExit(f'bad item {it}')


def habashi_text(key, dua_src):
    seg = json.loads((ROOT / 'content/ruqyah/upstream/habashi-text.json').read_text(encoding='utf-8'))[key]
    out = []
    for it in seg:
        if it['t'] == 'd':
            it = {**it, 'text': re.sub(r'^[ً-ْ\s]+', '', it['text'])}  # a stray haraka at line start
        x = item(it, dua_src)
        if it.get('part'):
            x['part'] = True  # the sheikh reads part of this ayah; the whole ayah is shown
        out.append(x)
    return out


def build():
    src = json.loads(SRC.read_text(encoding='utf-8'))
    made = json.loads(MADE.read_text()) if MADE.exists() else {}
    base = src['audioBase']
    h = src['habashi']
    types = []
    for t in h['types']:
        e = {'id': t['id'], 'title': t['title'], 'group': t['group']}
        if 'audio' in t:
            a = t['audio']
            e['audio'] = {'url': base + a['file'], 'bytes': a['bytes'], 'seconds': a['seconds'], 'by': h['by']}
        if 'text' in t:
            e['items'] = habashi_text(t['text'], h['duaSrc'])
        types.append(e)
    bz = json.loads((ROOT / 'content/ruqyah/upstream/binbaz-2096.json').read_text(encoding='utf-8'))
    ss = src['sihrSteps']
    steps = [{'t': 'p', 'text': plain(bz['answer'][i])} for i in ss['paras']]
    steps += [item(x) for x in ss['items']]
    steps.append({'t': 'p', 'text': plain(bz['answer'][ss['tail']])})

    def with_audio(key, page):
        m = made.get(key)
        if m:
            page['audio'] = {'url': base + m['file'], 'bytes': m['bytes'], 'seconds': m['seconds'], 'by': m['by']}
        return page

    out = {
        'schema': 'ruqyah.v1',
        'evidence': [item(x) for x in src['evidence']],
        'groups': src['groups'],
        'habashiNote': h['note'],
        'types': types,
        'books': [
            with_audio('jamia', {'id': 'jamia', 'title': src['qahtani']['title'], 'src': src['qahtani']['src'],
                                 'items': [item(x) for x in src['qahtani']['items']]}),
            {'id': 'sihr-steps', 'title': ss['title'], 'src': ss['src'], 'items': steps},
        ],
        'kids': {'short': with_audio('kids-short', {'id': 'kids-short', 'title': src['kids']['short']['title'],
                                                    'src': src['kids']['short']['src'],
                                                    'items': [item(x) for x in src['kids']['short']['items']]})},
        # Audio assembled for the lists kept in kids.v1.json (Ibn Baz's list, the kids' full ruqyah).
        'madeAudio': {k: {'url': base + v['file'], 'bytes': v['bytes'], 'seconds': v['seconds'], 'by': v['by']}
                      for k, v in made.items() if k in ('ibnbaz', 'kids-full')},
    }
    return json.dumps(out, ensure_ascii=False, separators=(',', ':')) + '\n'


def main():
    txt = build()
    if '--check' in sys.argv:
        if not DIST.exists() or DIST.read_text(encoding='utf-8') != txt:
            raise SystemExit('ruqyah.v1.json is stale: run tools/ruqyah_build.py')
        return
    for p in (DIST, APP):
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(txt, encoding='utf-8')
    print('ruqyah.v1.json', len(txt), 'bytes')


if __name__ == '__main__':
    main()
