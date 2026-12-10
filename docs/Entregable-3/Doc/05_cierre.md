## 14. Reconstrucción del sistema

Requisitos: PostgreSQL 16 o superior (`psql`, `createdb`, `pg_dump` en el PATH), Bash y un usuario con permiso para crear bases y roles.

```
cp .env.example .env        # completar y cargar: set -a; source .env; set +a
./scripts/reconstruir.sh
psql -d sabor_stock -f db/queries/consultas.sql
psql -d sabor_stock -f db/tests/verificaciones.sql
psql -d sabor_stock -f db/tests/pruebas_reglas.sql
./scripts/probar_restauracion.sh
psql -d sabor_stock -f db/demo/demo_sustentacion.sql
```

`reconstruir.sh` **borra y vuelve a crear** la base indicada. Está pensado para un PostgreSQL local, nunca para la base en producción. `indice_evidencia.sql` y la demo modifican datos o índices: reconstruir después.

## 15. Decisiones, compromisos y limitaciones

- **Anulación de facturas:** cambia el estado y queda auditada, y el arqueo la excluye si el turno sigue abierto. No reabre la venta, no devuelve inventario ni corrige un turno ya cerrado.
- **Stock:** la aplicación conserva permiso de actualizarlo directamente; la coherencia con los movimientos depende de usar las funciones.
- **Fechas:** varias columnas son `timestamp` sin zona horaria (heredado). Se debe fijar la zona del servidor; `timestamptz` sería la mejora.
- **Costos:** usan el último precio de compra, no un promedio ponderado.
- **Precio:** se fija al facturar, no al pedir.
- **Cobro:** no exige que las comandas hayan pasado por cocina.
- **Participación mínima:** reglas como "toda compra tiene al menos una línea" se validan en las funciones, no de forma declarativa.
- **Seed:** el consumo histórico se registra agregado por día, no por comanda.
- **Supabase:** las migraciones se probaron en PostgreSQL 16 local, no en un proyecto Supabase. La aplicación debe dejar de usar `producto_componente`, `categoria_suministro`, el estado `Disponible` y de insertar `detalle_factura.subtotal`. Las políticas RLS para los usuarios de la API quedan fuera de este alcance.

## 16. Declaración de uso de inteligencia artificial

**Herramienta:** Claude (Anthropic).

**Para qué se usó:** a partir del esquema del grupo y la guía del curso, el asistente redactó las migraciones 001 a 007 (la 001 reordena y transcribe el esquema del grupo), el seed, las funciones, los triggers, los roles, las consultas, los scripts de respaldo, los diagramas, el diccionario y el texto de este documento, incluidos el planteamiento, los requisitos y los supuestos.

**Verificación hecha por el asistente:** reconstrucción desde una base vacía en PostgreSQL 16, comprobaciones cruzadas de totales, pruebas de operaciones prohibidas, ejecución de la demo y una restauración comparada tabla por tabla (carpeta `evidencia/`).

**Verificación hecha por el grupo:** [PENDIENTE: describir qué revisó, corrigió y ejecutó cada integrante].

No se entregaron datos personales reales al asistente; los datos semilla son ficticios.
