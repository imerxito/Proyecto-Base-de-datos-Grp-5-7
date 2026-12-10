-- 004: triggers. Solo para lo que PK/FK/CHECK/UNIQUE no pueden expresar.
-- Ejecutar DESPUÉS de 003_funciones.sql y ANTES de 006_seguridad.sql.

-- ============================================================
-- Tabla de auditoría
-- ============================================================
CREATE TABLE auditoria (
  id_auditoria bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  tabla varchar NOT NULL,
  id_registro int NOT NULL,
  campo varchar NOT NULL,
  valor_anterior text,
  valor_nuevo text,
  usuario_bd varchar NOT NULL,
  fecha timestamptz NOT NULL DEFAULT now()
);

-- ============================================================
-- T1 (auditoría): quién cambió precios, roles, estados de factura.
-- SECURITY DEFINER: la aplicación no necesita (ni debe tener)
-- permiso sobre auditoria; el trigger escribe como el dueño de la función.
-- ============================================================
CREATE FUNCTION fn_auditar() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp AS $$
DECLARE
  v_campo text;
  v_old jsonb := to_jsonb(OLD);
  v_new jsonb := to_jsonb(NEW);
BEGIN
  -- TG_ARGV[0] = columna llave; TG_ARGV[1..] = columnas auditadas
  FOR i IN 1 .. TG_NARGS - 1 LOOP
    v_campo := TG_ARGV[i];
    IF v_old ->> v_campo IS DISTINCT FROM v_new ->> v_campo THEN
      INSERT INTO auditoria (tabla, id_registro, campo, valor_anterior, valor_nuevo, usuario_bd)
      VALUES (
        TG_TABLE_NAME,
        (v_new ->> TG_ARGV[0])::int,
        v_campo,
        v_old ->> v_campo,
        v_new ->> v_campo,
        session_user
      );
    END IF;
  END LOOP;
  RETURN NULL;  -- AFTER trigger: el retorno se ignora
END $$;

CREATE TRIGGER trg_auditar_producto
  AFTER UPDATE OF precio_venta, activo ON producto
  FOR EACH ROW EXECUTE FUNCTION fn_auditar('id_producto','precio_venta','activo');

CREATE TRIGGER trg_auditar_usuario
  AFTER UPDATE OF rol, activo ON usuario
  FOR EACH ROW EXECUTE FUNCTION fn_auditar('id_usuario','rol','activo');

CREATE TRIGGER trg_auditar_factura
  AFTER UPDATE OF estado ON factura
  FOR EACH ROW EXECUTE FUNCTION fn_auditar('id_factura','estado');

-- ============================================================
-- T2 (validación): una factura emitida no se borra ni se altera;
-- solo puede anularse. Un CHECK no puede comparar OLD vs NEW.
-- ============================================================
CREATE FUNCTION fn_proteger_factura() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'Las facturas no se borran: anule la factura %', OLD.id_factura
      USING ERRCODE = 'restrict_violation';
  END IF;

  IF OLD.estado = 'Anulada' THEN
    RAISE EXCEPTION 'La factura % está anulada y no admite cambios', OLD.id_factura
      USING ERRCODE = 'check_violation';
  END IF;

  IF OLD.estado = 'Pagada'
     AND (NEW.estado <> 'Anulada'
          OR to_jsonb(NEW) - 'estado' IS DISTINCT FROM to_jsonb(OLD) - 'estado') THEN
    RAISE EXCEPTION 'La factura % ya fue pagada: solo puede anularse', OLD.id_factura
      USING ERRCODE = 'check_violation';
  END IF;

  RETURN NEW;
END $$;

CREATE TRIGGER trg_proteger_factura
  BEFORE UPDATE OR DELETE ON factura
  FOR EACH ROW EXECUTE FUNCTION fn_proteger_factura();

-- ============================================================
-- T3 (validación entre tablas): solo se piden productos activos
-- en comandas pendientes de ventas abiertas.
-- Un CHECK no puede consultar otras tablas.
-- ============================================================
CREATE FUNCTION fn_validar_detalle_comanda() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
  v_venta   text;
  v_comanda text;
BEGIN
  SELECT v.estado, c.estado
    INTO v_venta, v_comanda
  FROM comanda c
  JOIN venta v USING (id_venta)
  WHERE c.id_comanda = NEW.id_comanda;

  IF v_venta IS NULL THEN
    RAISE EXCEPTION 'La comanda % no existe', NEW.id_comanda
      USING ERRCODE = 'foreign_key_violation';
  END IF;

  IF v_venta <> 'Abierta' THEN
    RAISE EXCEPTION 'No se pueden agregar consumos a una venta %', v_venta
      USING ERRCODE = 'check_violation';
  END IF;

  IF v_comanda <> 'Pendiente' THEN
    RAISE EXCEPTION 'La comanda ya está %, cree una nueva', v_comanda
      USING ERRCODE = 'check_violation';
  END IF;

  IF NOT (SELECT activo FROM producto WHERE id_producto = NEW.id_producto) THEN
    RAISE EXCEPTION 'El producto % está inactivo', NEW.id_producto
      USING ERRCODE = 'check_violation';
  END IF;

  RETURN NEW;
END $$;

CREATE TRIGGER trg_validar_detalle_comanda
  BEFORE INSERT OR UPDATE ON detalle_comanda
  FOR EACH ROW EXECUTE FUNCTION fn_validar_detalle_comanda();

-- ============================================================
-- T4 (validación): un combo es un producto 'paquete' y no contiene
-- otros paquetes (evita recursión de combos).
-- ============================================================
CREATE FUNCTION fn_validar_combo() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
  v_tipo_combo text;
  v_tipo_hijo  text;
BEGIN
  SELECT tipo INTO v_tipo_combo FROM producto WHERE id_producto = NEW.id_combo;
  IF v_tipo_combo IS NULL THEN
    RAISE EXCEPTION 'El producto % no existe', NEW.id_combo
      USING ERRCODE = 'foreign_key_violation';
  END IF;
  IF v_tipo_combo <> 'paquete' THEN
    RAISE EXCEPTION 'El producto % no es de tipo paquete', NEW.id_combo
      USING ERRCODE = 'check_violation';
  END IF;

  SELECT tipo INTO v_tipo_hijo FROM producto WHERE id_producto = NEW.id_producto_hijo;
  IF v_tipo_hijo IS NULL THEN
    RAISE EXCEPTION 'El producto hijo % no existe', NEW.id_producto_hijo
      USING ERRCODE = 'foreign_key_violation';
  END IF;
  IF v_tipo_hijo = 'paquete' THEN
    RAISE EXCEPTION 'Un combo no puede contener otro combo'
      USING ERRCODE = 'check_violation';
  END IF;

  RETURN NEW;
END $$;

CREATE TRIGGER trg_validar_combo
  BEFORE INSERT OR UPDATE ON componente_combo
  FOR EACH ROW EXECUTE FUNCTION fn_validar_combo();