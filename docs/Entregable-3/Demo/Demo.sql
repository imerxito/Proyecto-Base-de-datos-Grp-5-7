-- =========================================================================
-- DEMO COMPLETA: Aislamiento, transacciones, triggers y roles.
-- (No requiere datos previos de DEMO-A o DEMO-B)
-- =========================================================================

-- -------------------------------------------------------------------------
-- 1. PROCEDIMIENTO FALLANDO (Control de errores con RAISE EXCEPTION)
-- -------------------------------------------------------------------------
-- Selecciona este bloque y ejecútalo.
-- ERROR ESPERADO: "La venta 9999 no existe"
CALL pr_facturar_venta(9999, 8, 1); 


-- -------------------------------------------------------------------------
-- 2. TRANSACCIÓN EXITOSA (Crear venta y preparar comanda)
-- -------------------------------------------------------------------------
-- Selecciona este bloque y ejecútalo. Crea una venta, le asigna productos
-- y usa el procedimiento de cocina para descontar inventario.
DO $$
DECLARE
  v_mesa int;
  v_venta int;
  v_comanda int;
BEGIN
  -- Buscamos una mesa libre (por ejemplo, la mesa 5)
  SELECT id_mesa INTO v_mesa FROM mesa WHERE numero = 5;
  
  -- Abrimos la venta
  INSERT INTO venta (id_mesa, personas, id_usuario, estado) 
  VALUES (v_mesa, 2, 5, 'Abierta') RETURNING id_venta INTO v_venta;
  
  -- Creamos la comanda
  INSERT INTO comanda (id_venta, id_usuario, estado) 
  VALUES (v_venta, 5, 'Pendiente') RETURNING id_comanda INTO v_comanda;
  
  -- Agregamos productos (Ej: 2 Bandejas Paisas y 1 Gaseosa)
  INSERT INTO detalle_comanda (id_comanda, id_producto, cantidad) VALUES 
  (v_comanda, 4, 2), 
  (v_comanda, 8, 1);
  
  -- Ejecutamos el procedimiento que descuenta ingredientes y cambia estado
  CALL pr_preparar_comanda(v_comanda);
  
  RAISE NOTICE 'Comanda % preparada exitosamente para la venta %', v_comanda, v_venta;
END $$;

-- Verificamos que la comanda cambió a 'En preparación'
SELECT id_comanda, estado FROM comanda ORDER BY id_comanda DESC LIMIT 1;


-- -------------------------------------------------------------------------
-- 3. TRANSACCIÓN QUE SE DESHACE (ROLLBACK)
-- -------------------------------------------------------------------------
-- Selecciona este bloque y ejecútalo.
BEGIN;
-- Hacemos un desastre intencional: dejar la cerveza en 0
UPDATE ingrediente SET stock = 0 WHERE codigo = 'ING-019';
SELECT codigo, stock AS stock_antes_rollback FROM ingrediente WHERE codigo = 'ING-019';

-- Nos arrepentimos y deshacemos el cambio
ROLLBACK; 

-- El stock vuelve a la normalidad
SELECT codigo, stock AS stock_despues_rollback FROM ingrediente WHERE codigo = 'ING-019';


-- -------------------------------------------------------------------------
-- 4. SAVEPOINT Y TRIGGER DE PROTECCIÓN DE FACTURAS
-- -------------------------------------------------------------------------
-- Selecciona este bloque y ejecútalo.
-- Primero factura la venta que preparamos en el Bloque 2.
BEGIN;

DO $$
DECLARE
  v_venta int;
  v_turno int;
  v_total numeric;
BEGIN
  -- Tomamos la última venta creada (la del bloque 2)
  SELECT id_venta INTO v_venta FROM venta ORDER BY id_venta DESC LIMIT 1;
  SELECT id_turno_caja INTO v_turno FROM turno_caja WHERE estado = 'Abierto' LIMIT 1;
  
  v_total := fn_total_venta(v_venta);

  -- Cobramos en efectivo
  CALL pr_facturar_venta(
    v_venta, 8, v_turno, 
    p_efectivo => v_total, 
    p_tarjeta => 0
  );
  RAISE NOTICE 'Venta % facturada por un total de $%', v_venta, v_total;
END $$;

SAVEPOINT antes_del_borrado;

-- ¡PELIGRO! Intentamos borrar la factura recién creada.
-- ERROR ESPERADO: El trigger de la base de datos lo impedirá.
-- NOTA: Si usas una interfaz gráfica, la consola marcará error rojo aquí. 
-- Es el comportamiento esperado. 
DELETE FROM factura WHERE id_factura = (SELECT max(id_factura) FROM factura);

-- Si la consola se detuvo por el error del DELETE, selecciona desde aquí hacia abajo:
ROLLBACK TO antes_del_borrado;
COMMIT;

-- Verificamos que la venta quedó 'Pagada' y la factura sobrevivió al intento de borrado
SELECT v.id_venta, v.estado AS estado_venta, 
       (SELECT count(*) FROM factura f WHERE f.id_venta = v.id_venta) AS facturas_asociadas
FROM venta v ORDER BY v.id_venta DESC LIMIT 1;


-- -------------------------------------------------------------------------
-- 5. TRIGGER DE AUDITORÍA (AFTER UPDATE)
-- -------------------------------------------------------------------------
-- Selecciona este bloque y ejecútalo.
-- Cambiamos el precio de la Gaseosa (P-008)
UPDATE producto SET precio_venta = 5000 WHERE codigo = 'P-008';

-- Revisamos la bitácora de auditoría
SELECT tabla, campo, valor_anterior, valor_nuevo, usuario_bd 
FROM auditoria ORDER BY id_auditoria DESC LIMIT 1;


-- -------------------------------------------------------------------------
-- 6. SEGURIDAD: POLÍTICAS DE ROLES (RLS y GRANTS)
-- -------------------------------------------------------------------------
-- Selecciona este bloque y ejecútalo.
-- Cambiamos al rol de analista (que solo puede ver vistas y no tablas crudas)
SET ROLE rol_analista;

-- Si descomentas la siguiente línea, verás un error de permisos:
-- SELECT * FROM usuario; 

-- Pero la vista anonimizada sí funciona:
SELECT seudonimo, rol FROM v_analisis_personal LIMIT 3;

-- Volvemos a nuestro usuario administrador
RESET ROLE;