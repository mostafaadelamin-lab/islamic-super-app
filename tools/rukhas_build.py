#!/usr/bin/env python3
"""Build «الرُّخَص الشرعية» content from Ibn Baz fatwas (binbaz.org.sa).

Text is NEVER written by us: every question/answer/footnote is copied verbatim
from the fatwa page. Only the grouping (sections/topics) and topic titles are ours.

  python3 tools/rukhas_build.py --fetch   # download missing fatwas into content/rukhas/upstream/
  python3 tools/rukhas_build.py           # rebuild content/rukhas/dist/rukhas.v1.json (+ app asset)
  python3 tools/rukhas_build.py --check   # fail if dist is stale
"""
import html, json, re, subprocess, sys, urllib.parse
from html.parser import HTMLParser
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / 'content/rukhas/rukhas.src.json'
UP = ROOT / 'content/rukhas/upstream'
DIST = ROOT / 'content/rukhas/dist/rukhas.v1.json'
APP = ROOT / 'apps/mobile/assets/content/rukhas.v1.json'

# binbaz.org.sa writes honorifics as glyphs of the AGA Arabesque font
# (https://binbaz.org.sa/fonts/Arabesque.ttf); glyphs checked by rendering the font.
ARABESQUE = {
    '': 'سبحانه وتعالى',
    '': 'عز وجل',
    '': 'رضي الله عنه',
    '': 'رضي الله عنهم',
}


class FatwaParser(HTMLParser):
    """Collects h1 title, h2 question, articleBody runs and footnotes."""

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.stack = []          # open tags with roles
        self.title = ''
        self.question = []       # runs
        self.paras = [[]]        # answer paragraphs -> runs
        self.notes = []
        self.crumbs = []
        self.mode = None         # 'title' | 'q' | 'a' | 'fn' | 'crumb'
        self.kind = None         # current span kind
        self.depth = 0
        self.mode_depth = None
        self.in_li = False
        self.skip = 0

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        cls = a.get('class') or ''
        self.depth += 1
        if tag in ('script', 'style'):
            self.skip += 1
        if tag == 'ol' and 'breadcrumb' in cls:
            self.mode, self.mode_depth = 'crumb', self.depth
        elif self.mode == 'crumb' and tag == 'li':
            self.crumbs.append('')
        elif tag == 'h1' and 'article-title' in cls and not self.title:
            self.mode, self.mode_depth = 'title', self.depth
        elif tag == 'h2' and 'article-title__question' in cls:
            self.mode, self.mode_depth = 'q', self.depth
        elif tag == 'div' and a.get('itemprop') == 'articleBody':
            self.mode, self.mode_depth = 'a', self.depth
        elif tag == 'section' and 'footnotes' in cls and self.mode == 'a':
            self.mode = 'fn'
        elif self.mode == 'fn' and tag == 'li':
            self.notes.append('')
        elif self.mode in ('q', 'a'):
            if tag == 'span' and cls in ('aaya', 'hadith', 'arabisque'):
                self.kind = cls
            elif tag == 'sup':
                self.kind = 'fn'
            elif tag in ('br', 'p') and self.mode == 'a':
                self._newpara()
            elif tag == 'div' and self.mode == 'a' and self.paras[-1]:
                self._newpara()
        if tag == 'br':
            self.depth -= 1

    def handle_startendtag(self, tag, attrs):
        if tag == 'br' and self.mode == 'a':
            self._newpara()

    def _newpara(self):
        if self.paras[-1]:
            self.paras.append([])

    def handle_endtag(self, tag):
        if tag in ('script', 'style'):
            self.skip -= 1
        if tag in ('span', 'sup') and self.kind:
            self.kind = None
        if tag in ('p', 'div') and self.mode == 'a':
            self._newpara()
        if self.mode_depth is not None and self.depth == self.mode_depth and self.mode in ('title', 'q', 'a', 'fn', 'crumb'):
            if self.mode != 'fn' or tag == 'div':
                self.mode, self.mode_depth = None, None
        self.depth -= 1

    def handle_data(self, data):
        if self.skip:
            return
        if self.mode == 'crumb' and self.crumbs:
            self.crumbs[-1] += data
        elif self.mode == 'title':
            self.title += data
        elif self.mode == 'fn' and self.notes:
            self.notes[-1] += data
        elif self.mode in ('q', 'a'):
            runs = self.question if self.mode == 'q' else self.paras[-1]
            kind = self.kind
            if kind == 'arabisque':
                text = ''.join(ARABESQUE.get(ch, ch) for ch in data)
                unknown = [c for c in data if 0xE000 <= ord(c) <= 0xF8FF and c not in ARABESQUE]
                if unknown:
                    raise SystemExit(f'unknown arabesque glyph {hex(ord(unknown[0]))}')
                runs.append({'t': text, 'k': 'hon'})
                return
            if kind == 'fn':
                n = re.sub(r'\D', '', data)
                if n:
                    runs.append({'k': 'fn', 'n': int(n)})
                return
            if runs and runs[-1].get('k') == kind and 't' in runs[-1]:
                runs[-1]['t'] += data
            else:
                r = {'t': data}
                if kind:
                    r['k'] = kind
                runs.append(r)


