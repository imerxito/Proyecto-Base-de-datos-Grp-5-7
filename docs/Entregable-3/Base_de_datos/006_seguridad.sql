-- 006: seguridad. Se ejecuta DESPUÉS de roles.sql, 001, 002, 003, 004, 005.

BEGIN;

-- 1) Cerrar schema public y auth
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
REVOKE ALL ON SCHEMA auth FROM PUBLIC, rol_app, rol_analista;

-- 2) Quitar privilegios por defecto del esquema public
REVOKE ALL ON ALL TABLES    IN SCHEMA public FROM PUBLIC, rol_app, rol_analista;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM PUBLIC, rol_app, rol_analista;
REVOKE ALL ON ALL ROUTINES  IN SCHEMA public FROM PUBLIC, rol_app, rol_analista;

-- 3) Permitir "entrar" al schema public
GRANT USAGE ON SCHEMA public TO rol_app, rol_analista;

-- 4) Permisos de la aplicación (rol_app)
GRANT SELECT, INSERT, UPDATE ON
  unidad_medida, categoria, categoria_ingrediente, seccion, mesa, proveedor,
  ingrediente, producto, receta, componente_combo, compra, detalle_compra,
  venta, comanda, detalle_comanda, caja, turno_caja, ai_conversacion, ai_mensaje,
  ai_analisis, reporte, configuracion_negocio, impresora, ruta_impresion,
  metodo_pago_config TO rol_app;

-- Columnas mínimas sobre usuario (no exponer cedula, correo, telefono, auth_id)
GRANT SELECT (id_usuario, nombre, rol, activo) ON usuario TO rol_app;

GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO rol_app;

-- Tablas de solo inserción / lectura para la app
GRANT SELECT, INSERT ON
  movimiento_inventario, historial_caja, historial_mesa, detalle_factura TO rol_app;

-- Factura: SELECT por columnas (sin cliente, sin __), INSERT y UPDATE de estado
GRANT SELECT (
  id_factura, id_venta, id_mesa, id_usuario, fecha_emision, subtotal,
  descuento, propina, total_pagar, metodo_pago, monto_efectivo, monto_tarjeta,
  monto_transferencia, estado
) ON factura TO rol_app;
GRANT INSERT ON factura TO rol_app;
GRANT UPDATE (estado) ON factura TO rol_app;

-- Borrados controlados
GRANT DELETE ON detalle_comanda, detalle_compra, receta, componente_combo TO rol_app;

-- Configuración de facturación: sin claves (clave_tecnica, api_key)
GRANT SELECT (
  id, habilitada, entorno, resolucion, prefijo, rango_inicial, rango_final,
  fecha_inicio, fecha_fin, certificado_cargado, actualizado_en
) ON configuracion_facturacion TO rol_app;

-- Vistas para la app
GRANT SELECT ON v_consumo_producto, v_analisis_ventas, v_analisis_personal,
  v_inventario_critico TO rol_app;

-- Funciones expuestas
GRANT EXECUTE ON FUNCTION
  fn_total_venta(integer),
  fn_costo_producto(integer),
  fn_preparar_comanda(integer),
  fn_facturar_venta(integer, integer, integer, numeric, numeric, numeric, numeric, numeric, timestamp),
  num_nonzero_pagos(numeric[]),
  fn_recibir_compra(integer, integer, integer, timestamp),
  fn_cerrar_turno(integer, integer, numeric, timestamp)
TO rol_app;

-- Procedimientos expuestos (CALL)
GRANT EXECUTE ON PROCEDURE
  pr_preparar_comanda(integer),
  pr_facturar_venta(integer, integer, integer, numeric, numeric, numeric, numeric, numeric, timestamp)
TO rol_app;

-- 5) Rol analista (solo lectura acotada)
GRANT SELECT ON v_analisis_ventas, v_analisis_personal, v_inventario_critico,
  v_consumo_producto, producto, categoria, ingrediente, unidad_medida TO rol_analista;

-- 6) Auditoría: bloqueada y con RLS (se escribe vía fn_auditar SECURITY DEFINER)
ALTER TABLE auditoria ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON auditoria FROM PUBLIC, rol_app, rol_analista;

COMMIT;