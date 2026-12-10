## 7. Correcciones incorporadas

**Observaciones del docente sobre las Entregas 1 y 2:** [PENDIENTE: copiar cada observación recibida y qué se cambió].

Cambios derivados de la revisión del esquema para esta entrega (`002_correcciones_integridad.sql`):

| Cambio | Por qué |
|---|---|
| Se elimina `producto_componente` | Duplicaba a `componente_combo`. |
| Se elimina `proveedor.categoria_suministro` | Repetía en texto libre la FK de categoría. |
| Estado de mesa `Disponible` pasa a `Libre` | Eran sinónimos. |
| `detalle_factura.subtotal` pasa a columna generada | Evita totales inconsistentes. |
| CHECK de totales, pagos, cierre y fechas | Integridad que no estaba declarada. |
| FK compuestas (id_venta, id_mesa) | Controlan la redundancia E1. |
| Índices únicos parciales | Una venta abierta por mesa, un turno abierto por caja, una factura vigente por venta. |
| Políticas de borrado explícitas | RESTRICT por defecto, CASCADE en entidades débiles, SET NULL en asignaciones. |

## 8. Migraciones y datos semilla

| Archivo | Contenido |
|---|---|
| 001_esquema_base.sql | Esquema base (con sustituto de `auth.users` fuera de Supabase) |
| 002_correcciones_integridad.sql | Correcciones y políticas de borrado |
| 003_funciones.sql | Funciones y operaciones transaccionales |
| 004_triggers.sql | Auditoría y validaciones |
| 005_vistas.sql | Vistas de análisis e inventario |
| 006_seguridad.sql | Roles y privilegios |
| 007_indices.sql | Índices |

El seed (`db/seed/001_datos_semilla.sql`) es determinista y ficticio. Simula del 1 de junio al 30 de noviembre de 2026 usando las mismas funciones que la aplicación: 8.181 facturas, 20.452 líneas de factura, 232 compras, 183 turnos cerrados, nómina quincenal y, para la demostración, un turno abierto con dos mesas ocupadas.

## 9. Funcionalidad avanzada

### 9.1 Funciones

| Función | Lenguaje | Qué encapsula y por qué en el servidor |
|---|---|---|
| fn_total_venta | SQL | Total de la cuenta. Una sola definición para pantalla y cobro. |
| fn_costo_producto | PL/pgSQL | Costo de materia prima, expandiendo combos. Distingue "sin receta" (NULL) de costo cero. |
| fn_preparar_comanda | PL/pgSQL | Descuenta ingredientes y deja movimiento. Bloquea en orden fijo para evitar interbloqueos. |
| fn_facturar_venta | PL/pgSQL | Cobro completo. |
| fn_recibir_compra | PL/pgSQL | Entrada de inventario y egreso opcional de caja. |
| fn_cerrar_turno | PL/pgSQL | Arqueo calculado desde el historial, no digitado. |

(`num_nonzero_pagos` es una auxiliar para determinar si el pago es mixto.)

### 9.2 Triggers

| Trigger | Tipo | Justificación (por qué no basta una restricción) |
|---|---|---|
| trg_auditar_producto / usuario / factura | Auditoría | Registra valor anterior, nuevo y quién. Ninguna restricción deja historia. |
| trg_proteger_factura | Validación | Compara fila anterior y nueva: una factura pagada solo puede anularse. |
| trg_validar_detalle_comanda | Validación | Consulta venta, comanda y producto (otras tablas). |
| trg_validar_combo | Validación | Consulta el tipo de ambos productos. |

### 9.3 Operación transaccional

`fn_facturar_venta` ejecuta como una unidad: bloquear venta y turno, crear factura, crear detalle, registrar ingresos en caja, marcar la venta pagada, cerrar comandas, liberar la mesa y anotar el historial. Si cualquier paso falla, por ejemplo pagos que no suman el total, PostgreSQL revierte todo.

**Qué pasaría sin transacción** (sentencias sueltas en autocommit): un corte después del INSERT de la factura dejaría una factura sin ingreso en caja (descuadre en el arqueo), la venta abierta (se podría cobrar dos veces) y la mesa ocupada.

`fn_preparar_comanda` es la segunda demostración: si falta el último ingrediente, los ya descontados se restauran y la comanda sigue Pendiente. Se ve en la sección 2 de la demo (`evidencia/demo.txt`).

## 10. Seguridad y datos personales

| Rol | Puede | No puede |
|---|---|---|
| rol_app | SELECT, INSERT y UPDATE operativos; ejecutar funciones; DELETE solo en líneas de comanda, compra, receta y combo | Borrar facturas o historiales; tocar auditoría; leer secretos de facturación |
| rol_analista | Solo lectura de las vistas de análisis y de catálogos de producto e ingrediente | Leer usuario, factura, venta, proveedor o nómina |

La vista `v_analisis_personal` sustituye la identidad del empleado por un seudónimo (EMP-001) y `v_analisis_ventas` omite cliente y empleado. El seudónimo es **seudonimización, no anonimización**: con pocos empleados, el rol permite deducir quién es.

Los usuarios de conexión se crean con `scripts/crear_usuarios.sql`, que recibe las contraseñas al ejecutarse. El repositorio solo contiene `.env.example` sin valores.

| Datos personales o sensibles | Medida de protección |
|---|---|
| usuario: nombre, cedula, telefono, correo, auth_id | Sin acceso para el analista; seudónimo en vista; cambios de rol auditados |
| proveedor: documento, contacto, telefono, correo, direccion | Sin acceso para el analista |
| venta.cliente, factura.cliente, venta.observacion | Excluidos de las vistas de análisis |
| pago_nomina (salarios) | Sin acceso para el analista; la app no puede modificar ni borrar |
| ai_mensaje.contenido, ai_analisis.contenido | Sin acceso para el analista (texto libre) |
| configuracion_facturacion: api_key, clave_tecnica, software_id | Ni la app los lee (privilegios por columna); el seed los deja vacíos |
| Copias de respaldo | Permisos 600, fuera del repositorio; cifrar antes de sacarlas del equipo |

En Colombia el tratamiento de datos personales lo regula la Ley 1581 de 2012; un despliegue real necesita además autorización de los titulares y política de tratamiento.

## 11. Plan de respaldos

| Aspecto | Propuesta |
|---|---|
| Comando | `./scripts/backup.sh` (pg_dump formato personalizado, verificación de lectura y SHA-256) |
| Frecuencia | Diaria a las 23:30, tras el cierre; además antes de cada migración |
| Retención | 30 días |
| Destino | Carpeta fuera del repositorio y copia cifrada en un almacenamiento externo (otra máquina o nube) |
| Pérdida máxima aceptada | Un día de operación (RPO 24 h) |
| Prueba de restauración | Mensual con `./scripts/probar_restauracion.sh` |
| Programación | `30 23 * * * /ruta/proyecto/scripts/backup.sh >> $HOME/backup.log 2>&1` |

`pg_dump` no incluye roles: `restaurar.sh` los crea desde `db/roles.sql`. Los usuarios de conexión se vuelven a crear con `crear_usuarios.sql`. La programación y la copia externa son propuesta; lo probado es el respaldo y la restauración.
