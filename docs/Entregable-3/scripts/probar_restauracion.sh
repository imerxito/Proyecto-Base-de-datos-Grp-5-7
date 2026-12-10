#!/usr/bin/env bash
set -euo pipefail
umask 077

origen=${1:-sabor_stock}
dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
[[ $# -le 1 && $origen =~ ^[a-z][a-z0-9_]{0,62}$ ]] || {
  printf 'Uso: %s [base_origen]\n' "$0" >&2; exit 2;
}

tmp=$(mktemp -d)
copia="sabor_copia_$(date +%s)_$$"
restaurada=0
limpiar() {
  local rc=$?
  if (( restaurada )); then
    dropdb --maintenance-db=postgres --if-exists -- "$copia" || rc=1
  fi
  rm -rf -- "$tmp"
  exit "$rc"
}
trap limpiar EXIT

huella_esquema() {
  # pg_dump puede reubicar los casts equivalentes de los CHECK al restaurarlos.
  pg_dump --schema-only --dbname="$1" |
    sed -E '/^\\(un)?restrict /d' |
    sed -E '/CONSTRAINT .* CHECK .*ANY /s/\(\(ARRAY\[([^][]+)\]\)::text\[\]\)/(ARRAY[\1])/g' |
    sed -E "/CONSTRAINT .* CHECK .*ANY /s/\\(('([^']|'')*'::character varying)\\)::text/\\1/g" |
    sha256sum | cut -d ' ' -f 1
}

huella_datos() {
  psql -X -qAt -v ON_ERROR_STOP=1 --dbname="$1" <<'SQL' | sha256sum | cut -d ' ' -f 1
BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ READ ONLY;
SET LOCAL TimeZone = 'UTC';
SET LOCAL DateStyle = 'ISO, YMD';
SET LOCAL bytea_output = 'hex';
SET LOCAL IntervalStyle = 'iso_8601';
SET LOCAL search_path = pg_catalog;

SELECT format(
  'SELECT %L; SELECT to_jsonb(fila)::text FROM ONLY %I.%I fila ORDER BY to_jsonb(fila)::text COLLATE "C";',
  format('TABLA %I.%I', n.nspname, c.relname), n.nspname, c.relname)
FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE c.relkind IN ('r', 'm') AND n.nspname <> 'information_schema' AND n.nspname !~ '^pg_'
ORDER BY n.nspname COLLATE "C", c.relname COLLATE "C"
\gexec

SELECT format(
  'SELECT %L; SELECT last_value, is_called FROM %I.%I;',
  format('SECUENCIA %I.%I', n.nspname, c.relname), n.nspname, c.relname)
FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE c.relkind = 'S' AND n.nspname <> 'information_schema' AND n.nspname !~ '^pg_'
ORDER BY n.nspname COLLATE "C", c.relname COLLATE "C"
\gexec

COMMIT;
SQL
}

"$dir/backup.sh" "$origen" "$tmp/origen.dump"
"$dir/restaurar.sh" "$tmp/origen.dump" "$copia"
restaurada=1

esquema_origen=$(huella_esquema "$origen")
esquema_copia=$(huella_esquema "$copia")
datos_origen=$(huella_datos "$origen")
datos_copia=$(huella_datos "$copia")

if [[ $esquema_origen != "$esquema_copia" || $datos_origen != "$datos_copia" ]]; then
  [[ $esquema_origen == "$esquema_copia" ]] || printf 'Difieren el esquema o los permisos.\n' >&2
  [[ $datos_origen == "$datos_copia" ]] || printf 'Difieren los datos o las secuencias.\n' >&2
  printf 'RESULTADO: origen y copia DIFERENTES\n' >&2
  exit 1
fi

printf 'Esquema y permisos SHA-256: %s\n' "$esquema_origen"
printf 'Datos y secuencias SHA-256: %s\n' "$datos_origen"
printf 'RESULTADO: origen y copia IDÉNTICOS\n'
