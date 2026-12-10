# Esquema relacional — Sabor & Stock, Entrega 3

Fuentes: [migración 001](Base_de_datos/001_esquema_base.sql) y [migración 002](Base_de_datos/002_correcciones_integridad.sql). Véase el [modelo EER](Diagramas/Diagrama.md).

Las tablas pertenecen al esquema public salvo auth.users. PK: clave primaria. FK: clave foránea. UQ: clave única.

| Tabla | PK | UQ adicionales |
| --- | --- | --- |
| `auth.users` | `id` | — |
| `unidad_medida` | `id_unidad` | `nombre`; `abreviatura` |
| `categoria` | `id_categoria` | `nombre` |
| `categoria_ingrediente` | `id_categoria_ingrediente` | `nombre` |
| `usuario` | `id_usuario` | `auth_id`; `cedula`; `correo` |
| `seccion` | `id_seccion` | `nombre` |
| `mesa` | `id_mesa` | `numero` |
| `proveedor` | `id_proveedor` | `documento` |
| `ingrediente` | `id_ingrediente` | `codigo` |
| `producto` | `id_producto` | `codigo` |
| `receta` | `id_producto`, `id_ingrediente` | — |
| `componente_combo` | `id_combo`, `id_producto_hijo` | — |
| `compra` | `id_compra` | — |
| `detalle_compra` | `id_compra`, `id_ingrediente` | — |
| `movimiento_inventario` | `id_movimiento` | — |
| `venta` | `id_venta` | `id_venta`, `id_mesa` |
| `comanda` | `id_comanda` | — |
| `detalle_comanda` | `id_detalle_comanda` | — |
| `factura` | `id_factura` | — |
| `detalle_factura` | `id_detalle_factura` | — |
| `caja` | `id_caja` | — |
| `turno_caja` | `id_turno_caja` | — |
| `historial_caja` | `id_historial_caja` | — |
| `historial_mesa` | `id_historial_mesa` | — |
| `pago_nomina` | `id_pago_nomina` | — |
| `ai_conversacion` | `id_conversacion` | — |
| `ai_mensaje` | `id_mensaje` | — |
| `ai_analisis` | `id_analisis` | — |
| `reporte` | `id_reporte` | — |
| `configuracion_negocio` | `id` | — |
| `impresora` | `id_impresora` | `nombre` |
| `ruta_impresion` | `id_ruta` | `id_categoria` |
| `metodo_pago_config` | `id_metodo` | — |
| `configuracion_facturacion` | `id` | — |

## Claves foráneas y políticas de borrado

La cardinalidad indica cuántas filas padre puede referenciar cada fila hija. Las claves foráneas compuestas usan MATCH SIMPLE.

