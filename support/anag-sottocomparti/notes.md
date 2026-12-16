# Note tecniche — siope_anag_sottocomparti_seed

## Fonte

- `SIOPE_ANAGRAFICHE.zip` → `ANAG_SOTTOCOMPARTI.*.csv`
- Estratto con `unzip_all` + filtro `include: ANAG_SOTTOCOMPARTI.*.csv`.

## Struttura e grano

| | |
|---|---|
| Righe clean | 75 |
| Colonne | 3 (`codice_sottocomparto`, `descrizione_sottocomparto`, `codice_comparto`) |
| Comparti | 24 |

Una riga = **un sottocomparto SIOPE**, con il comparto di appartenenza.
`primary_key = [codice_sottocomparto]` — 75 valori distinti, 0 null,
0 duplicati.

## Qualità (run 2026-12-16)

- `required_columns`: tutte; `not_null`: `codice_sottocomparto`, `codice_comparto`.
- `codice_comparto` rimanda a `siope_anag_comparti_seed`.

## Mart

Seed condiviso `select * from clean_input`; usato dai join di entrate/uscite
per derivare comparto e descrizioni.

## Quirk

- Il nome del file è `ANAG_SOTTOCOMPARTI`; la chiave `codice_sottocomparto` è un
  identificativo alfanumerico, non un codice numerico.
- Snapshot: `years: [2026]` è l'anno label del run.
