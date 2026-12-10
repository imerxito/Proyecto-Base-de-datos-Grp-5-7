-- 005: vistas analíticas. Dependen de detalle_factura.subtotal (generada en 002).

CREATE VIEW public.v_analisis_ventas AS
SELECT f.id_factura, f.fecha_emision, f.metodo_pago, f.estado,
       f.id_mesa, s.nombre AS seccion, v.personas,
       p.codigo AS codigo_producto, p.nombre AS producto, c.nombre AS categoria,
       d.cantidad, d.precio_unitario, d.subtotal
FROM public.factura f
JOIN public.detalle_factura d USING (id_factura)
JOIN public.producto p USING (id_producto)
JOIN public.categoria c USING (id_categoria)
LEFT JOIN public.venta v ON v.id_venta = f.id_venta
LEFT JOIN public.mesa m ON m.id_mesa = f.id_mesa
LEFT JOIN public.seccion s ON s.id_seccion = m.id_seccion;

CREATE VIEW public.v_analisis_personal AS
SELECT 'EMP-' || id_usuario::text AS seudonimo, rol, activo,
       fecha_registro::date AS fecha_ingreso
FROM public.usuario;

CREATE VIEW public.v_inventario_critico AS
SELECT i.codigo, i.nombre, u.abreviatura AS unidad, i.stock, i.stock_minimo,
       i.stock_maximo - i.stock AS cantidad_sugerida
FROM public.ingrediente i
JOIN public.unidad_medida u USING (id_unidad)
WHERE i.activo AND i.stock <= i.stock_minimo;