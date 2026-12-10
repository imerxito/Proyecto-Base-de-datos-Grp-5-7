#!/usr/bin/env bash
set -euo pipefail
umask 077

base=${1:-sabor_stock}
raiz=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
[[ $# -le 1 && $base =~ ^[a-z][a-z0-9_]{0,62}$ && $base != postgres && $base != template0 && $base != template1 ]] || {
  printf 'Uso: %s [base_nueva]\n' "$0" >&2; exit 2;
}

if [[ -d $raiz/Base_de_datos ]]; then
  migraciones=$raiz/Base_de_datos
  semilla=$migraciones/001_datos_semilla.sql
  roles=$migraciones/roles.sql
else
  migraciones=$raiz/db/migrations
  semilla=$raiz/db/seed/001_datos_semilla.sql
  roles=$raiz/db/roles.sql
fi

archivos=(
  001_esquema_base.sql
  002_correcciones_integridad.sql
  003_funciones.sql
  004_triggers.sql
  005_vistas.sql
  006_seguridad.sql
  007_indices.sql
)
for f in "$roles" "$semilla" "${archivos[@]/#/$migraciones/}"; do
  [[ -r $f ]] || { printf 'Falta el archivo: %s\n' "$f" >&2; exit 1; }
done

createdb --maintenance-db=postgres --template=template0 -- "$base"
trap 'rc=$?; if (( rc != 0 )); then dropdb --maintenance-db=postgres --if-exists -- "$base" || :; fi' EXIT

psql -X -v ON_ERROR_STOP=1 --dbname="$base" --file="$roles"
for f in "${archivos[@]}"; do
  printf 'Aplicando %s\n' "$f"
  psql -X -v ON_ERROR_STOP=1 --dbname="$base" --file="$migraciones/$f"
done
psql -X -v ON_ERROR_STOP=1 --dbname="$base" --file="$semilla"
printf 'Base reconstruida: %s\n' "$base"
