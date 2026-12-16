# Note tecniche — siope_anag_codgest_uscite_seed

## Fonte

- `SIOPE_ANAGRAFICHE.zip` → `ANAG_CODGEST_USCITE.*.csv`
- Estratto con `unzip_all` + filtro `include: ANAG_CODGEST_USCITE.*.csv`.
- Classificazione da `mapping/uscite_categorie.csv` (glossario RGS e baseline),
  join su `codice_voce` + `codice_gestione`.

## Struttura e grano

| | |
|---|---|
| Righe clean | 21.343 |
| Colonne | 8: codice_voce, codice_gestione, descrizione_codice, data_inizio, data_fine, is_titolo_9, macro_categoria, macro_area |
| Codici voce distinti | 2.675 |
| Gestioni distinte | 24 |
| Categorie | 13 |
| Macro aree | 5 |

Una riga = **codice voce × gestione × intervallo di validità**.
`primary_key = [codice_voce, codice_gestione, data_inizio, data_fine]` —
21.343 chiavi distinte, 0 null, 0 duplicati.

## Qualità (run 2026-12-16)

- `required_columns`: tutte; `not_null`: `codice_voce`, `codice_gestione`,
  `data_inizio`, `data_fine`.
- `is_titolo_9` è `true` per `codice_voce LIKE '7.%'` o `999%` (uscite per conto
  terzi e partite di giro).
- `macro_area` deriva dalla categoria; fallback `Spese correnti` / `Altre spese`
  per i codici non mappati.

## Mart

Seed condiviso `select * from clean_input`; è il dizionario di classificazione
delle uscite usato dai clean di `siope_uscite` e `siope_bilancio_unificato`.

## Quirk

- Stessa voce con gestioni diverse può avere categoria diversa (es. codice
  `1255` tra `UNI` e `REG`): il join deve includere sempre `codice_gestione`.
- Il file è uno snapshot; `years: [2026]` è l'anno label del run.
