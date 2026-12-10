# Diccionario de datos — Sabor & Stock, Entrega 3

Fuentes: [migración 001](Base_de_datos/001_esquema_base.sql) y [migración 002](Base_de_datos/002_correcciones_integridad.sql). Véase el [modelo EER](Diagramas/Diagrama.md).

Se documenta la definición mínima de auth.users para PostgreSQL sin Supabase. «Admite NULL» indica la nulabilidad de la columna.

## `auth.users`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id` | `uuid` | No | PK | — | — |


## `unidad_medida`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_unidad` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `nombre` | `character varying` | No | UQ | — | — |
| `abreviatura` | `character varying` | No | UQ | — | — |
| `descripcion` | `character varying` | Sí | — | — | — |
| `activo` | `boolean` | No | — | `DEFAULT true` | — |


## `categoria`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_categoria` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `nombre` | `character varying` | No | UQ | — | — |
| `descripcion` | `character varying` | Sí | — | — | — |
| `activo` | `boolean` | No | — | `DEFAULT true` | — |


## `categoria_ingrediente`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_categoria_ingrediente` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `nombre` | `character varying` | No | UQ | — | — |
| `activo` | `boolean` | No | — | `DEFAULT true` | — |


## `usuario`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_usuario` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `auth_id` | `uuid` | Sí | FK, UQ | — | — |
| `nombre` | `character varying` | No | — | — | — |
| `cedula` | `character varying` | No | UQ | — | — |
| `telefono` | `character varying` | Sí | — | — | — |
| `correo` | `character varying` | No | UQ | — | — |
| `rol` | `character varying` | No | — | `DEFAULT 'Caja'::character varying` | `Dueno`, `Administrador`, `Cocinero`, `Mesero`, `Caja` |
| `fecha_registro` | `timestamp with time zone` | No | — | `DEFAULT now()` | — |
| `activo` | `boolean` | No | — | `DEFAULT true` | — |

- FK (`auth_id`) → `auth.users` (`id`).

## `seccion`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_seccion` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `nombre` | `character varying` | No | UQ | — | — |
| `orden` | `integer` | No | — | `DEFAULT 0` | — |
| `limite_mesas` | `integer` | No | — | `DEFAULT 10` | `(limite_mesas > 0)` |


## `mesa`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_mesa` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `numero` | `integer` | No | UQ | — | — |
| `estado` | `character varying` | No | — | `DEFAULT 'Libre'::character varying` | `(estado IN ('Libre','Ocupada','Reservada','Pagando'))` |
| `id_seccion` | `integer` | No | FK | — | — |
| `id_usuario` | `integer` | Sí | FK | — | — |
| `capacidad` | `integer` | No | — | `DEFAULT 4` | `(capacidad > 0)` |

- FK (`id_seccion`) → `seccion` (`id_seccion`).
- FK (`id_usuario`) → `usuario` (`id_usuario`).

## `proveedor`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_proveedor` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `documento` | `character varying` | Sí | UQ | — | — |
| `nombre` | `character varying` | No | — | — | — |
| `contacto` | `character varying` | Sí | — | — | — |
| `telefono` | `character varying` | Sí | — | — | — |
| `correo` | `character varying` | Sí | — | — | — |
| `direccion` | `character varying` | Sí | — | — | — |
| `activo` | `boolean` | No | — | `DEFAULT true` | — |
| `id_categoria_ingrediente` | `integer` | Sí | FK | — | — |

- FK (`id_categoria_ingrediente`) → `categoria_ingrediente` (`id_categoria_ingrediente`).

## `ingrediente`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_ingrediente` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `codigo` | `character varying` | No | UQ | — | — |
| `nombre` | `character varying` | No | — | — | — |
| `id_unidad` | `integer` | No | FK | — | — |
| `id_categoria_ingrediente` | `integer` | Sí | FK | — | — |
| `stock` | `numeric` | No | — | `DEFAULT 0` | `(stock >= 0::numeric)` |
| `stock_minimo` | `numeric` | No | — | `DEFAULT 0` | `(stock_minimo >= 0::numeric)` |
| `stock_maximo` | `numeric` | No | — | `DEFAULT 0` | `(stock_maximo >= 0::numeric)` |
| `precio_referencia` | `numeric` | No | — | `DEFAULT 0` | `(precio_referencia >= 0::numeric)` |
| `caducidad` | `date` | Sí | — | — | — |
| `activo` | `boolean` | No | — | `DEFAULT true` | — |

