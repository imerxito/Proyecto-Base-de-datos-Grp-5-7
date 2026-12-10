# Normalización del modelo relacional — Entrega 3

Sabor & Stock registra compras, inventario, servicios de mesa, facturas y caja. Este análisis se basa en el [esquema base](Base_de_datos/001_esquema_base.sql) y las [correcciones de integridad](Base_de_datos/002_correcciones_integridad.sql). El [modelo EER](Diagramas/Diagrama.md) y el [esquema relacional](esquema_relacional.md) muestran cómo se implementan las relaciones.

## Formas normales

| Forma normal | Aplicación en el proyecto |
| --- | --- |
| 1FN | Los datos operativos de cada grupo repetitivo se guardan en filas separadas. Una compra puede contener varios ingredientes, cada uno en su propia fila de detalle_compra. Del mismo modo, cada componente del combo ocupa una fila en componente_combo. Las columnas JSONB de IA se usan para contenido o metadatos semiestructurados. |
| 2FN | En receta, la pareja (id_producto, id_ingrediente) determina la cantidad necesaria. En detalle_compra, (id_compra, id_ingrediente) determina cantidad y precio aplicado. En componente_combo, (id_combo, id_producto_hijo) determina la cantidad incluida. En estos ejemplos, cada dato de detalle depende de la pareja completa. |
| 3FN | El nombre de una categoría se almacena en su tabla y las filas relacionadas guardan la clave foránea. La migración 002 elimina proveedor.categoria_suministro y mantiene la referencia a categoria_ingrediente. También elimina la segunda tabla de componentes de combo y conserva componente_combo. |

## Dependencias y excepciones

| Atributo o relación | Dependencia y tratamiento |
| --- | --- |
| Proveedor y categoría | id_proveedor determina id_categoria_ingrediente, y la clave de categoría determina su nombre. Separar el nombre evita actualizarlo en todos los proveedores y reduce las inconsistencias de escritura. |
| Precios aplicados | precio_aplicado en detalle_compra y precio_unitario en detalle_factura registran el precio de la operación. Cambiar el precio de catálogo no cambia ese hecho histórico. |
| Subtotal de detalle_factura | (cantidad, precio_unitario) determina subtotal. PostgreSQL lo guarda como columna generada, por lo que se calcula a partir de esos dos campos. |
| Total de factura | (subtotal, descuento, propina) determina total_pagar. Un CHECK obliga a respetar la fórmula y otro comprueba la suma de los medios de pago cuando la factura está pagada. |
| Total de turno y nómina | Se conservan totales operativos. La migración 002 valida total_generado contra las ventas por medio de pago y monto_total contra la suma de monto_base y bono. |
| Compras, facturas e inventario | compra.total y factura.subtotal resumen filas de detalle. ingrediente.stock es un saldo operativo que se actualiza al registrar operaciones. Estas son dependencias entre filas. Las [funciones transaccionales](Base_de_datos/003_funciones.sql) calculan o actualizan valores en sus respectivos flujos. |
| Mesa en factura e historial | Se conserva id_mesa como dato histórico. La FK compuesta (id_venta, id_mesa) comprueba que ambos valores correspondan a la misma venta cuando están informados. Con MATCH SIMPLE, un valor nulo hace opcional la comprobación de esa pareja. |

Las tablas de detalle ilustran la separación de relaciones muchos a muchos y el uso de claves completas. Los importes derivados que se conservan requieren los controles indicados. Por ello, el análisis no clasifica todo el esquema como estrictamente 3FN o BCNF.
