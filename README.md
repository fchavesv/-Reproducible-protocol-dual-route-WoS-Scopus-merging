# Hybrid WoS–Scopus protocol with "god-cluster" calibration for reproducible science mapping

Reproducible R pipeline for the methodological article *"A hybrid Web of Science–Scopus protocol with dominant-term (god cluster) calibration for reproducible science mapping."*
The contribution is the **method**; the clay–metal remediation and CSR corpora are **illustrative demonstrations**.

This repository implements three coordinated contributions:

1. **Dual-route architecture** — a merged WoS+Scopus corpus for performance/social/conceptual analysis (maximum coverage) and a WoS-only corpus for intellectual-structure analysis (maximum cited-reference integrity).
2. **God-cluster calibration** — criteria-driven, programmatic removal of ubiquitous definitional terms, with a quantitative before/after diagnostic on network structure.
3. **Robust interoperability** — documented R→VOSviewer solutions: Pajek `.net` export, the "Trojan Horse" field-unification strategy, and programmatic label override.

---

## Repository structure

```
.
├── README.md
├── CITATION.cff
├── LICENSE                      # MIT for code; CC-BY-4.0 for derived data (see notes)
├── .gitignore
├── R/                           # analysis scripts (run in numeric order)
│   ├── 01_Conversion.R              # raw WoS/Scopus -> bibliometrix data frames (both routes)
│   ├── 02_Fusion.R                  # merge + cascade deduplication (DOI -> normalized title)
│   ├── 03_Extraccion_Keywords.R     # extract unique keyword terms for rule building
│   ├── 04_Extraccion_Afiliaciones.R # extract unique affiliation/country terms
│   ├── 05_Limpieza_Programatica_MASTER.R  # rule-based cleaning (API-independent)
│   ├── 06_Diagnostico_Validacion.R  # before/after frequency spot-checks
│   ├── 08_FIX_Keywords_Unificadas.R # keyword-field repair
│   ├── 09_Estrategia_Troya_Conceptual.R   # "Trojan Horse" DE+ID unification
│   ├── 10_Calibracion_Tematica.R    # god-cluster removal (criteria-driven)
│   ├── 15v2_Limpieza_Thesaurus_Referencias.R  # cited-reference label cleaning
│   ├── b_Exportacion_VOSviewer_RIS.R          # robust RIS export (co-word)
│   ├── 14v8_Exportacion_Pajek.R     # Pajek .net export (social network)
│   ├── ManualOverride_Autores.R     # label override (cited authors)
│   ├── ManualOverride_MAP.R         # label override (.map files)
│   └── Limpieza_Etiquetas_Encabezados.R
├── rules/                       # EXTERNAL rule files (the audit trail of every cleaning decision)
│   ├── Thesaurus_DE_Final.csv       # variant -> canonical (author keywords)
│   ├── Thesaurus_ID_Final.csv       # variant -> canonical (index keywords)
│   ├── Exclusions_DE_Final.csv      # stop-list (author keywords)
│   ├── Exclusions_ID_Final.csv      # stop-list (index keywords)
│   ├── Thesaurus_Affiliations_Final.csv
│   ├── Thesaurus_Country_Final.csv
│   └── Thesaurus_SO_Final.csv
├── queries/                     # verbatim search strategies
│   ├── corpus1_clay_metal.txt
│   └── corpus2_csr.txt
├── metrics/
│   └── cooccurrence_metrics.py  # before/after structural metrics (Table 3 generator)
├── data/                        # derived datasets (subject to DB redistribution terms)
│   ├── README_data.md
│   ├── DATASET_TEMATICO_FINAL.RData     # merged + deduplicated (pre-cleaning)   [Route 1]
│   ├── DATASET_MASTER.RData             # cleaned                                [Route 1]
│   ├── DATASET_ANALISIS_FINAL.RData     # unified (Trojan Horse) = "before" calibration
│   ├── DATASET_TEMATICO_CALIBRADO.RData # = "after" calibration
│   ├── WOS_Estructural.RData            # intellectual route (Route 2)
│   └── SCOPUS_Estructural.RData
└── docs/
    └── manuscript.docx
```