- FK (`id_unidad`) → `unidad_medida` (`id_unidad`).
- FK (`id_categoria_ingrediente`) → `categoria_ingrediente` (`id_categoria_ingrediente`).
- `ingrediente_rango_check`: `CHECK (stock_maximo >= stock_minimo)`.

## `producto`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_producto` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `codigo` | `character varying` | No | UQ | — | — |
| `nombre` | `character varying` | No | — | — | — |
| `id_categoria` | `integer` | No | FK | — | — |
| `precio_venta` | `numeric` | No | — | — | `(precio_venta >= 0::numeric)` |
| `descripcion` | `character varying` | Sí | — | — | — |
| `activo` | `boolean` | No | — | `DEFAULT true` | — |
| `tipo` | `character varying` | No | — | `DEFAULT 'cocina'::character varying` | `cocina`, `directo`, `paquete` |

- FK (`id_categoria`) → `categoria` (`id_categoria`).

## `receta`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_producto` | `integer` | No | PK, FK | — | — |
| `id_ingrediente` | `integer` | No | PK, FK | — | — |
| `cantidad` | `numeric` | No | — | — | `(cantidad > 0::numeric)` |

- FK (`id_producto`) → `producto` (`id_producto`).
- FK (`id_ingrediente`) → `ingrediente` (`id_ingrediente`).

## `componente_combo`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_combo` | `integer` | No | PK, FK | — | — |
| `id_producto_hijo` | `integer` | No | PK, FK | — | — |
| `cantidad` | `integer` | No | — | `DEFAULT 1` | `(cantidad > 0)` |

- FK (`id_combo`) → `producto` (`id_producto`).
- FK (`id_producto_hijo`) → `producto` (`id_producto`).
- `componente_combo_no_reflexivo`: `CHECK (id_combo <> id_producto_hijo)`.

## `compra`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_compra` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `id_proveedor` | `integer` | No | FK | — | — |
| `fecha` | `timestamp without time zone` | No | — | `DEFAULT CURRENT_TIMESTAMP` | — |
| `estado` | `character varying` | No | — | `DEFAULT 'REGISTRADA'::character varying` | `REGISTRADA`, `RECIBIDA`, `ANULADA` |
| `total` | `numeric` | No | — | `DEFAULT 0` | `(total >= 0::numeric)` |
| `factura` | `character varying` | Sí | — | — | — |

- FK (`id_proveedor`) → `proveedor` (`id_proveedor`).

## `detalle_compra`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_compra` | `integer` | No | PK, FK | — | — |
| `id_ingrediente` | `integer` | No | PK, FK | — | — |
| `cantidad` | `numeric` | No | — | — | `(cantidad > 0::numeric)` |
| `precio_aplicado` | `numeric` | No | — | — | `(precio_aplicado >= 0::numeric)` |

- FK (`id_compra`) → `compra` (`id_compra`).
- FK (`id_ingrediente`) → `ingrediente` (`id_ingrediente`).

## `movimiento_inventario`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_movimiento` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `id_ingrediente` | `integer` | No | FK | — | — |
| `tipo` | `character varying` | No | — | — | `ENTRADA`, `SALIDA`, `AJUSTE` |
| `cantidad` | `numeric` | No | — | — | `(cantidad > 0::numeric)` |
| `fecha` | `timestamp without time zone` | No | — | `DEFAULT CURRENT_TIMESTAMP` | — |
| `motivo` | `character varying` | No | — | — | — |

- FK (`id_ingrediente`) → `ingrediente` (`id_ingrediente`).

