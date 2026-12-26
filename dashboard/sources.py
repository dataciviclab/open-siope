"""Data sources for the SIOPE dashboard — wraps DuckDB + GCS."""

from __future__ import annotations

from pathlib import Path

import streamlit as st
from lab_connectors.duckdb.queries import (
    load_mart_table,
    query_clean,
    years_from_registry,
)
from lab_connectors.registry import load_registry

PREFIX = "siope/"

_registry = load_registry(Path(__file__).parent.parent / "registry" / "registry.json")
_all_years = years_from_registry(_registry)
YEARS = list(range(min(_all_years), max(_all_years) + 1)) if _all_years else []

_registry_by_slug = {ds.slug: ds for ds in _registry.datasets}


# ── bilancio unificato ──────────────────────────────────────────────


def query_bilancio(sql: str, years: tuple[int, ...] = tuple(YEARS)):
    return query_clean("siope_bilancio_unificato", sql, list(years), prefix=PREFIX)


# ── entrate ─────────────────────────────────────────────────────────


def query_entrate(sql: str, years: tuple[int, ...] = tuple(YEARS)):
    return query_clean("siope_entrate", sql, list(years), prefix=PREFIX)


# ── uscite ──────────────────────────────────────────────────────────


def query_uscite(sql: str, years: tuple[int, ...] = tuple(YEARS)):
    return query_clean("siope_uscite", sql, list(years), prefix=PREFIX)


# ── anagrafica enti (MART) ──────────────────────────────────────────

_ANAG_ENTI_SLUG = "siope_anag_enti_seed"
_ANAG_ENTI_TABLE = "siope_anag_enti_seed"


def _registry_year(slug: str, default: int) -> int:
    dataset = _registry_by_slug.get(slug)
    period = getattr(dataset, "period", None) if dataset is not None else None
    if isinstance(period, dict):
        end = period.get("end")
    else:
        end = getattr(period, "end", None)
    return int(end) if end else default


# L'anagrafica popolazione SIOPE ha un'unica partizione (2026): è uno
# snapshot unico, usato come riferimento per tutti gli anni del grafico.
ANAG_ENTI_YEAR = _registry_year(_ANAG_ENTI_SLUG, 2026)


@st.cache_data(ttl=3600, show_spinner=False)
def load_anagrafica_enti():
    """Anagrafica enti (popolazione) dal MART pubblico.

    Usa l'unica partizione disponibile (``ANAG_ENTI_YEAR``, oggi 2026) come
    riferimento per tutti gli anni del grafico: la popolazione è uno snapshot,
    non un dato annuale.
    """
    return load_mart_table(
        _ANAG_ENTI_SLUG,
        _ANAG_ENTI_TABLE,
        ANAG_ENTI_YEAR,
        prefix=PREFIX,
        registry=_registry,
    )


@st.cache_data(ttl=3600, show_spinner=False)
def get_comparti(year: int = 2026):
    """Return list of (codice, descrizione) for all comparti in the data."""
    df = query_bilancio("""
        SELECT DISTINCT codice_comparto, descrizione_comparto
        FROM clean_input
        WHERE codice_comparto IS NOT NULL
        ORDER BY codice_comparto
    """, years=(year,))
    return list(zip(df["codice_comparto"], df["descrizione_comparto"]))


def get_registry():
    return _registry


def get_registry_by_slug():
    return _registry_by_slug

