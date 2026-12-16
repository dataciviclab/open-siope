select distinct
    normalize_string(column2) || normalize_string(column0) as codice_istat_comune,
    normalize_string(column1) as denominazione_comune,
    normalize_string(column2) as codice_provincia,
    normalize_string(column0) as codice_comune_suffisso
from raw_input;
