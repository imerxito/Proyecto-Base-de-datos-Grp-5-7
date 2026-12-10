## 1. Planteamiento del problema

**Sabor & Stock** es un restaurante de servicio a la mesa, con un solo local, salón principal, terraza y segundo piso. En cada turno los meseros toman pedidos, la cocina prepara, la caja cobra y alguien debe saber si alcanza la materia prima para el día siguiente.

Cuando esa información vive en papel, hojas de cálculo o la memoria de las personas aparecen cuatro problemas: (1) el inventario no coincide con lo vendido, porque nadie traduce platos a gramos de ingrediente; (2) la caja no cuadra y no se sabe en qué turno ni por qué; (3) no se conoce qué platos dejan margen; y (4) cualquier persona puede cambiar un precio o borrar una cuenta sin dejar rastro.

El sistema debe responder, como mínimo: qué hay en cada mesa y cuánto debe; qué ingredientes hay que pedir y a quién; cuánto se vendió por día, producto, mesero y medio de pago; si cada turno de caja cuadró; y quién cambió datos sensibles.

## 2. Requisitos, preguntas y supuestos

### 2.1 Requisitos de información

| N.° | Requisito |
|---|---|
| R1 | Registrar empleados con su rol (dueño, administrador, cocinero, mesero, caja). |
| R2 | Administrar secciones y mesas, con su estado y mesero asignado. |
| R3 | Mantener la carta: categorías, productos, precios, recetas y combos. |
| R4 | Controlar ingredientes: unidad, existencias, mínimos, máximos y movimientos. |
| R5 | Registrar proveedores y compras con su detalle. |
| R6 | Abrir ventas por mesa, enviar comandas a cocina y seguir su estado. |
| R7 | Facturar con descuento, propina y uno o varios medios de pago. |
| R8 | Abrir, cerrar y arquear turnos de caja con sus ingresos y egresos. |
| R9 | Registrar pagos de nómina. |
| R10 | Auditar cambios de precio, de rol y anulaciones. |
| R11 | Configurar negocio, impresoras, medios de pago y facturación electrónica. |
| R12 | Guardar conversaciones y análisis del asistente de IA de la aplicación. |

### 2.2 Preguntas y supuestos

| Pregunta | Decisión tomada |
|---|---|
| ¿Una mesa puede tener varias cuentas abiertas a la vez? | No. Una sola venta abierta por mesa (índice único parcial). |
| ¿Puede haber ventas sin mesa? | Sí (para llevar): `venta.id_mesa` es opcional. |
| ¿Se divide la cuenta en varias facturas? | No. Una factura vigente por venta; sí se admite pago mixto. |
| ¿Cuándo se descuenta inventario? | Al enviar la comanda a preparación, no al cobrar. |
| ¿Qué precio se cobra si cambia durante la comida? | El vigente al facturar; queda congelado en el detalle. |
| ¿Un combo puede contener otro combo? | No. |
| ¿Se borra una factura mal hecha? | Nunca: se anula, y queda auditada. |
| ¿La propina entra a la caja? | Sí, hace parte del total pagado. |
| ¿Varias cajas? | El modelo lo permite; un turno abierto por caja. |
| ¿Se identifica al cliente? | Solo un nombre opcional; por defecto "Cliente General". |
