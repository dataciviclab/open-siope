# Note tecniche — siope_anag_codgest_entrate_seed

## Fonte

- `SIOPE_ANAGRAFICHE.zip` → `ANAG_CODGEST_ENTRATE.*.csv`
- Estratto con `unzip_all` + filtro `include: ANAG_CODGEST_ENTRATE.*.csv`.
- Classificazione da `mapping/entrate_categorie.csv` (glossario RGS e baseline),
  join su `codice_voce` + `codice_gestione`.

## Struttura e grano

| | |
|---|---|
| Righe clean | 18.090 |
| Colonne | 7: codice_voce, codice_gestione, descrizione_codice, data_inizio, data_fine, is_titolo_9, macro_categoria |
| Codici voce distinti | 2.076 |
| Gestioni distinte | 23 |
| Categorie | 7 |

Una riga = **codice voce × gestione × intervallo di validità**.
`primary_key = [codice_voce, codice_gestione, data_inizio, data_fine]` —
18.090 chiavi distinte, 0 null, 0 duplicati.

## Qualità (run 2026-12-16)

- `required_columns`: tutte; `not_null`: `codice_voce`, `codice_gestione`,
  `data_inizio`, `data_fine`.
- `is_titolo_9` è `true` per `codice_voce LIKE '9.%'` o `999%` (partite di giro).
- `macro_categoria` usa `Altro` come fallback sul non mappato.

## Mart

Seed condiviso `select * from clean_input`; è il dizionario di classificazione
delle entrate usato dai clean di `siope_entrate` e `siope_bilancio_unificato`.

## Quirk

- Le date di validità sono usate dal join annuale (31/12): una stessa voce può
  avere più righe per gestioni o intervalli diversi.
- Il file è uno snapshot; `years: [2026]` è l'anno label del run.
