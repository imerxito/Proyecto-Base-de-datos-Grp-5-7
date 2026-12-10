## 6. Auditoría de normalización

Notación: *X → resto* indica que X determina todos los demás atributos. Una tabla está en BCNF cuando todo determinante de una dependencia no trivial es llave candidata.

| Tabla | Dependencias funcionales (llaves candidatas) | Veredicto |
|---|---|---|
| unidad_medida | id_unidad → resto; nombre → resto; abreviatura → resto | BCNF |
| categoria, categoria_ingrediente, seccion | id → resto; nombre → resto | BCNF |
| usuario | id_usuario → resto; cedula → resto; correo → resto; auth_id → resto | BCNF |
| mesa | id_mesa → resto; numero → resto | BCNF |
| proveedor | id_proveedor → resto; documento → resto | BCNF |
| ingrediente | id_ingrediente → resto; codigo → resto | BCNF (ver E4) |
| producto | id_producto → resto; codigo → resto | BCNF |
| receta | (id_producto, id_ingrediente) → cantidad | BCNF |
| componente_combo | (id_combo, id_producto_hijo) → cantidad | BCNF |
| compra | id_compra → resto | BCNF (ver E3) |
| detalle_compra | (id_compra, id_ingrediente) → cantidad, precio_aplicado | BCNF |
| movimiento_inventario | id_movimiento → resto | BCNF |
| venta, comanda, detalle_comanda | id → resto | BCNF |
| factura | id_factura → resto; **id_venta → id_mesa** | No cumple 3FN: E1, E3 |
| detalle_factura | id_detalle_factura → resto; (cantidad, precio_unitario) → subtotal | Excepción E2 |
| caja | id_caja → resto | BCNF |
| turno_caja | id_turno_caja → resto; (ventas_*) → total_generado | Excepción E3 |
| historial_caja | id_historial_caja → resto | BCNF |
| historial_mesa | id_historial_mesa → resto; **id_venta → id_mesa** | No cumple 3FN: E1 |
| pago_nomina | id_pago_nomina → resto; (monto_base, bono) → monto_total | Excepción E3 |
| ai_conversacion, ai_mensaje, ai_analisis, reporte, auditoria | id → resto | BCNF |
| configuracion_negocio, configuracion_facturacion | id → resto (una sola fila) | BCNF |
| impresora | id_impresora → resto; nombre → resto | BCNF |
| ruta_impresion | id_ruta → resto; id_categoria → resto | BCNF |
| metodo_pago_config | id_metodo → resto | BCNF |

### Excepciones justificadas

- **E1. id_mesa repetido** en factura e historial_mesa. Se conserva porque hay registros sin venta y la aplicación lo consulta directamente. La FK compuesta *(id_venta, id_mesa)* impide que contradiga a la venta cuando ambos existen.
- **E2. subtotal del detalle** es una columna generada: la calcula el motor y no puede desincronizarse.
- **E3. Totales almacenados** (factura, compra, turno, nómina). Son hechos históricos: la factura emitida y el arqueo firmado no deben cambiar si cambian los datos de origen. Los CHECK validan las sumas dentro de la fila; `db/tests/verificaciones.sql` las cruza con el detalle. `factura.metodo_pago` también es derivable de los montos y no se valida con CHECK.
- **E4. ingrediente.stock** es un saldo materializado de movimiento_inventario, para no sumar toda la historia en cada pedido. Las funciones actualizan ambos en la misma transacción.
- **precio_unitario** en detalle_factura no es redundancia con producto.precio_venta: es el precio *en ese momento*.
