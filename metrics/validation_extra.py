#!/usr/bin/env python3
"""
validation_extra.py — supplementary validation for the god-cluster calibration
(Section 5.5 of the manuscript). Reproduces, for either corpus:

  (1) the "dominance triad" automatic god-term detector
      = ubiquity (DF >= threshold)  AND  query-match  AND  top betweenness percentile
  (2) the placebo-ablation specificity check (remove a legitimate frequent term)
  (3) full vs fractional counting comparison (Perianes-Rodriguez et al., 2016)

Reuses cooccurrence_metrics.py (Corpus 1) and build_corpus2.py (Corpus 2).
Deterministic (seed 42). Requires pyreadr, python-igraph, numpy.
"""
import itertools, random
from collections import Counter
import igraph as ig
import cooccurrence_metrics as cm

QUERY = {
 "corpus1": "heavy metal toxic metal trace element chromium nickel zinc cyanide clay bentonite "
            "montmorillonite smectite organoclay adsorption adsorb sorption remediation removal "
            "decontamination water treatment",
 "corpus2": "corporate social responsibility csr corporate citizenship corporate social performance "
            "corporate sustainability corporate responsibility",
}

def build(docs, thr=25, emin=3, frac=False):
    df = Counter()
    for d in docs: df.update(d)
    sel = [t for t, c in df.items() if c >= thr]; ss = set(sel); occ = {t: df[t] for t in sel}
    full, frc = Counter(), Counter()
    for d in docs:
        tt = [t for t in d if t in ss]; k = len(tt)
        if k < 2: continue
        w = 1.0 / (k - 1)
        for a, b in itertools.combinations(sorted(tt), 2):
            full[(a, b)] += 1; frc[(a, b)] += w
    keep = [e for e, v in full.items() if v >= emin]
    weights = frc if frac else full
    tot = sum(weights[e] for e in keep)
    idx = {t: i for i, t in enumerate(sel)}
    g = ig.Graph(n=len(sel), edges=[(idx[a], idx[b]) for (a, b) in keep])
    g.vs["name"] = sel
    g.es["weight"] = [(2 * tot * weights[e]) / (occ[e[0]] * occ[e[1]]) for e in keep]
    g.es["raw"] = [full[e] for e in keep]
    return g, df, len(docs)

def report(g, seed=42):
    random.seed(seed)
    try: ig.set_random_number_generator(random)
    except Exception: pass
    lv = g.community_multilevel(weights=g.es["weight"]); s = sorted(lv.sizes(), reverse=True)
    btw = g.betweenness(weights=[1.0 / w for w in g.es["raw"]])
    bridges = [t for t, _ in sorted(zip(g.vs["name"], btw), key=lambda x: -x[1])]
    return round(g.modularity(lv, weights=g.es["weight"]), 4), round(100 * s[0] / g.vcount(), 1), bridges, dict(zip(g.vs["name"], btw))

def triad(df, N, btw, query, thr=0.25, pct=95):
    cut = sorted(btw.values())[int(pct / 100 * len(btw))]
    flagged = []
    for t, c in df.items():
        ubiq = c / N >= thr
        inq = (t in query) or (t.split()[0] in query.split() and t.split()[-1] in query.split())
        hub = btw.get(t, 0) >= cut
        if ubiq and inq and hub:
            flagged.append(t)
    return flagged

def analyse(name, docs, query, placebo):
    print(f"\n========== {name} ==========")
    gF, df, N = build(docs, frac=False)
    Qf, domf, brF, btw = report(gF)
    gX, _, _ = build(docs, frac=True); Qx, domx, brX, _ = report(gX)
    print(f"top DF: " + " | ".join(f"{t}={100*c/N:.1f}%" for t, c in df.most_common(5)))
    print(f"TRIAD auto-detected god term(s): {triad(df, N, btw, query)}")
    print(f"FULL counting : Q={Qf} dom={domf}% bridges={brF[:5]}")
    print(f"FRACTIONAL    : Q={Qx} dom={domx}% bridges={brX[:5]}")
    # placebo: remove a legitimate frequent term instead of the god term
    pdocs = [[t for t in d if t != placebo] for d in docs]; pdocs = [d for d in pdocs if d]
    gP, _, _ = build(pdocs); _, _, brP, _ = report(gP)
    print(f"PLACEBO (-{placebo}) bridges={brP[:5]}  (god term should still dominate)")

if __name__ == "__main__":
    import glob, build_corpus2 as b2
    c1 = cm.load_docs("DATASET_ANALISIS_FINAL.RData", "ID")  # Corpus 1 'before' dataset
    analyse("CORPUS 1 (clay-metal)", c1, QUERY["corpus1"], placebo="lead")
    wos = b2.parse_wos(sorted(glob.glob("wos_csr_2024_*.txt")))
    sco = b2.parse_scopus("scopus_csr_2024.csv")
    c2 = [sorted(r["kws"]) for r in b2.dedup(wos + sco) if r["kws"]]
    analyse("CORPUS 2 (CSR)", c2, QUERY["corpus2"], placebo="performance")
