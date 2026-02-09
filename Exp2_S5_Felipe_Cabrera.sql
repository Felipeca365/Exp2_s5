DECLARE
  /* ------------------------------------------------------------
     Cursor:
     Obtiene el resumen por mes (YYYYMM) y calcula montos y puntos
     separados por tipo de transacción (101, 102, 103).
     ------------------------------------------------------------ */
  CURSOR c_resumen IS
    SELECT
      TO_CHAR(t.fecha_transaccion, 'YYYYMM') AS mes_anno,

      /* Compras (101) */
      SUM(CASE WHEN t.cod_tptran_tarjeta = 101 THEN t.monto_transaccion ELSE 0 END) AS monto_total_compras,
      SUM(CASE WHEN t.cod_tptran_tarjeta = 101 THEN TRUNC(t.monto_transaccion / 1000) ELSE 0 END) AS total_puntos_compras,

      /* Avances (102) */
      SUM(CASE WHEN t.cod_tptran_tarjeta = 102 THEN t.monto_transaccion ELSE 0 END) AS monto_total_avances,
      SUM(CASE WHEN t.cod_tptran_tarjeta = 102 THEN TRUNC(t.monto_transaccion / 1000) ELSE 0 END) AS total_puntos_avances,

      /* Súper avances (103) */
      SUM(CASE WHEN t.cod_tptran_tarjeta = 103 THEN t.monto_transaccion ELSE 0 END) AS monto_total_savances,
      SUM(CASE WHEN t.cod_tptran_tarjeta = 103 THEN TRUNC(t.monto_transaccion / 1000) ELSE 0 END) AS total_puntos_savances

    FROM transaccion_tarjeta_cliente t
    GROUP BY TO_CHAR(t.fecha_transaccion, 'YYYYMM')
    ORDER BY TO_CHAR(t.fecha_transaccion, 'YYYYMM');

  /* ------------------------------------------------------------
     Variables:
     Se declaran con %TYPE para asegurar compatibilidad con la
     tabla destino (RESUMEN_PUNTOS_TARJETA_CATB).
     ------------------------------------------------------------ */
  v_mes_anno              resumen_puntos_tarjeta_catb.mes_anno%TYPE;
  v_monto_total_compras   resumen_puntos_tarjeta_catb.monto_total_compras%TYPE;
  v_total_puntos_compras  resumen_puntos_tarjeta_catb.total_puntos_compras%TYPE;
  v_monto_total_avances   resumen_puntos_tarjeta_catb.monto_total_avances%TYPE;
  v_total_puntos_avances  resumen_puntos_tarjeta_catb.total_puntos_avances%TYPE;
  v_monto_total_savances  resumen_puntos_tarjeta_catb.monto_total_savances%TYPE;
  v_total_puntos_savances resumen_puntos_tarjeta_catb.total_puntos_savances%TYPE;

BEGIN
  /* ------------------------------------------------------------
     1) Limpieza previa:
     Se elimina el contenido de la tabla resumen para evitar
     duplicidad de registros al ejecutar el script varias veces.
     ------------------------------------------------------------ */
  DELETE FROM resumen_puntos_tarjeta_catb;

  /* ------------------------------------------------------------
     2) Recorrido del cursor:
     Por cada mes calculado, se asignan resultados a variables y
     luego se inserta un registro en la tabla resumen.
     ------------------------------------------------------------ */
  FOR r IN c_resumen LOOP

    /* Asignación a variables (uso explícito de variables) */
    v_mes_anno              := r.mes_anno;
    v_monto_total_compras   := r.monto_total_compras;
    v_total_puntos_compras  := r.total_puntos_compras;
    v_monto_total_avances   := r.monto_total_avances;
    v_total_puntos_avances  := r.total_puntos_avances;
    v_monto_total_savances  := r.monto_total_savances;
    v_total_puntos_savances := r.total_puntos_savances;

    /* Inserción en tabla destino (DML INSERT) */
    INSERT INTO resumen_puntos_tarjeta_catb (
      mes_anno,
      monto_total_compras,  total_puntos_compras,
      monto_total_avances,  total_puntos_avances,
      monto_total_savances, total_puntos_savances
    ) VALUES (
      v_mes_anno,
      v_monto_total_compras,  v_total_puntos_compras,
      v_monto_total_avances,  v_total_puntos_avances,
      v_monto_total_savances, v_total_puntos_savances
    );

  END LOOP;

  /* Confirmación de cambios */
  COMMIT;

END;
/
------------------------------------------------------------
-- Verificación posterior (consulta de control)
------------------------------------------------------------
SELECT COUNT(*) AS filas
FROM resumen_puntos_tarjeta_catb;

SELECT *
FROM resumen_puntos_tarjeta_catb
ORDER BY mes_anno;

-- (Opcional) Validar que no existan meses duplicados
SELECT mes_anno, COUNT(*) AS cant
FROM resumen_puntos_tarjeta_catb
GROUP BY mes_anno
HAVING COUNT(*) > 1;



