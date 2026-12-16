# Note tecniche — siope_bilancio_unificato

## Fonte

- Composizione dei clean mensili `siope_entrate` e `siope_uscite` dello stesso
  repo, tramite due sorgenti `local_file`:
  `out/data/clean/siope_entrate/{year}/...` e
  `out/data/clean/siope_uscite/{year}/...`
- Nessun download proprio: va eseguito dopo seeds → entrate → uscite
  (`make run-all` rispetta l’ordine).
- Copertura: 2021–2026

## Struttura e grano

| | |
|---|---|
| Righe clean pubblicate (snapshot 2026-12-05) | circa 7,7 milioni (7.698.515) |
| Anni | 6 |
| Lati | 2 (`entrate`, `uscite`) |
| Colonne clean | 20 (inclusi `lato`, `n_periodi`, `importo_eur`) |

Una riga = **lato × anno × ente × codice voce** (aggregazione annuale dei
mensili, `n_periodi` = mesi distinti).
`primary_key = [lato, anno, codice_ente, codice_voce]` — dichiarata nel
`clean.validate`; `n_periodi` serve a riconoscere anni parziali.

## Mart

| Tabella | Grano | Chiave | Note |
|---|---|---|---|
| `mart_anno_comparto` | anno × comparto × lato × macro_categoria × is_titolo_9 | `[anno, comparto, lato, macro_categoria, is_titolo_9]` | esclude comparto nullo |
| `mart_sintesi` | anno × regione × comparto | `[anno, regione, comparto]` | `lato` è pivotato in `entrate_eur`/`uscite_eur` |
| `mart_trend` | regione × comparto | `[regione, comparto]` | multi-anno: usa solo anni con `n_periodi >= 12`, `ultimo_anno_parziale` segnala l’anno in corso |
| `mart_enti` | anno × codice_ente | `[anno, codice_ente]` | benchmark per `tipo_ente` (media, percentile, fascia) |

## Caveat di perimetro (importante)

- Il perimetro **non è omogeneo tra i due lati**:
  - `uscite` includono il comparto **STATO** nel 2021–2024 (689,04 mld € nel
    2024) ma **non** nel 2025–2026;
  - `entrate` non includono **mai** STATO (0 righe 2021–2026).
- Quindi `entrate_eur`, `uscite_eur`, `saldo_eur` e `rapporto_uscite_entrate_pct`
  non sono un bilancio consolidato della PA: sono la giustapposizione di due
  perimetri. Per il 2025–2026 le uscite sono anche meno (`STATO` Mancante) e il
  saldo appare vicino allo zero pur non essendolo.
- `mart_trend` esclude il comparto `STATO` dal calcolo, ma `mart_sintesi` e
  `mart_anno_comparto` possono includerlo quando esiste. Filtrare per comparto
  prima di trarre conclusioni.
- Lo Stato centrale è pubblicato in BDAP, non nei bulk SIOPE.

## Quirk

- `importo_eur` è già in euro; la fonte raw è in centesimi (divisione per 100
  fatta nei due dataset a monte).
- `lato` nei due clean originali è `entrate`/`uscite`; nel compose viene unito in
  una sola tabella.
- `codice_istat_comune` nel clean è il codice ISTAT completo a 6 cifre
  (`codice_provincia || codice_comune_suffisso` dai seed); il seed enti espone anche
  `codice_comune_suffisso` (parte a 3 cifre).
- Dichiara due `raw.sources` `local_file` (che copiano i clean di entrate/uscite)
  ma `clean.sql` legge direttamente i parquet clean con la path `{year}`, non
  `raw_input`: i due percorsi devono restare allineati.