> The script filenames in `R/` follow the originals; minor renamings above (e.g. `10_Calibracion_Tematica.R`, `14v8_Exportacion_Pajek.R`) are suggested for clarity. Keep numeric prefixes so the run order is unambiguous.

---

## Requirements

- **R ≥ 4.5.1** with: `bibliometrix` (≥ 5.1.1), `dplyr`, `tidyr`, `readr`, `stringr`, `knitr`.
- **VOSviewer ≥ 1.6.20** for final visualisations.
- **Python ≥ 3.10** (only for `metrics/cooccurrence_metrics.py`): `pyreadr`, `python-igraph`.

```bash
# Python metric environment
pip install pyreadr python-igraph
```

---

## Reproduction (end to end)

1. **Acquire raw data** using the exact queries in `queries/` (see also Appendix A of the manuscript). Place files:
   - WoS plain text → `01_Datos_Originales/WOS_PlainText/` (preserves cited-reference field, Route 2)
   - WoS BibTeX → `01_Datos_Originales/WOS_BibTex/` (Route 1)
   - Scopus CSV + BibTeX → `01_Datos_Originales/SCOPUS/`
2. **Build corpora:** `01_Conversion.R` → `02_Fusion.R` (logs PRISMA counts).
3. **Clean:** edit rule files in `rules/`, then `05_Limpieza_Programatica_MASTER.R`; verify with `06_Diagnostico_Validacion.R`.
4. **Unify:** `09_Estrategia_Troya_Conceptual.R` → `DATASET_ANALISIS_FINAL.RData` (the **before**-calibration dataset).
5. **Calibrate:** `10_Calibracion_Tematica.R` → `DATASET_TEMATICO_CALIBRADO.RData` (the **after**-calibration dataset).
6. **Compute before/after metrics** (populates manuscript Table 3):

```bash
python metrics/cooccurrence_metrics.py \
    --before data/DATASET_ANALISIS_FINAL.RData \
    --after  data/DATASET_TEMATICO_CALIBRADO.RData \
    --min-occ 25 --edge-min 3
```

7. **Export & visualise:** `b_Exportacion_VOSviewer_RIS.R` (co-word), `14v8_Exportacion_Pajek.R` (social), `ManualOverride_*.R` (intellectual labels) → open in VOSviewer.

To replicate on a **new field** (e.g. Corpus 2, CSR), repeat steps 1–7 with the field's query and field-specific `rules/`; declare the candidate god terms in step 5.

---

## God-cluster calibration criteria

A term is removed only if it meets **all three** criteria (field-independent):

1. **Ubiquity** — document frequency ≥ 25–35% (or top-2 with a large gap to the rest).
2. **Definitional status** — it is part of / synonymous with the search query (names the field).
3. **Low discriminating information** — co-occurs with nearly everything; structurally redundant.

The unmodified corpus is always retained; only analyses distorted by dominance use the calibrated set.

---

## Verified reference run (Corpus 1, AFTER calibration)

`min-occ=25, edge-min=3, association-strength weights`:
nodes=654, edges=28,301, density=0.133, Louvain Q=0.324 (7 communities, seed 42), dominant-community share=26.8%, Walktrap Q=0.269.
Calibrated corpus = 9,209 documents (48 emptied records excluded); MCA dim1+2 = 73.31%.

---

## Archiving and DOI (Zenodo)

1. Push this repository to GitHub.
2. In Zenodo, enable the GitHub repository under **Settings → GitHub**.
3. Create a **release/tag** (e.g. `v1.0.0`) on GitHub → Zenodo mints a versioned **DOI** automatically.
4. Paste the DOI badge here and in the manuscript's *Data and code availability* section.

```
DOI: https://doi.org/10.5281/zenodo.XXXXXXX   (inserted on deposit)
```

> Do **not** commit raw WoS/Scopus exports if their licence forbids redistribution; the `queries/` allow independent re-acquisition. Derived, transformed datasets may be shareable — check your subscription terms and note them in `data/README_data.md`.

---

## License

- **Code** (`R/`, `metrics/`): MIT.
- **Derived data** (`data/`), where redistribution is permitted: CC-BY-4.0.

## How to cite

See `CITATION.cff`. Please cite both the article and this software archive (Zenodo DOI).
