# Note tecniche — siope_entrate

## Fonte

- Ministero dell’Economia e delle Finanze / Ragioneria Generale dello Stato —
  SIOPE, [www.siope.it](https://www.siope.it)
- Un ZIP per anno: `https://www.siope.it/documenti/siope2/open/last/SIOPE_ENTRATE.{year}.zip`,
  estratto con `unzip_first_csv`; file CSV a 5 colonne (nessun header):
  `codice_ente, anno, periodo, codice_voce, importo`
- Copertura: 2021–2026
- Arricchimento con i seed di `support/` (enti, comparti, sottocomparti,
  reg-prov, dizionario codici gestionali entrate)

## Struttura e grano

| | |
|---|---|
| Righe clean pubblicate (snapshot 2026-12-05) | circa 25,0 milioni (24.966.801) |
| Anni | 6 (2021–2026) |
| Enti distinti | 12.681 |
| Colonne clean | 20 (5 raw + anagrafica ente, territorio, comparto/sottocomparto, classificazione) |

Una riga = **ente × anno × periodo (mese) × codice voce**.
`primary_key = [codice_ente, anno, periodo, codice_voce]` — dichiarata in
`clean.validate`; 0 null su `codice_ente`, `anno`, `periodo`, `codice_voce`.

## Qualità e regole

- `importo` è in **centesimi di euro**; `importo_eur = importo / 100.0`.
- `periodo` è una stringa `01..12`, non un intero.
- `macro_categoria` viene dal dizionario `siope_anag_codgest_entrate_seed`
  (fallback `Altro`); `is_titolo_9` marca titolo 9 / `999%` (partite di giro).
- `has_codgest_match` è falso quando la coppia `codice_comparto + codice_voce`
  non entra nel dizionario (residuo piccolo, ma da filtrare nei controlli di
  copertura).
- `clean.read` forza 5 colonne `VARCHAR`: il cast a intero/stringa avviene nel
  `clean.sql`.

## Mart

| Tabella | Grano | Uso |
|---|---|---|
| `mart_anno_comparto` | anno × codice_comparto × macro_categoria × is_titolo_9 | composizione per comparto e categoria |
| `mart_ente` | anno × codice_ente | scheda ente, benchmark tra enti dello stesso tipo |

## Caveat di perimetro (importante)

- Il bulk `SIOPE_ENTRATE` **non contiene il comparto STATO**: osservato su tutti
  gli anni 2021–2026 del clean pubblicato (0 righe con `codice_comparto = 'STA'`).
- Le uscite sì: `siope_uscite` include `STA` fino al 2024 e non dal 2025.
  Quindi `siope_bilancio_unificato` **non** è un’entrata/uscite sullo stesso
  perimetro: il saldo non va letto come saldo di finanza pubblica. Lo Stato
  centrale è pubblicato in BDAP, non in questi due bulk.
- Attenzione al codice comune: `codice_istat_comune` nei seed è la parte a
  3 cifre; il codice ISTAT a 6 cifre è `codice_provincia || codice_istat_comune`.

## Quirk

- Le righe con `codice_comparto` nullo (enti non risolti in anagrafica) sono
  escluse dai mart (`where codice_comparto is not null`).
- `mart_ente` usa `filter (where not is_titolo_9)` per il totale: non sommare
  `totale_eur` e `titolo9_eur` come se fossero lo stesso perimetro.
- I file `last` non sono versionati per data: l’URL è sempre l’ultimo snapshot
  disponibile, `years` è la partizione di output.