| Tabla hija | FK | Tabla y columnas padre | Cardinalidad hija → padre | ON DELETE | ON UPDATE |
| --- | --- | --- | --- | --- | --- |
| `usuario` | `auth_id` | `auth.users` (`id`) | 0..1 | `SET NULL` | `NO ACTION` |
| `mesa` | `id_seccion` | `seccion` (`id_seccion`) | 1 | `RESTRICT` | `NO ACTION` |
| `mesa` | `id_usuario` | `usuario` (`id_usuario`) | 0..1 | `SET NULL` | `NO ACTION` |
| `proveedor` | `id_categoria_ingrediente` | `categoria_ingrediente` (`id_categoria_ingrediente`) | 0..1 | `RESTRICT` | `NO ACTION` |
| `ingrediente` | `id_unidad` | `unidad_medida` (`id_unidad`) | 1 | `RESTRICT` | `NO ACTION` |
| `ingrediente` | `id_categoria_ingrediente` | `categoria_ingrediente` (`id_categoria_ingrediente`) | 0..1 | `RESTRICT` | `NO ACTION` |
| `producto` | `id_categoria` | `categoria` (`id_categoria`) | 1 | `RESTRICT` | `NO ACTION` |
| `receta` | `id_producto` | `producto` (`id_producto`) | 1 | `CASCADE` | `NO ACTION` |
| `receta` | `id_ingrediente` | `ingrediente` (`id_ingrediente`) | 1 | `RESTRICT` | `NO ACTION` |
| `componente_combo` | `id_combo` | `producto` (`id_producto`) | 1 | `CASCADE` | `NO ACTION` |
| `componente_combo` | `id_producto_hijo` | `producto` (`id_producto`) | 1 | `RESTRICT` | `NO ACTION` |
| `compra` | `id_proveedor` | `proveedor` (`id_proveedor`) | 1 | `RESTRICT` | `NO ACTION` |
| `detalle_compra` | `id_compra` | `compra` (`id_compra`) | 1 | `CASCADE` | `NO ACTION` |
| `detalle_compra` | `id_ingrediente` | `ingrediente` (`id_ingrediente`) | 1 | `RESTRICT` | `NO ACTION` |
| `movimiento_inventario` | `id_ingrediente` | `ingrediente` (`id_ingrediente`) | 1 | `RESTRICT` | `NO ACTION` |
| `venta` | `id_mesa` | `mesa` (`id_mesa`) | 0..1 | `RESTRICT` | `NO ACTION` |
| `venta` | `id_usuario` | `usuario` (`id_usuario`) | 0..1 | `RESTRICT` | `NO ACTION` |
| `comanda` | `id_venta` | `venta` (`id_venta`) | 1 | `RESTRICT` | `NO ACTION` |
| `comanda` | `id_usuario` | `usuario` (`id_usuario`) | 0..1 | `RESTRICT` | `NO ACTION` |
| `detalle_comanda` | `id_comanda` | `comanda` (`id_comanda`) | 1 | `CASCADE` | `NO ACTION` |
| `detalle_comanda` | `id_producto` | `producto` (`id_producto`) | 1 | `RESTRICT` | `NO ACTION` |
| `factura` | `id_venta` | `venta` (`id_venta`) | 0..1 | `RESTRICT` | `NO ACTION` |
| `factura` | `id_mesa` | `mesa` (`id_mesa`) | 0..1 | `RESTRICT` | `NO ACTION` |
| `factura` | `id_usuario` | `usuario` (`id_usuario`) | 1 | `RESTRICT` | `NO ACTION` |
| `factura` | `id_venta`, `id_mesa` | `venta` (`id_venta`, `id_mesa`) | 0..1 | `NO ACTION` | `CASCADE` |
| `detalle_factura` | `id_factura` | `factura` (`id_factura`) | 1 | `CASCADE` | `NO ACTION` |
| `detalle_factura` | `id_producto` | `producto` (`id_producto`) | 1 | `RESTRICT` | `NO ACTION` |
| `turno_caja` | `id_caja` | `caja` (`id_caja`) | 1 | `RESTRICT` | `NO ACTION` |
| `turno_caja` | `id_usuario_apertura` | `usuario` (`id_usuario`) | 1 | `RESTRICT` | `NO ACTION` |
| `turno_caja` | `id_usuario_cierre` | `usuario` (`id_usuario`) | 0..1 | `RESTRICT` | `NO ACTION` |
| `historial_caja` | `id_turno_caja` | `turno_caja` (`id_turno_caja`) | 1 | `RESTRICT` | `NO ACTION` |
| `historial_caja` | `id_usuario` | `usuario` (`id_usuario`) | 1 | `RESTRICT` | `NO ACTION` |
| `historial_caja` | `id_factura` | `factura` (`id_factura`) | 0..1 | `RESTRICT` | `NO ACTION` |
| `historial_mesa` | `id_mesa` | `mesa` (`id_mesa`) | 1 | `RESTRICT` | `NO ACTION` |
| `historial_mesa` | `id_venta` | `venta` (`id_venta`) | 0..1 | `RESTRICT` | `NO ACTION` |
| `historial_mesa` | `id_usuario` | `usuario` (`id_usuario`) | 1 | `RESTRICT` | `NO ACTION` |
| `historial_mesa` | `id_venta`, `id_mesa` | `venta` (`id_venta`, `id_mesa`) | 0..1 | `NO ACTION` | `CASCADE` |
| `pago_nomina` | `id_usuario` | `usuario` (`id_usuario`) | 1 | `RESTRICT` | `NO ACTION` |
| `pago_nomina` | `id_turno_caja` | `turno_caja` (`id_turno_caja`) | 0..1 | `RESTRICT` | `NO ACTION` |
| `ai_conversacion` | `id_usuario` | `usuario` (`id_usuario`) | 0..1 | `RESTRICT` | `NO ACTION` |
| `ai_mensaje` | `id_conversacion` | `ai_conversacion` (`id_conversacion`) | 1 | `CASCADE` | `NO ACTION` |
| `ai_analisis` | `id_usuario` | `usuario` (`id_usuario`) | 0..1 | `RESTRICT` | `NO ACTION` |
| `ruta_impresion` | `id_categoria` | `categoria` (`id_categoria`) | 1 | `CASCADE` | `NO ACTION` |
| `ruta_impresion` | `id_impresora` | `impresora` (`id_impresora`) | 0..1 | `SET NULL` | `NO ACTION` |

## Normalización e integridad

- Las relaciones N:M se resuelven con receta y detalle_compra. Cada clave primaria compuesta identifica una pareja. La cantidad y el precio aplicado en detalle_compra describen la pareja compra–ingrediente.
- La composición de combos se concentra en componente_combo tras eliminar producto_componente. Proveedor conserva la referencia a categoria_ingrediente tras eliminar categoria_suministro.
- El subtotal de detalle_factura es generado. Factura, turno_caja y pago_nomina mantienen totales almacenados con restricciones de consistencia.
- Factura e historial_mesa conservan id_mesa como dato histórico. La referencia compuesta comprueba que coincida con la mesa de la venta cuando ambos valores están presentes.
- Los índices únicos parciales limitan a una venta abierta por mesa, un turno abierto por caja y una factura vigente por venta.
