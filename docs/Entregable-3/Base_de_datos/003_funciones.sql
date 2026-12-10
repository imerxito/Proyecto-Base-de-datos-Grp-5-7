-- 003: lógica de negocio en el servidor (Funciones y Procedimientos).

-- 1. Función de apoyo
CREATE FUNCTION num_nonzero_pagos(VARIADIC montos numeric[]) RETURNS int
LANGUAGE sql IMMUTABLE AS $$ SELECT count(*)::int FROM unnest(montos) m WHERE m > 0 $$;

-- 2. Vista base para cálculos de inventario
CREATE VIEW v_consumo_producto AS
SELECT id_producto, id_ingrediente, sum(cantidad) AS cantidad
FROM (
  SELECT r.id_producto, r.id_ingrediente, r.cantidad FROM receta r
  UNION ALL
  SELECT c.id_combo, r.id_ingrediente, r.cantidad * c.cantidad
  FROM componente_combo c JOIN receta r ON r.id_producto = c.id_producto_hijo
) x
GROUP BY id_producto, id_ingrediente;

-- 3. FUNCIONES (Usadas internamente y en consultas)
CREATE FUNCTION fn_total_venta(p_id_venta int) RETURNS numeric
LANGUAGE sql STABLE AS $$
  SELECT coalesce(sum(d.cantidad * p.precio_venta), 0)
  FROM comanda c
  JOIN detalle_comanda d ON d.id_comanda = c.id_comanda
  JOIN producto p ON p.id_producto = d.id_producto
  WHERE c.id_venta = p_id_venta;
$$;

CREATE FUNCTION fn_costo_producto(p_id_producto int) RETURNS numeric
LANGUAGE plpgsql STABLE AS $$
DECLARE v_costo numeric;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM producto WHERE id_producto = p_id_producto) THEN
    RAISE EXCEPTION 'El producto % no existe', p_id_producto;
  END IF;
  SELECT sum(v.cantidad * i.precio_referencia) INTO v_costo
  FROM v_consumo_producto v JOIN ingrediente i USING (id_ingrediente)
  WHERE v.id_producto = p_id_producto;
  RETURN round(v_costo, 2);
END $$;

CREATE FUNCTION fn_preparar_comanda(p_id_comanda int) RETURNS void
LANGUAGE plpgsql AS $$
DECLARE v_estado text; r record;
BEGIN
  SELECT estado INTO v_estado FROM comanda WHERE id_comanda = p_id_comanda FOR UPDATE;
  IF v_estado IS NULL THEN RAISE EXCEPTION 'La comanda % no existe', p_id_comanda; END IF;
  IF v_estado <> 'Pendiente' THEN
    RAISE EXCEPTION 'La comanda % está en estado %, solo se prepara una Pendiente', p_id_comanda, v_estado;
  END IF;

  FOR r IN
    SELECT v.id_ingrediente, sum(v.cantidad * d.cantidad) AS requerido
    FROM detalle_comanda d JOIN v_consumo_producto v USING (id_producto)
    WHERE d.id_comanda = p_id_comanda
    GROUP BY v.id_ingrediente
    ORDER BY v.id_ingrediente
  LOOP
    UPDATE ingrediente SET stock = stock - r.requerido
    WHERE id_ingrediente = r.id_ingrediente AND stock >= r.requerido;
    IF NOT FOUND THEN
      RAISE EXCEPTION 'Stock insuficiente del ingrediente % para la comanda %', r.id_ingrediente, p_id_comanda
        USING ERRCODE = 'check_violation';
    END IF;
    INSERT INTO movimiento_inventario (id_ingrediente, tipo, cantidad, motivo)
    VALUES (r.id_ingrediente, 'SALIDA', r.requerido, 'Comanda #' || p_id_comanda);
  END LOOP;

  UPDATE comanda SET estado = 'En preparación' WHERE id_comanda = p_id_comanda;
END $$;

CREATE FUNCTION fn_facturar_venta(
  p_id_venta int, p_id_usuario int, p_id_turno int,
  p_efectivo numeric DEFAULT 0, p_tarjeta numeric DEFAULT 0, p_transferencia numeric DEFAULT 0,
  p_descuento numeric DEFAULT 0, p_propina numeric DEFAULT 0,
  p_fecha timestamp DEFAULT localtimestamp
) RETURNS int
LANGUAGE plpgsql AS $$
DECLARE
  v_venta venta%ROWTYPE; v_subtotal numeric; v_total numeric; v_id int; v_metodo text;
