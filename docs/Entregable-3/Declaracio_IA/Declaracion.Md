# Declaración de Uso de Inteligencia Artificial en el Proyecto "Sabor & Stock"

En el desarrollo de este proyecto de base de datos (PostgreSQL), se utilizó Inteligencia Artificial (IA) como un asistente técnico y de productividad. A continuación, se detalla de qué manera se aplicó esta herramienta en las distintas fases del desarrollo.

## 1. Organización del Proyecto
La IA fue fundamental para estructurar el código de manera modular y mantenible. Se utilizó para:
*   Separar las responsabilidades del código en distintos archivos (DDL para tablas, DML para semillas, funciones, triggers, vistas y seguridad).
*   Diseñar la nomenclatura de tablas, columnas y restricciones de manera coherente (ej. prefijos `fn_`, `trg_`, `pr_`).
*   Estructurar la documentación del repositorio.

## 2. Solución de Problemas (Debugging y Troubleshooting)
Se empleó la IA para identificar, analizar y corregir errores comunes y complejos durante la implementación:
*   **Diagnóstico de errores de PostgreSQL:** Resolución de restricciones del motor, como la prohibición de usar subconsultas directamente dentro de un `CALL` (solucionado implementando bloques `DO $$`).
*   **Conflictos de Roles:** Corrección de errores de atributos incompatibles en los roles de seguridad (`rol_app`, `rol_analista`), implementando scripts idempotentes (que se pueden ejecutar varias veces).
*   **Integridad de Datos:** Detección de fallos lógicos en la inserción de datos (como el uso implícito de valores por defecto en columnas de `estado`), lo que evitaba que se ejecutaran correctamente las funciones de facturación y compras.

## 3. Creación de Imágenes y Diagramación
*(Nota: Ajusta este punto si usaste generadores de imágenes como DALL-E/Midjourney o si te refieres a diagramas)*
*   La IA asistió en la conceptualización visual del sistema, ayudando a definir la estructura para el diseño del modelo Entidad-Relación (ERD).
*   Generación de esquemas visuales y flujos de proceso (ej. el flujo de apertura de caja, toma de comanda y facturación) para comprender la interacción entre las tablas y los roles del restaurante.

## 4. Orden de Scripts y de Ejecución
Uno de los mayores aportes de la IA fue la resolución de dependencias para garantizar que el despliegue de la base de datos desde cero fuera exitoso. Se estableció un orden lógico y estricto de ejecución:
1.  Creación de roles (`roles.sql`).
2.  Creación del esquema base (`001_esquema_base.sql`).
3.  Aplicación de correcciones de integridad (`002_correcciones_integridad.sql`).
4.  Creación de funciones y procedimientos (`003_funciones.sql`).
5.  Implementación de triggers (`004_triggers.sql`).
6.  Creación de vistas analíticas (`005_vistas.sql`).
7.  Aplicación de políticas de seguridad y permisos (`006_seguridad.sql`).
8.  Creación de índices para rendimiento (`007_indices.sql`).
9.  Poblado de datos de prueba de forma determinista (`001_datos_semilla.sql`).

## 5. Comentarios para Ayuda Visual al Ejecutar
Para facilitar el mantenimiento por parte de otros desarrolladores y la sustentación del proyecto, la IA generó documentación en línea y ayudas visuales dentro del código:
*   **Separadores de bloques:** Uso de comentarios estructurados (`-- ====`) para dividir scripts largos (como la semilla y la demo).
*   **Alertas de comportamiento esperado:** Comentarios explícitos como `-- ERROR ESPERADO: "La venta 9999 no existe"` o `-- NOTA: El trigger de la base de datos lo impedirá`, permitiendo que quien ejecute la demo entienda que los errores en rojo son parte del éxito de las validaciones.
*   **Marcado de correcciones (FIXES):** Etiquetas dentro de los scripts de inserción de datos (`-- FIX 1`, `-- FIX 2`) que explican por qué se pasan parámetros explícitos para evitar fallos de nulidad o restricciones.