## `venta`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_venta` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `id_mesa` | `integer` | Sí | FK | — | — |
| `cliente` | `character varying` | No | — | `DEFAULT 'Cliente General'::character varying` | — |
| `personas` | `integer` | No | — | `DEFAULT 2` | `(personas > 0)` |
| `id_usuario` | `integer` | Sí | FK | — | — |
| `estado` | `character varying` | No | — | `DEFAULT 'Abierta'::character varying` | `Abierta`, `Pagada`, `Anulada` |
| `fecha_apertura` | `timestamp without time zone` | No | — | `DEFAULT CURRENT_TIMESTAMP` | — |
| `fecha_cierre` | `timestamp without time zone` | Sí | — | — | — |
| `observacion` | `character varying` | Sí | — | — | — |

- FK (`id_mesa`) → `mesa` (`id_mesa`).
- FK (`id_usuario`) → `usuario` (`id_usuario`).
- `venta_fechas_check`: `CHECK (fecha_cierre IS NULL OR fecha_cierre >= fecha_apertura)`.
- `venta_id_mesa_unq`: `UNIQUE (id_venta, id_mesa)`.
- `venta_una_abierta_por_mesa`: `UNIQUE (id_mesa) WHERE estado = 'Abierta'`.

## `comanda`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_comanda` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `id_venta` | `integer` | No | FK | — | — |
| `id_usuario` | `integer` | Sí | FK | — | — |
| `estado` | `character varying` | No | — | `DEFAULT 'Pendiente'::character varying` | `Pendiente`, `En preparación`, `Lista`, `Entregada`, `Cerrado` |
| `observacion` | `character varying` | Sí | — | — | — |
| `fecha_creacion` | `timestamp without time zone` | No | — | `DEFAULT CURRENT_TIMESTAMP` | — |
| `fecha_despachada` | `timestamp without time zone` | Sí | — | — | — |

- FK (`id_venta`) → `venta` (`id_venta`).
- FK (`id_usuario`) → `usuario` (`id_usuario`).

## `detalle_comanda`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_detalle_comanda` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `id_comanda` | `integer` | No | FK | — | — |
| `id_producto` | `integer` | No | FK | — | — |
| `cantidad` | `integer` | No | — | — | `(cantidad > 0)` |
| `nota` | `character varying` | Sí | — | — | — |

- FK (`id_comanda`) → `comanda` (`id_comanda`).
- FK (`id_producto`) → `producto` (`id_producto`).

## `factura`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_factura` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `id_venta` | `integer` | Sí | FK | — | — |
| `id_mesa` | `integer` | Sí | FK | — | — |
| `id_usuario` | `integer` | No | FK | — | — |
| `cliente` | `character varying` | No | — | `DEFAULT 'Cliente General'::character varying` | — |
| `fecha_emision` | `timestamp without time zone` | No | — | `DEFAULT CURRENT_TIMESTAMP` | — |
| `subtotal` | `numeric` | No | — | `DEFAULT 0` | `(subtotal >= 0::numeric)` |
| `descuento` | `numeric` | No | — | `DEFAULT 0` | `(descuento >= 0::numeric)` |
| `propina` | `numeric` | No | — | `DEFAULT 0` | `(propina >= 0::numeric)` |
| `total_pagar` | `numeric` | No | — | `DEFAULT 0` | `(total_pagar >= 0::numeric)` |
| `metodo_pago` | `character varying` | No | — | `DEFAULT 'efectivo'::character varying` | `efectivo`, `tarjeta`, `transferencia`, `mixto` |
| `monto_efectivo` | `numeric` | No | — | `DEFAULT 0` | `(monto_efectivo >= 0::numeric)` |
| `monto_tarjeta` | `numeric` | No | — | `DEFAULT 0` | `(monto_tarjeta >= 0::numeric)` |
| `monto_transferencia` | `numeric` | No | — | `DEFAULT 0` | `(monto_transferencia >= 0::numeric)` |
| `estado` | `character varying` | No | — | `DEFAULT 'Pagada'::character varying` | `Pagada`, `Pendiente`, `Anulada` |

