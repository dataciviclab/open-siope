"""Contract test for the SIOPE support seeds.

Verifies the fields that are public contracts when seeds are materialized:
- codice_istat_comune is the 6-digit ISTAT code = codice_provincia || codice_comune_suffisso;
- codice_comune_suffisso is the 3-digit municipality part;
- primary keys are unique and not null;
- anag-comuni has no exact duplicate rows after clean.
"""

from __future__ import annotations

from pathlib import Path

import pytest

pytestmark = pytest.mark.contract

ROOT = Path(__file__).resolve().parents[1]
CLEAN = ROOT / "out" / "data" / "clean"


def _query(slug: str, sql: str):
    path = CLEAN / slug / "2026" / f"{slug}_2026_clean.parquet"
    if not path.exists():
        pytest.skip(f"{slug}: clean non materializzato localmente")
    duckdb = pytest.importorskip("duckdb")
    con = duckdb.connect()
    table = f"read_parquet('{path}')"
    return con.execute(sql.format(table=table)).fetchall()


@pytest.mark.parametrize("slug,key_cols", [
    ("siope_anag_enti_seed", ["codice_ente", "data_inizio", "data_fine"]),
    (
        "siope_anag_comuni_seed",
        ["codice_provincia", "codice_istat_comune", "denominazione_comune"],
    ),
])
def test_seed_istat_code_and_key(slug: str, key_cols: list[str]) -> None:
    key = ", ".join(key_cols)
    null_cond = " OR ".join(f"{c} IS NULL" for c in key_cols)
    rows, distinct_keys, null_keys, bad_len = _query(
        slug,
        f"""SELECT count(*), count(DISTINCT ({key})),
                   count(*) FILTER (WHERE {null_cond}),
                   count(*) FILTER (WHERE length(codice_istat_comune) <> 6
                                      OR length(codice_comune_suffisso) <> 3
                                      OR codice_istat_comune <> codice_provincia || codice_comune_suffisso)
            FROM {{table}}""",
    )[0]
    assert rows > 0
    assert rows == distinct_keys
    assert null_keys == 0
    assert bad_len == 0


def test_anag_comuni_has_no_exact_duplicates() -> None:
    rows, distinct_rows = _query(
        "siope_anag_comuni_seed",
        "SELECT (SELECT count(*) FROM {table}), "
        "(SELECT count(*) FROM (SELECT DISTINCT * FROM {table}) d)",
    )[0]
    assert rows > 0
    assert rows == distinct_rows
