# Pipeline

## Struttura del repository

- `datasets/siope-entrate/`: dataset entrate (dataset.yml + sql/)
- `datasets/siope-uscite/`: dataset uscite (dataset.yml + sql/)
- `support/`: support seed — anagrafiche SIOPE (enti, codici gestionali, comparti, reg/prov, comuni)
- `scripts/`: utility (verify_output.py, build_registry.py)
- `registry/`: artifact catalogo `registry.json` (generato dalla pipeline post-merge)
- `.github/workflows/`: CI/CD (check + pipeline)

## Esecuzione

Eseguire prima i support seed:

```bash
make seeds
make run-all       # seeds + batch entrate → uscite → bilancio
make run-all YEARS=latest   # solo ultimo anno configurato (o lista: YEARS=2026,2025)
make run-raw|run-clean|run-mart  # un solo layer (input in locale)
```

Poi i dataset principali:

```bash
toolkit run --config datasets/siope-entrate/dataset.yml
toolkit run --config datasets/siope-uscite/dataset.yml
```

La memoria DuckDB è controllata da `safe_connect` (lab-connectors) via env
`DUCKDB_MEMORY_LIMIT` (default 2GB). Nei runner CI (2GB RAM) il pipeline
imposta `DUCKDB_MEMORY_LIMIT=1.5GB` — il default supera la RAM reale e causa
OOM sul processing di milioni di righe (es. siope_entrate 2021, 4M righe).
Localmente, con più RAM, il default 2GB va bene.

Il comando `run` esegue la pipeline completa RAW → CLEAN → MART per il dataset.
Il workflow CI (`pipeline.yml`) fa tutto automaticamente: su merge di una PR esegue
solo i dataset/support toccati, su schedule (5 del mese) o dispatch esegue entrate+uscite,
sincronizza i parquet su GCS, genera `registry/registry.json` e apre una PR draft
`chore(post-merge)` se il catalogo cambia.

## Output — Entrate

| Layer | Descrizione |
|---|---|
| `clean` | 20 colonne: dati mensili + ente, territorio, comparto/sottocomparto e classificazione |
| `mart_anno_comparto` | anno × codice_comparto × macro_categoria × is_titolo_9 |
| `mart_ente` | anno × codice_ente, con breakdown per macro-categoria e benchmark tra enti |

## Output — Uscite

| Layer | Descrizione |
|---|---|
| `clean` | 21 colonne: dati mensili + ente, territorio, comparto/sottocomparto, macro_area e classificazione |
| `mart_anno_comparto` | anno × codice_comparto × macro_categoria × macro_area × is_titolo_9 |
| `mart_ente` | anno × codice_ente, con breakdown per macro-categoria e benchmark tra enti |

## Output — Bilancio unificato

`siope_bilancio_unificato` (in `datasets/siope-bilancio/`) unisce i clean di
entrate e uscite per lato (`entrate`/`uscite`), anno, ente e voce:

| Layer | Descrizione |
|---|---|
| `clean` | 20 colonne: lato + aggregazione annuale per ente/voce (`n_periodi` = mesi coperti) |
| `mart_anno_comparto` | anno × comparto × lato × macro_categoria × is_titolo_9 |
| `mart_sintesi` | anno × regione × comparto (entrate/uscite/saldo) |
| `mart_trend` | regione × comparto (solo anni con `n_periodi >= 12`) |
| `mart_enti` | anno × codice_ente, con benchmark per `tipo_ente` |

Il compose legge i clean di entrate/uscite del repo; la migrazione a
`support` + `raw.enabled: false` è un follow-up.

## Limiti noti

- i mart detail mensili non sono generati di default (artifact CI più compatto)
- per confronti descrittivi sui totali, usare come base `is_titolo_9 = false`
- gli importi originari sono in centesimi di euro
- il comparto STATO è assente dal bulk entrate (tutti gli anni) e dal bulk uscite 2025–2026; presente in uscite 2021–2024. Il saldo entrate−uscite non è un saldo consolidato della PA: usare BDAP per lo Stato centrale
- i dati SIOPE sono aggiornati a cadenza mensile dalla fonte; il progetto va rieseguito periodicamente