- FK (`id_venta`) → `venta` (`id_venta`).
- FK (`id_mesa`) → `mesa` (`id_mesa`).
- FK (`id_usuario`) → `usuario` (`id_usuario`).
- FK (`id_venta`, `id_mesa`) → `venta` (`id_venta`, `id_mesa`).
- `factura_una_vigente_por_venta`: `UNIQUE (id_venta) WHERE estado <> 'Anulada'`.
- `factura_total_check`: `CHECK (total_pagar = subtotal - descuento + propina)`.
- `factura_pagos_check`: `CHECK (estado <> 'Pagada' OR monto_efectivo + monto_tarjeta + monto_transferencia = total_pagar)`.

## `detalle_factura`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_detalle_factura` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `id_factura` | `integer` | No | FK | — | — |
| `id_producto` | `integer` | No | FK | — | — |
| `cantidad` | `integer` | No | — | — | `(cantidad > 0)` |
| `precio_unitario` | `numeric` | No | — | — | `(precio_unitario >= 0::numeric)` |
| `subtotal` | `numeric` | Sí | — | `GENERATED ALWAYS AS (cantidad * precio_unitario) STORED` | — |

- FK (`id_factura`) → `factura` (`id_factura`).
- FK (`id_producto`) → `producto` (`id_producto`).

## `caja`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_caja` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `nombre` | `character varying` | Sí | — | — | — |
| `activo` | `boolean` | No | — | `DEFAULT true` | — |


## `turno_caja`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_turno_caja` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `id_caja` | `integer` | No | FK | — | — |
| `id_usuario_apertura` | `integer` | No | FK | — | — |
| `id_usuario_cierre` | `integer` | Sí | FK | — | — |
| `fecha_apertura` | `timestamp without time zone` | No | — | `DEFAULT CURRENT_TIMESTAMP` | — |
| `fecha_cierre` | `timestamp without time zone` | Sí | — | — | — |
| `monto_inicial` | `numeric` | No | — | — | `(monto_inicial >= 0::numeric)` |
| `monto_final` | `numeric` | Sí | — | — | `(monto_final IS NULL OR monto_final >= 0::numeric)` |
| `estado` | `character varying` | No | — | `DEFAULT 'Abierto'::character varying` | `Abierto`, `Cerrado` |
| `ventas_efectivo` | `numeric` | No | — | `DEFAULT 0` | `(ventas_efectivo >= 0::numeric)` |
| `ventas_tarjeta` | `numeric` | No | — | `DEFAULT 0` | `(ventas_tarjeta >= 0::numeric)` |
| `ventas_transferencia` | `numeric` | No | — | `DEFAULT 0` | `(ventas_transferencia >= 0::numeric)` |
| `total_generado` | `numeric` | No | — | `DEFAULT 0` | `(total_generado >= 0::numeric)` |
| `egresos_totales` | `numeric` | No | — | `DEFAULT 0` | `(egresos_totales >= 0::numeric)` |
| `diferencia` | `numeric` | No | — | `DEFAULT 0` | — |

- FK (`id_caja`) → `caja` (`id_caja`).
- FK (`id_usuario_apertura`) → `usuario` (`id_usuario`).
- FK (`id_usuario_cierre`) → `usuario` (`id_usuario`).
- `turno_uno_abierto_por_caja`: `UNIQUE (id_caja) WHERE estado = 'Abierto'`.
- `turno_total_check`: `CHECK (total_generado = ventas_efectivo + ventas_tarjeta + ventas_transferencia)`.
- `turno_cierre_check`: `CHECK ((estado = 'Abierto' AND fecha_cierre IS NULL) OR (estado = 'Cerrado' AND fecha_cierre IS NOT NULL AND monto_final IS NOT NULL AND id_usuario_cierre IS NOT NULL))`.

## `historial_caja`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_historial_caja` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `id_turno_caja` | `integer` | No | FK | — | — |
| `id_usuario` | `integer` | No | FK | — | — |
| `id_factura` | `integer` | Sí | FK | — | — |
| `metodo_pago` | `character varying` | No | — | — | `efectivo`, `tarjeta`, `transferencia` |
| `tipo_pago` | `character varying` | No | — | — | `ingreso`, `egreso` |
| `monto` | `numeric` | No | — | — | `(monto >= 0::numeric)` |
| `descripcion` | `character varying` | Sí | — | — | — |
| `fecha_movimiento` | `timestamp without time zone` | No | — | `DEFAULT CURRENT_TIMESTAMP` | — |

