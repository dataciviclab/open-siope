# Note tecniche — siope_anag_enti_seed

## Fonte

- `SIOPE_ANAGRAFICHE.zip` → `ANAG_ENTI_SIOPE.*.csv`
- Estratto con `unzip_all` + filtro `include: ANAG_ENTI_SIOPE.*.csv`.

## Struttura e grano

| | |
|---|---|
| Righe clean | 18.216 |
| Colonne | 10: codice_ente, data_inizio, data_fine, codice_fiscale, denominazione_ente, codice_istat_comune, codice_comune_suffisso, codice_provincia, popolazione, tipo_ente |
| Tipi ente | 67 |
| Enti distinti | 18.216 |

Una riga = **un ente in un intervallo di validità**.
`primary_key = [codice_ente, data_inizio, data_fine]` — 18.216 chiavi distinte,
0 null.

## Qualità (run 2026-12-16)

- `required_columns`: tutte e 10; `not_null`: `codice_ente`, `data_inizio`, `data_fine`.
- `codice_fiscale` ha 16 null (enti senza CF nell'anagrafica): non è in `not_null`.
- `popolazione` è `VARCHAR` nella fonte (valori numerici e `N.A.`): non usarla
  per somme senza cast e filtro.
- Le date definiscono la validità temporale; i clean di entrate/uscite fanno join
  sull'anno con `make_date(anno, 12, 31)`.

## Quirk

- `codice_comune_suffisso` è la **parte comunale a 3 cifre** del codice ISTAT;
  `codice_istat_comune` è il codice completo a 6 cifre calcolato nel clean come
  `codice_provincia || codice_comune_suffisso` (es. Milano `015` + `146` = `015146`).
- Enti diversi possono avere lo stesso `codice_provincia`/`codice_istat_comune`
  (sedi o articolazioni): l'identità è `codice_ente`.
- Snapshot: `years: [2026]` è l'anno label del run.
