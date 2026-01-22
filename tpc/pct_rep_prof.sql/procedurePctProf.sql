DELIMITER $$

DROP PROCEDURE IF EXISTS sp_detectar_profesores_alta_reprobacion $$
CREATE PROCEDURE sp_detectar_profesores_alta_reprobacion()
BEGIN
  DECLARE done INT DEFAULT 0;

  DECLARE v_idProfesor INT;
  DECLARE v_nombreProfesor VARCHAR(120);

  DECLARE v_totalCalificados INT DEFAULT 0;
  DECLARE v_totalReprobados INT DEFAULT 0;
  DECLARE v_porcentaje DECIMAL(6,2) DEFAULT 0;

  -- Cursor: recorre todos los profesores
  DECLARE cur_prof CURSOR FOR
    SELECT
      p.idProfesor,
      CONCAT(p.nombres, ' ', p.aPaterno, IFNULL(CONCAT(' ', p.aMaterno), ''))
    FROM tProfesor p;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

  -- (Opcional) limpiar alertas de hoy para regenerar reporte
  DELETE FROM tProfesorAlerta
  WHERE DATE(fechaGeneracion) = CURDATE();

  OPEN cur_prof;

  loop_prof: LOOP
    FETCH cur_prof INTO v_idProfesor, v_nombreProfesor;
    IF done = 1 THEN
      LEAVE loop_prof;
    END IF;

    -- Total de alumnos calificados en cursos de ese profesor
    SELECT COUNT(*)
      INTO v_totalCalificados
    FROM tCurso cu
    JOIN tInscribe i ON i.idCurso = cu.idCurso
    WHERE cu.idProfesor = v_idProfesor
      AND i.calificacionFinal IS NOT NULL;

    -- Total reprobados (regla: < 7)
    SELECT COUNT(*)
      INTO v_totalReprobados
    FROM tCurso cu
    JOIN tInscribe i ON i.idCurso = cu.idCurso
    WHERE cu.idProfesor = v_idProfesor
      AND i.calificacionFinal IS NOT NULL
      AND i.calificacionFinal < 7;

    -- Calcular porcentaje (evitar división entre cero)
    IF v_totalCalificados = 0 THEN
      SET v_porcentaje = 0;
    ELSE
      SET v_porcentaje = ROUND((v_totalReprobados / v_totalCalificados) * 100, 2);
    END IF;

    -- Regla: insertar alerta si supera 40%
    IF v_porcentaje > 40 THEN
      INSERT INTO tProfesorAlerta
        (idProfesor, nombreProfesor, totalCalificados, totalReprobados, porcentajeReprobacion)
      VALUES
        (v_idProfesor, v_nombreProfesor, v_totalCalificados, v_totalReprobados, v_porcentaje);
    END IF;

  END LOOP;

  CLOSE cur_prof;

  -- Mostrar reporte final
  SELECT *
  FROM tProfesorAlerta
  WHERE DATE(fechaGeneracion) = CURDATE()
  ORDER BY porcentajeReprobacion DESC, totalReprobados DESC;
END $$

DELIMITER ;