- FK (`id_turno_caja`) → `turno_caja` (`id_turno_caja`).
- FK (`id_usuario`) → `usuario` (`id_usuario`).
- FK (`id_factura`) → `factura` (`id_factura`).

## `historial_mesa`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_historial_mesa` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `id_mesa` | `integer` | No | FK | — | — |
| `id_venta` | `integer` | Sí | FK | — | — |
| `id_usuario` | `integer` | No | FK | — | — |
| `estado` | `character varying` | No | — | — | `(estado IN ('Libre','Ocupada','Reservada','Pagando'))` |
| `monto` | `numeric` | Sí | — | — | `(monto IS NULL OR monto >= 0::numeric)` |
| `motivo` | `character varying` | Sí | — | — | — |
| `fecha_accion` | `timestamp without time zone` | No | — | `DEFAULT CURRENT_TIMESTAMP` | — |

- FK (`id_mesa`) → `mesa` (`id_mesa`).
- FK (`id_venta`) → `venta` (`id_venta`).
- FK (`id_usuario`) → `usuario` (`id_usuario`).
- FK (`id_venta`, `id_mesa`) → `venta` (`id_venta`, `id_mesa`).

## `pago_nomina`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_pago_nomina` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `id_usuario` | `integer` | No | FK | — | — |
| `id_turno_caja` | `integer` | Sí | FK | — | — |
| `monto_base` | `numeric` | No | — | `DEFAULT 0` | `(monto_base >= 0::numeric)` |
| `bono` | `numeric` | No | — | `DEFAULT 0` | `(bono >= 0::numeric)` |
| `monto_total` | `numeric` | No | — | `DEFAULT 0` | `(monto_total >= 0::numeric)` |
| `metodo_pago` | `character varying` | No | — | `DEFAULT 'efectivo'::character varying` | `efectivo`, `tarjeta`, `transferencia` |
| `fecha` | `timestamp without time zone` | No | — | `DEFAULT CURRENT_TIMESTAMP` | — |

- FK (`id_usuario`) → `usuario` (`id_usuario`).
- FK (`id_turno_caja`) → `turno_caja` (`id_turno_caja`).
- `nomina_total_check`: `CHECK (monto_total = monto_base + bono)`.

## `ai_conversacion`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_conversacion` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `id_usuario` | `integer` | Sí | FK | — | — |
| `titulo` | `character varying` | No | — | `DEFAULT 'Nueva conversación'::character varying` | — |
| `contexto` | `character varying` | No | — | `DEFAULT 'general'::character varying` | — |
| `archivada` | `boolean` | No | — | `DEFAULT false` | — |
| `fecha_creacion` | `timestamp without time zone` | No | — | `DEFAULT CURRENT_TIMESTAMP` | — |
| `fecha_actualizacion` | `timestamp without time zone` | No | — | `DEFAULT CURRENT_TIMESTAMP` | — |

- FK (`id_usuario`) → `usuario` (`id_usuario`).

## `ai_mensaje`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_mensaje` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `id_conversacion` | `integer` | No | FK | — | — |
| `rol` | `character varying` | No | — | — | `user`, `assistant`, `system` |
| `contenido` | `text` | No | — | — | — |
| `tokens_entrada` | `integer` | Sí | — | — | — |
| `tokens_salida` | `integer` | Sí | — | — | — |
| `metadata` | `jsonb` | No | — | `DEFAULT '{}'::jsonb` | — |
| `fecha` | `timestamp without time zone` | No | — | `DEFAULT CURRENT_TIMESTAMP` | — |

- FK (`id_conversacion`) → `ai_conversacion` (`id_conversacion`).

## `ai_analisis`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_analisis` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `id_usuario` | `integer` | Sí | FK | — | — |
| `tipo` | `character varying` | No | — | `DEFAULT 'general'::character varying` | — |
| `titulo` | `character varying` | No | — | — | — |
| `resumen` | `text` | Sí | — | — | — |
| `contenido` | `jsonb` | No | — | `DEFAULT '{}'::jsonb` | — |
| `periodo_inicio` | `date` | Sí | — | — | — |
| `periodo_fin` | `date` | Sí | — | — | — |
| `fecha_creacion` | `timestamp without time zone` | No | — | `DEFAULT CURRENT_TIMESTAMP` | — |

