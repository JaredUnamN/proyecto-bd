
-- PROCEDURE CON HISTORICO DE SEMESTRES POR ALUMNO, RECIBE EL PARAMETRO ALUMNIO
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_historial_alumno $$
CREATE PROCEDURE sp_historial_alumno(IN p_numCuenta INT)
BEGIN
  -- 1) DECLAREs (SIEMPRE primero)
  DECLARE done INT DEFAULT 0;

  DECLARE v_semestre VARCHAR(50);
  DECLARE v_asignatura VARCHAR(50);
  DECLARE v_calif INT;

  -- Cursor: materias y semestre del alumno
  DECLARE cur_hist CURSOR FOR
    SELECT
      se.nombre AS semestre,
      a.nombre  AS asignatura,
      i.calificacionFinal
    FROM tInscribe i
    JOIN tCurso cu     ON cu.idCurso = i.idCurso
    JOIN tSemestre se  ON se.idSemestre = cu.idSemestre
    JOIN tAsignatura a ON a.idAsignatura = cu.idAsignatura
    WHERE i.numCuenta = p_numCuenta
    ORDER BY se.idSemestre, a.nombre;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

  -- 2) Ya después puedes crear la tabla temporal
  DROP TEMPORARY TABLE IF EXISTS tmp_historial_alumno;
  CREATE TEMPORARY TABLE tmp_historial_alumno (
    semestre VARCHAR(50),
    asignatura VARCHAR(50),
    calificacionFinal INT
  );

  -- 3) Cursor loop
  OPEN cur_hist;

  loop_hist: LOOP
    FETCH cur_hist INTO v_semestre, v_asignatura, v_calif;
    IF done = 1 THEN
      LEAVE loop_hist;
    END IF;

    INSERT INTO tmp_historial_alumno (semestre, asignatura, calificacionFinal)
    VALUES (v_semestre, v_asignatura, v_calif);
  END LOOP;

  CLOSE cur_hist;

  -- 4) Devolver resultados
  SELECT * FROM tmp_historial_alumno;
END $$

DELIMITER ;


CALL sp_historial_alumno(4);
