# Hybrid Web of Science–Scopus protocol with dominant-term ("god cluster") calibration

Reproducible R/Python pipeline accompanying the article *"A hybrid Web of Science–Scopus protocol with dominant-term (god cluster) calibration for reproducible science mapping."* The contribution is the method; the clay–metal remediation and corporate social responsibility (CSR) corpora are illustrative demonstrations.

This pipeline is the data-processing workflow of a doctoral thesis chapter and also underpins companion studies by the authors; this repository is their shared methodological reference.

## What the protocol contributes

1. **Dual-route architecture** — a merged WoS+Scopus corpus for performance, social and conceptual analyses (maximum coverage) and a WoS-only corpus for intellectual-structure analyses (maximum cited-reference integrity).
2. **God-cluster calibration** — criteria-driven, programmatic removal of ubiquitous definitional terms, with a quantitative before/after diagnostic on network structure.
3. **Interoperability solutions** — documented R→VOSviewer procedures: Pajek `.net` export, field substitution for keyword unification, and programmatic label override.

## Repository structure

- `R/` — analysis scripts, in numeric run order.
- `metrics/` — Python scripts for the before/after network metrics.
- `queries/` — verbatim search strategies for both corpora.
- `rules/` — external rule files (thesauri and stop-lists) applied during cleaning.
- `CITATION.cff`, `LICENSE`.

## Requirements

- R ≥ 4.5.1 with `bibliometrix` (≥ 5.1.1), `dplyr`, `tidyr`, `readr`, `stringr`.
- VOSviewer ≥ 1.6.20 for the final visualisations.
- Python ≥ 3.10 for `metrics/` (`pyreadr`, `python-igraph`): `pip install pyreadr python-igraph`.

## How to reproduce

1. Acquire the raw records with the queries in `queries/` (WoS as plain text for the integrity route and as BibTeX for the merge; Scopus as CSV and BibTeX).
2. Build and de-duplicate the corpora: `01_Conversion.R` → `02_Fusion.R`.
3. Clean with the rule files in `rules/`: `05_Limpieza_Programatica_MASTER.R`, checked with `06_Diagnostico_Validacion.R`.
4. Unify keywords (field substitution): `09_Estrategia_Troya_Conceptual.R` → the before-calibration dataset.
5. Calibrate (remove the god terms): `10_Calibracion_Tematica.R` → the after-calibration dataset.
6. Compute the before/after metrics: `metrics/cooccurrence_metrics.py` (min-occ 25, edge-min 3, seed 42).
7. Export and visualise in VOSviewer.

To apply the protocol to a new field, repeat these steps with that field's query, field-specific rule files, and its own candidate god terms.

## God-cluster calibration criteria

A term is removed only if it meets all three criteria: (i) ubiquity — document frequency ≥ 25–35%, or one of the top two terms separated from the rest by a large gap; (ii) definitional status — part of, or synonymous with, the search query; and (iii) low discriminating information — it co-occurs with nearly everything. The unmodified corpus is always retained; only the analyses distorted by dominance use the calibrated set.

## Data

Raw WoS and Scopus records are not redistributed, in line with database licensing; the queries in `queries/` allow independent re-acquisition. Derived datasets may be shared where subscription terms permit.

## License

Code (`R/`, `metrics/`): MIT. Derived data, where redistribution is permitted: CC-BY-4.0.

## How to cite

See `CITATION.cff`. Please cite both the article and this archived repository.
