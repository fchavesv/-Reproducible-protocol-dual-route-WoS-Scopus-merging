# rules/ — Archivos de reglas externas (reproducibilidad)

Reglas de limpieza aplicadas por el pipeline (Fase 4–6). Todas delimitadas por punto y coma.

## Tesauros (Synonym;Label) — mapean variante -> etiqueta canónica
- `Thesaurus_ID_Final.csv` — palabras clave de índice (ID)
- `Thesaurus_DE_Final.csv` — palabras clave de autor (DE)
- `Thesaurus_Affiliations_Final.csv` — instituciones (AU_UN)
- `Thesaurus_Country_Final.csv` — países (AU_CO)
- `Thesaurus_SO_Final.csv` — fuentes/revistas (SO)

## Exclusiones (Term) — listas de stopwords eliminadas
- `Exclusions_ID_Final.csv`, `Exclusions_DE_Final.csv`, `Exclusions_Affiliations_Final.csv`

## Calibración del god cluster (Corpus 1)
- `god_terms_corpus1.csv` — términos dominantes removidos en la calibración (adsorption, heavy metal).
  (Corpus 2 / CSR: "corporate social responsibility", ver metrics/build_corpus2.py.)

## VOSviewer
- `VOSviewer_Thesaurus_DE_Standard.txt` — tesauro de etiquetas para limpieza dentro de VOSviewer.

Nota: estos archivos son el componente de limpieza del pipeline metodológico de un capítulo de tesis;
las versiones editables de origen (EDITAR_Thesaurus_*.csv, más extensas) están disponibles a solicitud.
