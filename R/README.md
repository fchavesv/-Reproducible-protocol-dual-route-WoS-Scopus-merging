# R/ — Pipeline scripts (run order)

Configure `ruta_base` at the top of `01_Conversion.R` (and equivalent path variables in later
scripts) before running. Input files go under `01_Datos_Originales/` as described in the
article's Appendix A.4: `WOS_PlainText/` (WoS plain text), `WOS_BibTex/` (WoS BibTeX),
`SCOPUS/` (Scopus CSV + BibTeX).

| Order | Script | Protocol phase | Output |
|---|---|---|---|
| 1 | `01_Conversion.R` | Phase 2 — acquisition/conversion (both routes) | `WOS_Estructural.RData`, `SCOPUS_Estructural.RData`, thematic conversions |
| 2 | `02_Fusion.R` | Phase 3 — merge + cascade de-duplication (DOI → normalized title) | `DATASET_TEMATICO_FINAL.RData` |
| 3 | `03_Extraccion_Keywords.R` | Phase 3 — keyword field preparation | keyword fields |
| 4 | `04_Extraccion_Afiliaciones.R` | Phase 3 — affiliation extraction | affiliation fields |
| 5 | `05_Limpieza_Programatica_MASTER.R` | Phase 4 — rule-based standardization (uses `../rules/`) | `DATASET_MASTER.RData` |
| 6 | `06_Diagnostico_Validacion.R` | Phase 4 — cleaning diagnostics | validation report |
| 7 | `08_FIX_Keywords_Unificadas.R` | Phase 5 — unified keyword fix | corrected KW field |
| 8 | `09_Estrategia_Troya_Conceptual.R` | Phase 5 — field substitution ("Trojan horse") | `DATASET_ANALISIS_FINAL.RData` (= BEFORE calibration) |
| 9 | `10_Calibracion_Tematica.R` | Phase 6 — god-cluster calibration | `DATASET_TEMATICO_CALIBRADO.RData` (= AFTER) |
| 10 | `14v8_Exportacion_Pajek.R` | Phase 7 — Pajek `.net` export for VOSviewer | `.net` files |
| 11 | `15v2_Limpieza_Thesaurus_Referencias.R` | Phase 7 — reference thesaurus cleaning | cleaned CR field |
| 12 | `b_Exportacion_VOSviewer_RIS.R` | Phase 7 — RIS export route | `.ris` files |
| — | `Limpieza_Etiquetas_Encabezados.R`, `ManualOverride_Autores.R`, `ManualOverride_MAP.R` | Phase 7 — programmatic label override | VOSviewer map/label fixes |
| — | `17b_Cartografia_Silencios_Exportable.txt` | companion-study utility (not used by this article) | — |

**Numbering note.** Script numbers preserve the original doctoral-thesis workflow. Numbers
07, 11–13 and 16 belong to thesis analyses not used by this article and are intentionally
absent; the sequence above is complete for reproducing the published results.

**Before/after metrics** (Tables 2–3 of the article) are computed by the Python scripts in
`../metrics/` (`cooccurrence_metrics.py`, `build_corpus2.py`, `validation_extra.py`;
min-occ 25, edge-min 3, seed 42).
