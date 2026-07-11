#!/usr/bin/env python3
"""
build_corpus2.py — Corpus 2 (CSR) builder + god-cluster before/after metrics.
Parses WoS plain-text batches + Scopus CSV, merges (Route 1), cascade-deduplicates
(DOI -> normalized title), unifies keywords (DE+ID), and computes the before/after
calibration metrics with the SAME engine as Corpus 1 (cooccurrence_metrics.py).
"""
import csv, re, glob, sys, json, argparse
from collections import Counter
import cooccurrence_metrics as cm   # reuse build_network() + metrics()

def norm_kw(k):
    k = k.strip().lower()
    k = re.sub(r'\s+', ' ', k)
    return k

def norm_title(t):
    return re.sub(r'[^a-z0-9 ]', '', t.lower()).strip()

THES = {
 'corporate social-responsibility':'corporate social responsibility',
 'corporate social responsibility (csr)':'corporate social responsibility',
 'corporate-social-responsibility':'corporate social responsibility',
 'csr':'corporate social responsibility',
 'social-responsibility':'corporate social responsibility',
 'corporate social responsibilities':'corporate social responsibility',
}
def split_kws(s):
    if not s: return []
    return [THES.get(norm_kw(x), norm_kw(x)) for x in s.split(';') if x.strip()]

def parse_wos(paths):
    recs = []
    for path in paths:
        cur, tag = {}, None
        for line in open(path, encoding='utf-8-sig'):
            line = line.rstrip('\n')
            if line.startswith('ER'):
                if cur: recs.append(cur)
                cur, tag = {}, None; continue
            if line.startswith('EF'): break
            if len(line) > 2 and line[2] == ' ' and line[:2] != '  ':
                tag = line[:2]
                cur[tag] = (cur.get(tag, '') + (' ' if tag in cur else '') + line[3:].strip())
            elif line.startswith('   ') and tag:
                cur[tag] = cur.get(tag, '') + ' ' + line.strip()
    out = []
    for r in recs:
        kws = split_kws(r.get('DE', '')) + split_kws(r.get('ID', ''))
        out.append({'doi': r.get('DI', '').strip().lower(),
                    'title': norm_title(r.get('TI', '')),
                    'kws': set(kws), 'src': 'WoS'})
    return out

def parse_scopus(path):
    out = []
    with open(path, encoding='utf-8-sig', newline='') as f:
        for row in csv.DictReader(f):
            kws = split_kws(row.get('Author Keywords', '')) + split_kws(row.get('Index Keywords', ''))
            out.append({'doi': (row.get('DOI', '') or '').strip().lower(),
                        'title': norm_title(row.get('Title', '') or ''),
                        'kws': set(kws), 'src': 'Scopus'})
    return out

def dedup(records):
    """Cascade: drop duplicate non-empty DOIs, then duplicate titles (mirrors 02_Fusion.R)."""
    seen_doi, seen_title, keep = set(), set(), []
    for r in records:
        if r['doi'] and r['doi'] in seen_doi: continue
        if r['title'] and r['title'] in seen_title: continue
        keep.append(r)
        if r['doi']: seen_doi.add(r['doi'])
        if r['title']: seen_title.add(r['title'])
    return keep

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--scopus', default='scopus_csr_2024.csv')
    ap.add_argument('--wos-glob', default='wos_csr_2024_*.txt')
    ap.add_argument('--god', nargs='*', default=[], help='god terms to remove (lowercase)')
    ap.add_argument('--min-occ', type=int, default=25)
    ap.add_argument('--edge-min', type=int, default=3)
    ap.add_argument('--seed', type=int, default=42)
    a = ap.parse_args()

    wos = parse_wos(sorted(glob.glob(a.wos_glob)))
    sco = parse_scopus(a.scopus)
    print(f"WoS parsed: {len(wos)} | Scopus parsed: {len(sco)} | merged raw: {len(wos)+len(sco)}")
    merged = dedup(wos + sco)
    print(f"After cascade dedup (DOI -> title): {len(merged)} unique records")

    docs_before = [sorted(r['kws']) for r in merged if r['kws']]
    print(f"Records with >=1 keyword: {len(docs_before)}")

    df = Counter()
    for d in docs_before: df.update(d)
    print(f"\nTop 30 keywords (document frequency) in merged corpus (N={len(docs_before)}):")
    for t, c in df.most_common(30):
        print(f"  {c:5d}  ({100*c/len(docs_before):5.2f}%)  {t}")

    if not a.god:
        print("\n(no --god terms given; inspect the list above and re-run with --god '<term>' ...)")
        return

    god = [g.lower() for g in a.god]
    print(f"\n=== Calibration: removing god terms {god} ===")
    for g in god:
        print(f"  '{g}': {df.get(g,0)} docs ({100*df.get(g,0)/len(docs_before):.2f}%)")
    docs_after = []
    for d in docs_before:
        kept = [t for t in d if t not in god]
        if kept: docs_after.append(kept)
    print(f"  emptied records removed: {len(docs_before)-len(docs_after)} | calibrated N: {len(docs_after)}")

    def block(tag, docs):
        g = cm.build_network(docs, a.min_occ, a.edge_min)
        m = cm.metrics(g, a.seed); m['documents'] = len(docs)
        print(f"\n--- {tag} ---")
        for k in ['documents','nodes','edges','density','modularity_louvain','modularity_walktrap',
                  'n_communities_louvain','dominant_community_share_louvain','community_sizes_louvain']:
            print(f"   {k:30s}: {m[k]}")
        print(f"   {'bridge_terms':30s}: {', '.join(m['bridge_terms'])}")
        return m

    out = {'params': {'min_occ': a.min_occ, 'edge_min': a.edge_min, 'seed': a.seed, 'god': god},
           'n_wos': len(wos), 'n_scopus': len(sco), 'n_merged': len(merged),
           'before': block('BEFORE calibration', docs_before),
           'after':  block('AFTER calibration', docs_after)}
    json.dump(out, open('corpus2_metrics.json', 'w'), indent=2)
    print("\nSaved corpus2_metrics.json")

if __name__ == '__main__':
    main()