BEGIN
  SELECT * INTO v_venta FROM venta WHERE id_venta = p_id_venta FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'La venta % no existe', p_id_venta; END IF;
  IF v_venta.estado <> 'Abierta' THEN
    RAISE EXCEPTION 'La venta % está %, no se puede facturar', p_id_venta, v_venta.estado;
  END IF;
  PERFORM 1 FROM turno_caja WHERE id_turno_caja = p_id_turno AND estado = 'Abierto' FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'El turno de caja % no está abierto', p_id_turno; END IF;

  v_subtotal := fn_total_venta(p_id_venta);
  IF v_subtotal = 0 THEN RAISE EXCEPTION 'La venta % no tiene consumos', p_id_venta; END IF;
  v_total := v_subtotal - p_descuento + p_propina;
  v_metodo := CASE
    WHEN num_nonzero_pagos(p_efectivo, p_tarjeta, p_transferencia) > 1 THEN 'mixto'
    WHEN p_tarjeta > 0 THEN 'tarjeta'
    WHEN p_transferencia > 0 THEN 'transferencia'
    ELSE 'efectivo' END;

  INSERT INTO factura (id_venta, id_mesa, id_usuario, cliente, fecha_emision, subtotal, descuento,
    propina, total_pagar, metodo_pago, monto_efectivo, monto_tarjeta, monto_transferencia)
  VALUES (p_id_venta, v_venta.id_mesa, p_id_usuario, v_venta.cliente, p_fecha, v_subtotal, p_descuento,
    p_propina, v_total, v_metodo, p_efectivo, p_tarjeta, p_transferencia)
  RETURNING id_factura INTO v_id;

  INSERT INTO detalle_factura (id_factura, id_producto, cantidad, precio_unitario)
  SELECT v_id, d.id_producto, sum(d.cantidad), p.precio_venta
  FROM comanda c JOIN detalle_comanda d USING (id_comanda) JOIN producto p USING (id_producto)
  WHERE c.id_venta = p_id_venta GROUP BY d.id_producto, p.precio_venta;

  INSERT INTO historial_caja (id_turno_caja, id_usuario, id_factura, metodo_pago, tipo_pago, monto, descripcion, fecha_movimiento)
  SELECT p_id_turno, p_id_usuario, v_id, m.metodo, 'ingreso', m.monto, 'Factura #' || v_id, p_fecha
  FROM (VALUES ('efectivo', p_efectivo), ('tarjeta', p_tarjeta), ('transferencia', p_transferencia)) AS m(metodo, monto)
  WHERE m.monto > 0;

  UPDATE venta SET estado = 'Pagada', fecha_cierre = p_fecha WHERE id_venta = p_id_venta;
  UPDATE comanda SET estado = 'Cerrado' WHERE id_venta = p_id_venta;
  IF v_venta.id_mesa IS NOT NULL THEN
    UPDATE mesa SET estado = 'Libre', id_usuario = NULL WHERE id_mesa = v_venta.id_mesa;
    INSERT INTO historial_mesa (id_mesa, id_venta, id_usuario, estado, monto, motivo, fecha_accion)
    VALUES (v_venta.id_mesa, p_id_venta, p_id_usuario, 'Libre', v_total, 'Venta cobrada', p_fecha);
  END IF;
  RETURN v_id;
END $$;

CREATE FUNCTION fn_recibir_compra(
  p_id_compra int, p_id_turno int DEFAULT NULL, p_id_usuario int DEFAULT NULL,
  p_fecha timestamp DEFAULT localtimestamp
) RETURNS void
LANGUAGE plpgsql AS $$
DECLARE v_estado text; v_total numeric;
BEGIN
  SELECT estado INTO v_estado FROM compra WHERE id_compra = p_id_compra FOR UPDATE;
  IF v_estado IS DISTINCT FROM 'REGISTRADA' THEN
    RAISE EXCEPTION 'La compra % no existe o no está REGISTRADA', p_id_compra;
  END IF;
  SELECT sum(cantidad * precio_aplicado) INTO v_total FROM detalle_compra WHERE id_compra = p_id_compra;
  IF v_total IS NULL THEN RAISE EXCEPTION 'La compra % no tiene detalle', p_id_compra; END IF;

  UPDATE ingrediente i SET stock = i.stock + d.cantidad, precio_referencia = d.precio_aplicado
  FROM detalle_compra d WHERE d.id_compra = p_id_compra AND d.id_ingrediente = i.id_ingrediente;
  
  INSERT INTO movimiento_inventario (id_ingrediente, tipo, cantidad, fecha, motivo)
  SELECT id_ingrediente, 'ENTRADA', cantidad, p_fecha, 'Compra #' || p_id_compra
  FROM detalle_compra WHERE id_compra = p_id_compra;
  
  UPDATE compra SET estado = 'RECIBIDA', total = v_total WHERE id_compra = p_id_compra;

  IF p_id_turno IS NOT NULL THEN
    INSERT INTO historial_caja (id_turno_caja, id_usuario, metodo_pago, tipo_pago, monto, descripcion, fecha_movimiento)
    VALUES (p_id_turno, p_id_usuario, 'efectivo', 'egreso', v_total, 'Pago compra #' || p_id_compra, p_fecha);
  END IF;