def clean_runs(runs, strip_label):
    out = []
    for r in runs:
        if 't' in r:
            t = r['t'].replace('\xa0', ' ')
            t = re.sub(r'[ \t\r\n]+', ' ', t)
            r = {**r, 't': t}
        out.append(r)
    # drop the "السؤال:" / "الجواب:" label (page label, not fatwa text)
    while out and 't' in out[0] and not out[0].get('k'):
        s = out[0]['t'].lstrip()
        if s.startswith(strip_label):
            s = s[len(strip_label):]
        out[0] = {**out[0], 't': s.lstrip()}
        if out[0]['t']:
            break
        out.pop(0)
        strip_label = ''
    if out and 't' in out[-1] and not out[-1].get('k'):
        out[-1] = {**out[-1], 't': out[-1]['t'].rstrip()}
        if not out[-1]['t']:
            out.pop()
    # merge adjacent plain runs
    merged = []
    for r in out:
        if merged and 't' in r and 't' in merged[-1] and r.get('k') == merged[-1].get('k') and r.get('k') is None:
            merged[-1] = {'t': merged[-1]['t'] + r['t']}
        else:
            merged.append(r)
    return merged


def plain(runs):
    return ''.join(r.get('t', '') for r in runs)


def parse(page, url):
    p = FatwaParser()
    p.feed(page)
    q = clean_runs(p.question, 'السؤال:')
    paras = [clean_runs(x, 'الجواب:') for x in p.paras]
    # first answer paragraph may carry the label too
    paras = [x for x in paras if plain(x).strip() or any(r.get('k') == 'fn' for r in x)]
    if paras:
        paras[0] = clean_runs(paras[0], 'الجواب:')
    audio = re.findall(r'https?://files\.zadapps\.info/[^"\'\s<>]+\.mp3', page)
    crumbs = [c.strip() for c in p.crumbs if c.strip()]
    collection = crumbs[0] if len(crumbs) >= 2 else ''
    notes = [re.sub(r'\s+', ' ', n.replace('\xa0', ' ')).strip() for n in p.notes]
    if not q or not paras:
        raise SystemExit(f'parse failed for {url}')
    return {
        'url': url,
        'title': p.title.strip(),
        'collection': collection,
        'audio': audio[0] if audio else None,
        'question': q,
        'answer': paras,
        'notes': notes,
    }


def fetch(fid, url):
    out = UP / f'binbaz-{fid}.json'
    if out.exists():
        return
    page = subprocess.run(['curl', '-sL', '-m', '60', url], capture_output=True, text=True, check=True).stdout
    canon = re.search(r'<link rel="canonical" href="([^"]+)"', page)
    if not canon or f'/fatwas/{fid}/' not in canon.group(1):
        raise SystemExit(f'{fid}: page did not resolve to the fatwa ({url})')
    data = parse(page, canon.group(1))
    data['id'] = fid
    out.write_text(json.dumps(data, ensure_ascii=False, indent=1) + '\n')
    print('fetched', fid, data['title'])


def build():
    src = json.loads(SRC.read_text())
    sections = []
    used = {}
    for sec in src['sections']:
        topics = []
        for t in sec['topics']:
            fatwas = []
            for ref in t['fatwas']:
                fid = ref['id']
                d = json.loads((UP / f'binbaz-{fid}.json').read_text())
                used[fid] = True
                fatwas.append({
                    'id': fid,
                    'title': d['title'],
                    'question': d['question'],
                    'answer': d['answer'],
                    'notes': d['notes'],
                    'collection': d['collection'],
                    'url': d['url'],
                    'audio': d['audio'],
                })
            topics.append({'id': t['id'], 'icon': t['icon'], 'titleAr': t['titleAr'], 'titleEn': t['titleEn'],
                           'subAr': t['subAr'], 'subEn': t['subEn'], 'fatwas': fatwas})
        sections.append({'id': sec['id'], 'icon': sec['icon'], 'titleAr': sec['titleAr'], 'titleEn': sec['titleEn'],
                         'subAr': sec['subAr'], 'subEn': sec['subEn'], 'topics': topics})
    out = {
        'version': 1,
        'source': src['source'],
        'sections': sections,
    }
    return json.dumps(out, ensure_ascii=False, separators=(',', ':')) + '\n'


def main():
    args = sys.argv[1:]
    src = json.loads(SRC.read_text())
    if '--fetch' in args:
        UP.mkdir(parents=True, exist_ok=True)
        for sec in src['sections']:
            for t in sec['topics']:
                for ref in t['fatwas']:
                    fetch(ref['id'], ref['url'])
    text = build()
    if '--check' in args:
        for f in (DIST, APP):
            if not f.exists() or f.read_text() != text:
                raise SystemExit(f'{f} is stale: run python3 tools/rukhas_build.py')
        print('rukhas: dist up to date')
        return
    DIST.parent.mkdir(parents=True, exist_ok=True)
    for f in (DIST, APP):
        f.write_text(text)
    print('wrote', DIST, len(text), 'bytes')


if __name__ == '__main__':
    main()
