# Note tecniche — siope_anag_enti_seed

## Fonte

- `SIOPE_ANAGRAFICHE.zip` → `ANAG_ENTI_SIOPE.*.csv`
- Estratto con `unzip_all` + filtro `include: ANAG_ENTI_SIOPE.*.csv`.

## Struttura e grano

| | |
|---|---|
| Righe clean | 18.216 |
| Colonne | 9: codice_ente, data_inizio, data_fine, codice_fiscale, denominazione_ente, codice_istat_comune, codice_provincia, popolazione, tipo_ente |
| Tipi ente | 67 |
| Enti distinti | 18.216 |

Una riga = **un ente in un intervallo di validità**.
`primary_key = [codice_ente, data_inizio, data_fine]` — 18.216 chiavi distinte,
0 null.

## Qualità (run 2026-12-16)

- `required_columns`: tutte e 9; `not_null`: `codice_ente`, `data_inizio`, `data_fine`.
- `codice_fiscale` ha 16 null (enti senza CF nell'anagrafica): non è in `not_null`.
- `popolazione` è `VARCHAR` nella fonte (valori numerici e `N.A.`): non usarla
  per somme senza cast e filtro.
- Le date definiscono la validità temporale; i clean di entrate/uscite fanno join
  sull'anno con `make_date(anno, 12, 31)`.

## Quirk

- `codice_istat_comune` è la **parte comunale (3 cifre)** del codice ISTAT; il
  codice completo si ottiene concatenando `codice_provincia` + `codice_istat_comune`
  (es. Milano `015` + `146` = `015146`). Non usarlo da solo come codice ISTAT a
  6 cifre.
- Enti diversi possono avere lo stesso `codice_provincia`/`codice_istat_comune`
  (sedi o articolazioni): l'identità è `codice_ente`.
- Snapshot: `years: [2026]` è l'anno label del run.
