#!/usr/bin/env bash
set -euo pipefail
umask 077

archivo=${1:-}
destino=${2:-}
[[ $# -eq 2 && -f $archivo && -r $archivo && $destino =~ ^[a-z][a-z0-9_]{0,62}$ && $destino != postgres && $destino != template0 && $destino != template1 ]] || {
  printf 'Uso: %s ruta/respaldo.dump base_nueva\n' "$0" >&2; exit 2;
}

pg_restore --list -- "$archivo" >/dev/null
createdb --maintenance-db=postgres --template=template0 -- "$destino"
trap 'rc=$?; if (( rc != 0 )); then dropdb --maintenance-db=postgres --if-exists -- "$destino" || :; fi' EXIT
pg_restore --single-transaction --exit-on-error --dbname="$destino" -- "$archivo"
printf 'Respaldo restaurado en: %s\n' "$destino"
