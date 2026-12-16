# Note tecniche — siope_uscite

## Fonte

- Ministero dell’Economia e delle Finanze / Ragioneria Generale dello Stato —
  SIOPE, [www.siope.it](https://www.siope.it)
- Un ZIP per anno: `https://www.siope.it/documenti/siope2/open/last/SIOPE_USCITE.{year}.zip`,
  estratto con `unzip_first_csv`; CSV a 5 colonne (nessun header):
  `codice_ente, anno, periodo, codice_voce, importo`
- Copertura: 2021–2026
- Arricchimento con i seed di `support/` (enti, comparti, sottocomparti,
  reg-prov, dizionario codici gestionali uscite)

## Struttura e grano

| | |
|---|---|
| Righe clean pubblicate (snapshot 2026-12-05) | circa 50,2 milioni (50.153.705) |
| Anni | 6 (2021–2026) |
| Enti distinti | 12.675 |
| Colonne clean | 21 (5 raw + anagrafica ente, territorio, comparto/sottocomparto, macro_area, macro_categoria) |

Una riga = **ente × anno × periodo (mese) × codice voce**.
`primary_key = [codice_ente, anno, periodo, codice_voce]` — dichiarata in
`clean.validate`; 0 null su `codice_ente`, `anno`, `periodo`, `codice_voce`.

## Qualità e regole

- `importo` è in **centesimi di euro**; `importo_eur = importo / 100.0`.
- `periodo` è una stringa `01..12`.
- `macro_categoria` e `macro_area` vengono dal dizionario
  `siope_anag_codgest_uscite_seed` (fallback `Altre spese`/`Spese correnti`).
- `is_titolo_9` marca titolo 7 / `999%` (uscite per conto terzi e partite di
  giro): nei totali descrittivi usare `is_titolo_9 = false`.
- Le righe con `codice_comparto` nullo sono escluse dai mart.

## Mart

| Tabella | Grano | Uso |
|---|---|---|
| `mart_anno_comparto` | anno × codice_comparto × macro_categoria × macro_area × is_titolo_9 | composizione per comparto/categoria |
| `mart_ente` | anno × codice_ente | scheda ente, benchmark tra enti dello stesso tipo |

## Caveat di perimetro (importante)

- Il comparto **STA (Stato)** è presente nel bulk uscite **2021–2024**:
  - 2021: 18.217 righe, 668,74 mld €
  - 2022: 18.433 righe, 651,80 mld €
  - 2023: 18.994 righe, 678,57 mld €
  - 2024: 19.921 righe, 689,04 mld €
- Nel **2025 e 2026 STA è assente** (0 righe): il bulk non pubblica più il
  comparto Stato. Le uscite 2025/2026 non sono quindi confrontabili con gli anni
  precedenti sullo stesso perimetro.
- Le **entrate non contengono mai STA** (`siope_entrate`).
  Di conseguenza `siope_bilancio_unificato` mette a confronto due perimetri
  diversi; per lo Stato usare BDAP.
- `codice_istat_comune` nel clean è il codice ISTAT completo a 6 cifre
  (`codice_provincia || codice_comune_suffisso` dal seed enti).

## Quirk

- `mart_ente` usa `filter (where not is_titolo_9)` per `totale_eur`; `titolo9_eur`
  è una colonna separata, non da sommare ai totali.
- `has_codgest_match` segnala i codici fuori dizionario; verificare il residuo
  nei controlli di copertura.
