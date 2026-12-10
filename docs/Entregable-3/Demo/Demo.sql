
-- -------------------------------------------------------------------------
-- 1. AISLAMIENTO Y CONCURRENCIA
-- -------------------------------------------------------------------------
-- PostgreSQL usa READ COMMITTED por defecto. Las funciones usan FOR UPDATE 
-- para evitar que dos cajeros facturen la misma venta a la vez. 
-- Para consultas de reportes masivos, podemos forzar un aislamiento más estricto:
/*
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT sum(total_pagar) FROM factura WHERE estado = 'Pagada';
COMMIT;
*/


-- 2. PROCEDIMIENTO FALLANDO (Control de errores con RAISE EXCEPTION)
-- Intentamos facturar la venta 9999 que no existe.
-- ERROR ESPERADO: "La venta 9999 no existe"
CALL pr_facturar_venta(9999, 8, 1); 

-- 3. TRANSACCIÓN 1: CONFIRMA (COMMIT)

CALL pr_preparar_comanda((
  SELECT c.id_comanda FROM comanda c
  JOIN venta v ON v.id_venta = c.id_venta
  WHERE v.observacion = 'DEMO-B' LIMIT 1
));

-- Verificamos que el estado cambió
SELECT estado FROM comanda WHERE id_comanda = (
  SELECT c.id_comanda FROM comanda c JOIN venta v ON v.id_venta = c.id_venta WHERE v.observacion = 'DEMO-B' LIMIT 1
);


-- 4. TRANSACCIÓN 2: SE DESHACE (ROLLBACK)

BEGIN;
UPDATE ingrediente SET stock = 0 WHERE codigo = 'ING-019';
SELECT codigo, stock AS stock_antes_rollback FROM ingrediente WHERE codigo = 'ING-019';

ROLLBACK; 

SELECT codigo, stock AS stock_despues_rollback FROM ingrediente WHERE codigo = 'ING-019';

-- 5. TRANSACCIÓN 3: ROLLBACK TO SAVEPOINT

BEGIN;
-- Cobramos la venta DEMO-A correctamente
CALL pr_facturar_venta(
  (SELECT id_venta FROM venta WHERE observacion = 'DEMO-A'),
  8,
  (SELECT id_turno_caja FROM turno_caja WHERE estado = 'Abierto' LIMIT 1),
  p_efectivo => 40000,
  p_tarjeta => fn_total_venta((SELECT id_venta FROM venta WHERE observacion = 'DEMO-A')) - 40000
);

SAVEPOINT antes_del_borrado;


DELETE FROM factura WHERE id_venta = (SELECT id_venta FROM venta WHERE observacion = 'DEMO-A');


ROLLBACK TO antes_del_borrado;
COMMIT;


SELECT estado, (SELECT count(*) FROM factura f WHERE f.id_venta = v.id_venta) AS facturas
FROM venta v WHERE observacion = 'DEMO-A';


-- 6. TRIGGER DE AUDITORÍA ACTUANDO (AFTER UPDATE)

UPDATE producto SET precio_venta = 5000 WHERE codigo = 'P-008';

-- Revisamos la bitácora
SELECT tabla, campo, valor_anterior, valor_nuevo, usuario_bd 
FROM auditoria ORDER BY id_auditoria DESC LIMIT 1;


-- 7. SEGURIDAD: POLÍTICAS DE ROLES

SET ROLE rol_analista;
-- SELECT * FROM usuario; -- ERROR ESPERADO: no tiene permisos
SELECT seudonimo, rol FROM v_analisis_personal LIMIT 3;
RESET ROLE;