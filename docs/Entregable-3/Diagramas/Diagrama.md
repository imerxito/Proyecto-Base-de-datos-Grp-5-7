# Modelo EER de Sabor & Stock — Entrega 3

![Modelo EER de Sabor & Stock](modelo-eer-entrega-3.svg)

[Ver el diagrama en tamaño completo](modelo-eer-entrega-3.svg) · [Fuente editable en Graphviz](modelo-eer-entrega-3.dot)

## Cómo leer el modelo

El diagrama muestra las tablas y las relaciones que resultan de aplicar [el esquema base](../Base_de_datos/001_esquema_base.sql) y [las correcciones de integridad](../Base_de_datos/002_correcciones_integridad.sql). Las cajas agrupan las entidades por módulo y muestran las columnas clave. **PK** indica clave primaria, **FK** clave foránea y **UQ** unicidad de columna. El círculo indica participación opcional, la barra indica uno y la pata de cuervo indica muchos.

## Decisiones de la Entrega 3

- Compras e ingredientes se relacionan mediante **detalle_compra**. Productos e ingredientes se relacionan mediante **receta**. Ambas tablas usan claves primarias compuestas.
- **componente_combo** referencia a **producto** en dos roles, combo y producto hijo. La migración elimina **producto_componente** e impide que un combo sea su propio componente.
- **proveedor** usa la referencia opcional a **categoria_ingrediente**. La migración elimina la columna de texto libre **categoria_suministro**.
- **factura** e **historial_mesa** conservan sus referencias a mesa y venta. La clave foránea compuesta **(id_venta, id_mesa)** comprueba que la mesa corresponda a esa venta.
- **detalle_factura.subtotal** es una columna generada que multiplica la cantidad por el precio unitario.
- Los índices únicos parciales permiten como máximo una venta abierta por mesa, un turno abierto por caja y una factura vigente por venta.
- **auth.users** representa la tabla de autenticación provista por Supabase. El esquema base crea una versión mínima si la tabla no existe.

[Descargar el diagrama en PNG](modelo-eer-entrega-3.png) · [Consultar la normalización](../normalizacion.md)
