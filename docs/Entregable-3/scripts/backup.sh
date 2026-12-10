#!/usr/bin/env bash
set -euo pipefail
umask 077

base=${1:-}
archivo=${2:-}
[[ $# -eq 2 && $base =~ ^[a-z][a-z0-9_]{0,62}$ && $archivo == *.dump ]] || {
  printf 'Uso: %s base ruta/respaldo.dump\n' "$0" >&2; exit 2;
}
if [[ -e $archivo || -L $archivo ]]; then
  printf 'El respaldo ya existe: %s\n' "$archivo" >&2
  exit 1
fi

tmp=$(mktemp -- "$(dirname -- "$archivo")/.sabor-stock.XXXXXXXX")
trap 'rm -f -- "$tmp"' EXIT
pg_dump --format=custom --file="$tmp" --dbname="$base"
pg_restore --list -- "$tmp" >/dev/null
ln -T -- "$tmp" "$archivo"
printf 'Respaldo guardado: %s\n' "$archivo"
