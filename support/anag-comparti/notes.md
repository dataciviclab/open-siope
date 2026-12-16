# Note tecniche — siope_anag_comparti_seed

## Fonte

- `SIOPE_ANAGRAFICHE.zip` → `ANAG_COMPARTI.*.csv`, condiviso con gli altri seed.
- Estratto con `unzip_all` + filtro `include: ANAG_COMPARTI.*.csv`.

## Struttura e grano

| | |
|---|---|
| Righe clean | 24 |
| Colonne | 2 (`codice_comparto`, `descrizione_comparto`) |

Una riga = **un comparto SIOPE**.
`primary_key = [codice_comparto]` — 24 valori distinti, 0 null, 0 duplicati.

## Qualità (run 2026-12-16)

- `required_columns`: entrambe; `not_null`: `codice_comparto`.
- Descrizioni uniche per codice (24/24).

## Mart

`siope_anag_comparti_seed` è il seed condiviso `select * from clean_input`,
usato dai join di entrate/uscite.

## Quirk

- Il file è uno snapshot: `years: [2026]` è l'anno label del run, non un filtro
  sul contenuto.
- I codici comparto sono stringhe corte (`PRO`, `REG`, `SAN`, `UNI`, `STA`,
  `CDC`, ...): non normalizzarli a mano.
