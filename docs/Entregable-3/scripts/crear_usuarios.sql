\set ON_ERROR_STOP on
BEGIN;

DO $cuentas$
DECLARE
  nombre text;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_app')
     OR NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_analista') THEN
    RAISE EXCEPTION 'Ejecute roles.sql antes de crear las cuentas';
  END IF;

  FOREACH nombre IN ARRAY ARRAY['sabor_app', 'sabor_analista'] LOOP
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = nombre) THEN
      RAISE EXCEPTION 'La cuenta % ya existe; no se modificó', nombre;
    END IF;
    EXECUTE format('CREATE ROLE %I LOGIN', nombre);
  END LOOP;
END
$cuentas$;

SET LOCAL password_encryption = 'scram-sha-256';
\password sabor_app
\password sabor_analista

GRANT rol_app TO sabor_app;
GRANT rol_analista TO sabor_analista;
ALTER ROLE sabor_analista SET default_transaction_read_only = on;

COMMIT;
