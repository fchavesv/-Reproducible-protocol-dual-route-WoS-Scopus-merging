# Derived datasets

| File | Stage | Route | Notes |
|------|-------|-------|-------|
| DATASET_TEMATICO_FINAL.RData | merged + cascade-deduplicated (pre-cleaning) | 1 | from 02_Fusion.R |
| DATASET_MASTER.RData | rule-based cleaned | 1 | from 05_Limpieza |
| DATASET_ANALISIS_FINAL.RData | unified (Trojan Horse) = BEFORE calibration | 1 | from 09; **input to metric "before"** |
| DATASET_TEMATICO_CALIBRADO.RData | AFTER calibration (god terms removed) | 1 | from 10; 9,209 records |
| WOS_Estructural.RData | intellectual corpus | 2 | from 01 (plain text) |
| SCOPUS_Estructural.RData | intellectual corpus | 2 | from 01 (csv) |

Redistribution: share only what your WoS/Scopus licence permits. Queries in ../queries/ allow re-acquisition.
NOTE: DATASET_ANALISIS_FINAL.RData is required to compute the BEFORE-calibration metrics.
