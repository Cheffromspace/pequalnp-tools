#!/usr/bin/env python3
"""settled.py <unit>: token-free, read-only. Prints ONE line "<release reason> <why>" when working the unit would be
fruitless because it is already settled, else prints nothing. Our round script ran it before any other screen rule
(SCREENING.md, deal policy step 0).
  - a proof file for the unit is on upstream main                    -> other
  - a pull request titled exactly <unit> is MERGED, or has an ACCEPTED checker comment, OPEN or CLOSED (the lander closes
    accepted ones), by anyone                                        -> other
  - its negated twin (neighbour number whose title is the same claim with "It is false that: " / "False: " added or
    removed, or whose statement is "¬" + ours) is settled the same way -> statement_seems_false
Reads GitHub with gh and the desk with curl (python urllib gets 403). Any read error counts as "not settled".
"""
import json, os, re, subprocess, sys

REPO = 'open-goat/pequalnp-proofs'
LAB_DIR = os.environ.get('LAB_DIR') or os.path.dirname(os.path.abspath(__file__))
CLONE = os.environ.get('PNP_CLONE') or os.path.join(LAB_DIR, 'pequalnp-proofs')

def sh(argv, t=40):
    try: return subprocess.run(argv, capture_output=True, text=True, timeout=t).stdout
    except Exception: return ''

def row(u):
    try: g = json.loads(sh(['curl', '-s', '-m', '20', 'https://pequalnp.com/desk/row?gap=' + u])).get('gaps') or []
    except Exception: return {}
    return g[0] if g else {}

def proof_names(u):                # files that settle unit u: its proof L_<p>_<n>.lean or a value file V_<p>_<n>__k<k>.lean
    m = re.match(r'L-([a-z]+)-(\d+)$', u)
    if not m: return None
    base = '%s_%s' % m.groups()
    return re.compile(r'(^|/)(L_%s\.lean|V_%s__k\d+\.lean)$' % (base, base))

def on_main(u):
    rx = proof_names(u)
    if not rx: return ''
    m = re.match(r'L-([a-z]+)-(\d+)$', u)
    f = 'L_%s_%s.lean' % m.groups()
    if sh(['gh', 'api', 'repos/%s/contents/lean/PEqualNP/Outside/%s' % (REPO, f), '-q', '.name']).strip() == f: return f
    # value files have a k suffix: list matching names from the local clone's upstream/main (fetched at session start)
    out = sh(['git', '-C', CLONE, 'ls-tree', '--name-only', 'upstream/main',
              'lean/PEqualNP/Outside/V_%s_%s__k' % m.groups()])
    hits = [x for x in out.split() if rx.search(x)]
    if not hits:   # the clone may be stale: ask GitHub's code search as a fallback (read-only)
        out = sh(['gh', 'api', '-X', 'GET', 'search/code', '-f', 'q=repo:%s filename:V_%s_%s__k' % ((REPO,) + m.groups()), '-q', '.items[].path'])
        hits = [x for x in out.split() if rx.search(x)]
    return hits[0].split('/')[-1] if hits else ''

def accepted_pr(u):
    try: prs = json.loads(sh(['gh', 'pr', 'list', '-R', REPO, '--state', 'all', '--search', u + ' in:title',
                              '--json', 'number,title,state', '--limit', '30']) or '[]')
    except Exception: return ''
    rx = proof_names(u)
    for p in prs:
        if p.get('title') != u: continue
        # backfill review 2026-12-04: a PR titled with the unit may add only a reduction R_<id>_<n>.lean; count it only
        # if it adds the unit's own proof file (L_<id>.lean or V_<id>__k<k>.lean)
        files = sh(['gh', 'pr', 'view', str(p['number']), '-R', REPO, '--json', 'files', '-q', '.files[].path']).split()
        if not rx or not any(rx.search(x) for x in files): continue
        if p['state'] == 'MERGED': return '#%d merged' % p['number']
        if p['state'] in ('CLOSED', 'OPEN'):   # a checker-ACCEPTED PR settles it, merged or not
            body = sh(['gh', 'pr', 'view', str(p['number']), '-R', REPO, '--json', 'comments', '-q', '.comments[].body'])
            if re.search(r'\*\*ACCEPTED\*\*|^ACCEPTED\b', body, re.M): return '#%d %s, checker ACCEPTED' % (p['number'], p['state'].lower())
    return ''

def settled(u):
    f = on_main(u)
    if f: return 'proof on main (%s)' % f
    a = accepted_pr(u)
    return ('PR ' + a) if a else ''

def norm_title(t):
    t = re.sub(r'\s+', ' ', t or '').strip()
    return re.sub(r'^(It is false that: |False: )', '', t)

def norm_stmt(s):
    s = re.sub(r'\s+', '', s or '')
    return s

def is_twin(me, other):
    tm, to = (me.get('title') or ''), (other.get('title') or '')
    if tm and to and tm != to and norm_title(tm) == norm_title(to): return True
    sm, so = norm_stmt(me.get('statement')), norm_stmt(other.get('statement'))
    if sm and so:
        for a, b in ((sm, so), (so, sm)):
            if a.startswith('¬') and a[1:].strip('()') == b.strip('()'): return True
    return False

def main_stmt(t):                  # statement of a unit whose proof is on main (settled units leave the desk row)
    m = re.match(r'L-([a-z]+)-(\d+)$', t)
    if not m: return {}
    f = 'L_%s_%s' % m.groups()
    src = sh(['gh', 'api', '-H', 'Accept: application/vnd.github.raw', 'repos/%s/contents/lean/PEqualNP/Outside/%s.lean' % (REPO, f)])
    mm = re.search(r'theorem\s+PEqualNP\.Outside\.%s\s*:(.*?):=\s*by' % f, src, re.S)
    return {'statement': mm.group(1)} if mm else {}

def main(u):
    why = settled(u)
    if why: print('other already settled: ' + why); return
    m = re.match(r'(L-[a-z]+-)(\d+)$', u)
    if not m: return
    me = row(u)
    if not me.get('statement'):
        try: me = json.load(open(os.path.join(CLONE, '.pnp', '%s.json' % u)))['gap']
        except Exception: pass
    for k in (int(m.group(2)) - 1, int(m.group(2)) + 1):
        t = m.group(1) + str(k); o = row(t) or main_stmt(t)
        if o and is_twin(me, o):
            w = settled(t)
            if w: print('statement_seems_false twin %s settled: %s' % (t, w)); return

if __name__ == '__main__':
    if len(sys.argv) != 2: sys.exit('usage: settled.py <unit>')
    main(sys.argv[1])