- FK (`id_usuario`) → `usuario` (`id_usuario`).

## `reporte`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_reporte` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `tipo` | `character varying` | No | — | `DEFAULT 'DIARIO'::character varying` | `DIARIO`, `SEMANAL` |
| `fecha_inicio` | `date` | No | — | — | — |
| `fecha_fin` | `date` | No | — | — | — |
| `contenido` | `text` | No | — | — | — |
| `fecha_creacion` | `timestamp without time zone` | No | — | `DEFAULT CURRENT_TIMESTAMP` | — |

- `reporte_fechas_check`: `CHECK (fecha_fin >= fecha_inicio)`.

## `configuracion_negocio`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id` | `integer` | No | PK | `DEFAULT 1` | `(id = 1)` |
| `nombre` | `character varying` | No | — | `DEFAULT 'Sabor & Stock'::character varying` | — |
| `nit` | `character varying` | Sí | — | — | — |
| `direccion` | `character varying` | Sí | — | — | — |
| `telefono` | `character varying` | Sí | — | — | — |
| `email` | `character varying` | Sí | — | — | — |
| `moneda` | `character varying` | No | — | `DEFAULT 'COP'::character varying` | — |
| `logo_url` | `character varying` | Sí | — | — | — |
| `actualizado_en` | `timestamp without time zone` | No | — | `DEFAULT CURRENT_TIMESTAMP` | — |


## `impresora`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_impresora` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `nombre` | `character varying` | No | UQ | — | — |
| `tipo` | `character varying` | No | — | `DEFAULT 'Red (IP)'::character varying` | `USB`, `Red (IP)`, `Bluetooth` |
| `direccion` | `character varying` | No | — | — | — |
| `activa` | `boolean` | No | — | `DEFAULT true` | — |
| `auto_print` | `boolean` | No | — | `DEFAULT true` | — |


## `ruta_impresion`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_ruta` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `id_categoria` | `integer` | No | FK, UQ | — | — |
| `id_impresora` | `integer` | Sí | FK | — | — |

- FK (`id_categoria`) → `categoria` (`id_categoria`).
- FK (`id_impresora`) → `impresora` (`id_impresora`).

## `metodo_pago_config`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id_metodo` | `integer` | No | PK | `GENERATED ALWAYS AS IDENTITY` | — |
| `nombre` | `character varying` | No | — | — | — |
| `tipo` | `character varying` | No | — | — | `efectivo`, `tarjeta`, `transferencia`, `qr` |
| `activo` | `boolean` | No | — | `DEFAULT true` | — |
| `requiere_referencia` | `boolean` | No | — | `DEFAULT false` | — |
| `cuenta_destino` | `character varying` | Sí | — | — | — |


## `configuracion_facturacion`

| Campo | Tipo PostgreSQL | Admite NULL | Clave | Predeterminado o generación | Validación |
| --- | --- | --- | --- | --- | --- |
| `id` | `integer` | No | PK | `DEFAULT 1` | `(id = 1)` |
| `habilitada` | `boolean` | No | — | `DEFAULT false` | — |
| `entorno` | `character varying` | No | — | `DEFAULT 'pruebas'::character varying` | `pruebas`, `produccion` |
| `resolucion` | `character varying` | Sí | — | — | — |
| `prefijo` | `character varying` | Sí | — | — | — |
| `rango_inicial` | `integer` | Sí | — | — | — |
| `rango_final` | `integer` | Sí | — | — | — |
| `fecha_inicio` | `date` | Sí | — | — | — |
| `fecha_fin` | `date` | Sí | — | — | — |
| `clave_tecnica` | `character varying` | Sí | — | — | — |
| `software_id` | `character varying` | Sí | — | — | — |
| `api_key` | `character varying` | Sí | — | — | — |
| `certificado_cargado` | `boolean` | No | — | `DEFAULT false` | — |
| `actualizado_en` | `timestamp without time zone` | No | — | `DEFAULT CURRENT_TIMESTAMP` | — |
