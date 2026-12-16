# Note tecniche — siope_anag_comuni_seed

## Fonte

- `SIOPE_ANAGRAFICHE.zip` → `ANAGRAFE_COMUNI.*.csv`
- Estratto con `unzip_all` + filtro `include: ANAGRAFE_COMUNI.*.csv`.

## Struttura e grano

| | |
|---|---|
| Righe raw | 8.226 |
| Righe clean | 8.222 (4 righe duplicate esatte rimosse con `SELECT DISTINCT`) |
| Colonne | 3: codice_istat_comune, denominazione_comune, codice_provincia |

Una riga = **una denominazione comunale in una provincia**.
`primary_key = [codice_provincia, codice_istat_comune, denominazione_comune]`
— 8.222 chiavi distinte, 0 null, 0 duplicati.

## Qualità (run 2026-12-16)

- `required_columns`: tutte; `not_null`: tutte e tre.
- Nel raw ci sono 4 righe duplicate esatte (es. Cassano Spinola,
  Montalcino, Sovizzo, Longarone): il clean le deduplica.
- 8.226 righe con 316 valori distinti del solo codice comunale e 7.893 coppie
  distinte `provincia + codice`.

## Quirk

- `codice_istat_comune` è la **parte comunale a 3 cifre** del codice ISTAT; il
  codice a 6 cifre si ottiene concatenando `codice_provincia` +
  `codice_istat_comune` (es. Bologna `037` + `006` = `037006`).
- Lo stesso codice provincia+comune può avere più denominazioni storiche
  (comuni confluiti, es. Ledro, Savigno): la chiave include la denominazione.
- Il file è uno snapshot; `years: [2026]` è l'anno label del run.
