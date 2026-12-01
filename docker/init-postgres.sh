#!/bin/sh
set -eu

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<'SQL'
\getenv elt_password HORIZON_ELT_PASSWORD
\getenv bi_password HORIZON_BI_PASSWORD
\getenv loyalty_password LOYALTY_PASSWORD

CREATE ROLE horizon_elt LOGIN PASSWORD :'elt_password';
CREATE ROLE horizon_bi LOGIN PASSWORD :'bi_password';
CREATE ROLE loyalty_source LOGIN PASSWORD :'loyalty_password';

CREATE DATABASE horizon OWNER horizon_elt;
CREATE DATABASE loyalty_db OWNER loyalty_source;
SQL
