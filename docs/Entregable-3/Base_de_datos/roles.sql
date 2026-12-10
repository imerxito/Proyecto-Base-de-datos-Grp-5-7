DO $roles$
DECLARE
  nombre text;
BEGIN
  FOREACH nombre IN ARRAY ARRAY['rol_app', 'rol_analista'] LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = nombre) THEN
      EXECUTE format('CREATE ROLE %I NOLOGIN', nombre);
    ELSIF EXISTS (
      SELECT 1 FROM pg_roles
      WHERE rolname = nombre
        AND (rolcanlogin OR rolsuper OR rolcreaterole OR rolcreatedb OR rolreplication OR rolbypassrls)
    ) OR EXISTS (
      SELECT 1 FROM pg_auth_members m JOIN pg_roles r ON r.oid = m.member
      WHERE r.rolname = nombre
    ) THEN
      RAISE EXCEPTION 'El rol % ya existe con atributos o membresías incompatibles', nombre;
    END IF;
  END LOOP;
END
$roles$;
