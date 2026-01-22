-- ---------------------------------ALUMNOS EN RIESGO ACADEMICO 


DELIMITER $$

DROP PROCEDURE IF EXISTS sp_reporte_alumnos_en_riesgo $$
CREATE PROCEDURE sp_reporte_alumnos_en_riesgo()
BEGIN
  -- DECLAREs primero (regla MySQL)
  DECLARE done INT DEFAULT 0;

  DECLARE v_numCuenta INT;
  DECLARE v_nombreAlumno VARCHAR(120);
  DECLARE v_carrera VARCHAR(50);
  DECLARE v_semestres_riesgo INT;
  DECLARE v_detalle_semestres TEXT;

  -- Cursor: recorre todos los alumnos
  DECLARE cur_alumnos CURSOR FOR
    SELECT e.numCuenta
    FROM tEstudiante e;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

  -- Tabla temporal para devolver el reporte
  DROP TEMPORARY TABLE IF EXISTS tmp_reporte_riesgo;
  CREATE TEMPORARY TABLE tmp_reporte_riesgo (
    numCuenta INT,
    nombreAlumno VARCHAR(120),
    carrera VARCHAR(50),
    semestresEnRiesgo INT,
    detalleSemestres TEXT
  );

  OPEN cur_alumnos;

  loop_alumnos: LOOP
    FETCH cur_alumnos INTO v_numCuenta;
    IF done = 1 THEN
      LEAVE loop_alumnos;
    END IF;

    -- Nombre y carrera del alumno
    SELECT
      CONCAT(e.nombres, ' ', e.aPaterno, IFNULL(CONCAT(' ', e.aMaterno), '')),
      c.nombre
    INTO
      v_nombreAlumno,
      v_carrera
    FROM tEstudiante e
    JOIN tCarrera c ON c.idCarrera = e.idCarrera
    WHERE e.numCuenta = v_numCuenta;

    /*
      Contar semestres donde el promedio semestral del alumno < 7
      (solo considerando calificaciones no NULL)
    */
    SELECT COUNT(*)
    INTO v_semestres_riesgo
    FROM (
      SELECT
        cu.idSemestre,
        AVG(i.calificacionFinal) AS prom_sem
      FROM tInscribe i
      JOIN tCurso cu ON cu.idCurso = i.idCurso
      WHERE i.numCuenta = v_numCuenta
        AND i.calificacionFinal IS NOT NULL
      GROUP BY cu.idSemestre
      HAVING AVG(i.calificacionFinal) < 7
    ) t;

    -- Si tiene más de 3 semestres en riesgo, lo agregamos al reporte
    IF v_semestres_riesgo > 3 THEN

      -- Detalle de semestres en riesgo (nombre del semestre + promedio)
      SELECT GROUP_CONCAT(CONCAT(se.nombre, ' (', ROUND(x.prom_sem, 2), ')')
                          ORDER BY x.idSemestre SEPARATOR ', ')
      INTO v_detalle_semestres
      FROM (
        SELECT
          cu.idSemestre,
          AVG(i.calificacionFinal) AS prom_sem
        FROM tInscribe i
        JOIN tCurso cu ON cu.idCurso = i.idCurso
        WHERE i.numCuenta = v_numCuenta
          AND i.calificacionFinal IS NOT NULL
        GROUP BY cu.idSemestre
        HAVING AVG(i.calificacionFinal) < 7
      ) x
      JOIN tSemestre se ON se.idSemestre = x.idSemestre;

      INSERT INTO tmp_reporte_riesgo
        (numCuenta, nombreAlumno, carrera, semestresEnRiesgo, detalleSemestres)
      VALUES
        (v_numCuenta, v_nombreAlumno, v_carrera, v_semestres_riesgo, v_detalle_semestres);

    END IF;

  END LOOP;

  CLOSE cur_alumnos;

  -- Entregar reporte final
  SELECT *
  FROM tmp_reporte_riesgo
  ORDER BY semestresEnRiesgo DESC, carrera, nombreAlumno;

END $$

DELIMITER ;