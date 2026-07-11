#!/usr/bin/env python3
"""
cooccurrence_metrics.py
-----------------------
Reproducible before/after "god-cluster" calibration metrics for science mapping.

Builds a keyword co-occurrence network from a bibliometrix 'M' object stored in an
.RData file (field ID = unified keywords, ';'-separated) and reports the structural
metrics used in the manuscript's Table 3:

    - network nodes / edges / density
    - Newman modularity Q (Louvain primary, seeded; Walktrap deterministic robustness)
    - number and size of communities
    - dominant-community share (largest community / nodes)
    - top bridge terms (highest betweenness centrality)

Edges are weighted by association strength (van Eck & Waltman, 2009). The SAME
parameters are applied to the 'before' (pre-calibration) and 'after' (calibrated)
datasets so the comparison is fair. Louvain's RNG is seeded for reproducibility.

Verified reference run (Corpus 1, AFTER calibration; min-occ=25, edge-min=3, seed=42):
    nodes=654, edges=28301, density=0.133;
    Louvain Q=0.324, 7 communities, dominant-community share=26.8%;
    Walktrap Q=0.269 (deterministic robustness).

Usage:
    python cooccurrence_metrics.py --after  AFTER.RData
    python cooccurrence_metrics.py --before BEFORE.RData --after AFTER.RData \
                                   --min-occ 25 --edge-min 3 --seed 42 --field ID

Requirements: pyreadr, python-igraph
"""
import argparse, itertools, json, random, sys
from collections import Counter

try:
    import pyreadr
    import igraph as ig
except ImportError as e:
    sys.exit("Missing dependency: pip install pyreadr python-igraph  (%s)" % e)


def load_docs(path, field="ID"):
    """Return list of per-document unique term lists from a bibliometrix .RData."""
    res = pyreadr.read_r(path)
    M = next(iter(res.values()))  # first data frame object in the file
    if field not in M.columns:
        sys.exit("Field %r not found. Available: %s" % (field, list(M.columns)[:20]))
    docs = []
    for s in M[field].dropna():
        terms = sorted({t.strip() for t in str(s).split(";") if t.strip()})
        if terms:
            docs.append(terms)
    return docs


def build_network(docs, min_occ, edge_min):
    df = Counter()
    for d in docs:
        df.update(d)
    sel = [t for t, c in df.items() if c >= min_occ]
    selset, occ = set(sel), {t: df[t] for t in sel}
    co = Counter()
    for d in docs:
        terms = [t for t in d if t in selset]
        for a, b in itertools.combinations(sorted(terms), 2):
            co[(a, b)] += 1
    co = {k: v for k, v in co.items() if v >= edge_min}
    totC = sum(co.values())
    idx = {t: i for i, t in enumerate(sel)}
    edges, assoc, raw = [], [], []
    for (a, b), c in co.items():
        edges.append((idx[a], idx[b]))
        assoc.append((2 * totC * c) / (occ[a] * occ[b]))  # association strength
        raw.append(c)
    g = ig.Graph(n=len(sel), edges=edges)
    g.vs["name"] = sel
    g.es["weight"] = assoc
    g.es["raw"] = raw
    return g


def metrics(g, seed=42):
    # Louvain is stochastic: seed igraph's RNG so the partition is reproducible.
    random.seed(seed)
    try:
        ig.set_random_number_generator(random)
    except Exception:
        pass
    lv = g.community_multilevel(weights=g.es["weight"])            # Louvain (seeded)
    wt = g.community_walktrap(weights=g.es["weight"], steps=4).as_clustering()  # deterministic
    s_lv = sorted(lv.sizes(), reverse=True)
    s_wt = sorted(wt.sizes(), reverse=True)
    dist = [1.0 / w for w in g.es["raw"]]   # bridge terms: betweenness (distance = 1/co-occurrence)
    btw = g.betweenness(weights=dist)
    bridges = [t for t, _ in sorted(zip(g.vs["name"], btw), key=lambda x: -x[1])[:12]]
    return {
        "nodes": g.vcount(),
        "edges": g.ecount(),
        "density": round(g.density(), 4),
        "seed": seed,
        "modularity_louvain": round(g.modularity(lv, weights=g.es["weight"]), 4),
        "modularity_walktrap": round(g.modularity(wt, weights=g.es["weight"]), 4),
        "n_communities_louvain": len(s_lv),
        "n_communities_walktrap": len(s_wt),
        "community_sizes_louvain": s_lv[:10],
        "dominant_community_share_louvain": round(s_lv[0] / g.vcount(), 4),
        "dominant_community_share_walktrap": round(s_wt[0] / g.vcount(), 4),
        "bridge_terms": bridges,
    }


def run(path, min_occ, edge_min, field, seed=42):
    docs = load_docs(path, field)
    g = build_network(docs, min_occ, edge_min)
    m = metrics(g, seed)
    m["documents"] = len(docs)
    return m


def main():
    ap = argparse.ArgumentParser(description="Before/after god-cluster calibration metrics.")
    ap.add_argument("--before", help="Pre-calibration .RData (unified keywords, with god terms).")
    ap.add_argument("--after", required=True, help="Calibrated .RData (god terms removed).")
    ap.add_argument("--min-occ", type=int, default=25, help="Min document-occurrences for a node.")
    ap.add_argument("--edge-min", type=int, default=3, help="Min raw co-occurrence for an edge.")
    ap.add_argument("--field", default="ID", help="Keyword field (default ID).")
    ap.add_argument("--seed", type=int, default=42, help="RNG seed for Louvain reproducibility.")
    ap.add_argument("--out", default="metrics_before_after.json")
    a = ap.parse_args()

    out = {"params": {"min_occ": a.min_occ, "edge_min": a.edge_min, "field": a.field, "seed": a.seed}}
    if a.before:
        out["before"] = run(a.before, a.min_occ, a.edge_min, a.field, a.seed)
    out["after"] = run(a.after, a.min_occ, a.edge_min, a.field, a.seed)

    def show(tag, m):
        print("")
        print("=== %s ===" % tag)
        for k in ["documents", "nodes", "edges", "density", "seed", "modularity_louvain",
                  "modularity_walktrap", "n_communities_louvain", "n_communities_walktrap",
                  "dominant_community_share_louvain", "dominant_community_share_walktrap",
                  "community_sizes_louvain"]:
            print("  %-34s: %s" % (k, m[k]))
        print("  %-34s: %s" % ("bridge_terms", ", ".join(m["bridge_terms"])))

    if "before" in out:
        show("BEFORE calibration", out["before"])
    show("AFTER calibration", out["after"])
    json.dump(out, open(a.out, "w"), indent=2)
    print("")
    print("Saved %s" % a.out)


if __name__ == "__main__":
    main()
