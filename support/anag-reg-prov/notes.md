# Note tecniche — siope_anag_reg_prov_seed

## Fonte

- `SIOPE_ANAGRAFICHE.zip` → `ANAG_REG_PROV.*.csv`
- Estratto con `unzip_all` + filtro `include: ANAG_REG_PROV.*.csv`.

## Struttura e grano

| | |
|---|---|
| Righe clean | 110 |
| Colonne | 5: area_geografica, codice_regione, regione, codice_provincia, provincia |
| Province | 110 |
| Regioni | 20 |
| Aree geografiche | 5 |

Una riga = **una provincia** con regione e area geografica di appartenenza.
`primary_key = [codice_provincia]` — 110 valori distinti, 0 null, 0 duplicati.

## Qualità (run 2026-12-16)

- `required_columns`: tutte; `not_null`: `codice_provincia`, `codice_regione`.
- I codici provincia sono a 3 cifre con zeri iniziali (`001`, `015`, ...):
  restano stringa, non convertirli in interi.

## Mart

Seed condiviso `select * from clean_input`; arricchisce i clean di entrate/uscite
con provincia e regione.

## Quirk

- La fonte usa la ripartizione geografica a 5 aree (`area_geografica`).
- Snapshot: `years: [2026]` è l'anno label del run.