END $$;

CREATE FUNCTION fn_cerrar_turno(
  p_id_turno int, p_id_usuario int, p_monto_final numeric, p_fecha timestamp DEFAULT localtimestamp
) RETURNS numeric
LANGUAGE plpgsql AS $$
DECLARE v_ini numeric; ef numeric; ta numeric; tr numeric; eg numeric; eg_ef numeric; v_dif numeric;
BEGIN
  SELECT monto_inicial INTO v_ini FROM turno_caja
  WHERE id_turno_caja = p_id_turno AND estado = 'Abierto' FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'El turno % no está abierto', p_id_turno; END IF;

  SELECT coalesce(sum(h.monto) FILTER (WHERE tipo_pago='ingreso' AND h.metodo_pago='efectivo'),0),
         coalesce(sum(h.monto) FILTER (WHERE tipo_pago='ingreso' AND h.metodo_pago='tarjeta'),0),
         coalesce(sum(h.monto) FILTER (WHERE tipo_pago='ingreso' AND h.metodo_pago='transferencia'),0),
         coalesce(sum(h.monto) FILTER (WHERE tipo_pago='egreso'),0),
         coalesce(sum(h.monto) FILTER (WHERE tipo_pago='egreso' AND h.metodo_pago='efectivo'),0)
    INTO ef, ta, tr, eg, eg_ef
  FROM historial_caja h LEFT JOIN factura f USING (id_factura)
  WHERE h.id_turno_caja = p_id_turno AND f.estado IS DISTINCT FROM 'Anulada';

  v_dif := p_monto_final - (v_ini + ef - eg_ef);
  UPDATE turno_caja SET estado='Cerrado', fecha_cierre=p_fecha, id_usuario_cierre=p_id_usuario,
    monto_final=p_monto_final, ventas_efectivo=ef, ventas_tarjeta=ta, ventas_transferencia=tr,
    total_generado=ef+ta+tr, egresos_totales=eg, diferencia=v_dif
  WHERE id_turno_caja = p_id_turno;
  RETURN v_dif;
END $$;

-- 4. PROCEDIMIENTOS DE NEGOCIO (Ejecutables con CALL)
CREATE OR REPLACE PROCEDURE pr_preparar_comanda(p_id_comanda int)
LANGUAGE plpgsql AS $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM comanda WHERE id_comanda = p_id_comanda) THEN
    RAISE EXCEPTION 'La comanda % no existe', p_id_comanda;
  END IF;
  PERFORM fn_preparar_comanda(p_id_comanda);
END $$;

CREATE OR REPLACE PROCEDURE pr_facturar_venta(
  p_id_venta int, p_id_usuario int, p_id_turno int,
  p_efectivo numeric DEFAULT 0, p_tarjeta numeric DEFAULT 0, p_transferencia numeric DEFAULT 0,
  p_descuento numeric DEFAULT 0, p_propina numeric DEFAULT 0,
  p_fecha timestamp DEFAULT localtimestamp
)
LANGUAGE plpgsql AS $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM venta WHERE id_venta = p_id_venta) THEN
    RAISE EXCEPTION 'La venta % no existe', p_id_venta;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM turno_caja WHERE id_turno_caja = p_id_turno AND estado = 'Abierto') THEN
    RAISE EXCEPTION 'El turno de caja % no está abierto', p_id_turno;
  END IF;
  PERFORM fn_facturar_venta(p_id_venta, p_id_usuario, p_id_turno, p_efectivo, p_tarjeta, p_transferencia, p_descuento, p_propina, p_fecha);
END $$;