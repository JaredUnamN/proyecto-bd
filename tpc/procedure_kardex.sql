-- ---------------------------- KARDEX
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_kardex_alumno $$
CREATE PROCEDURE sp_kardex_alumno(IN p_numCuenta INT)
BEGIN
  -- DECLAREs primero
  DECLARE done INT DEFAULT 0;

  DECLARE v_idSemestre INT;
  DECLARE v_semestre VARCHAR(50);

  DECLARE v_idAsignatura INT;
  DECLARE v_asignatura VARCHAR(50);
  DECLARE v_creditos INT;

  DECLARE v_calif INT;
  DECLARE v_estado VARCHAR(20);

  DECLARE v_creditos_acumulados INT DEFAULT 0;

  -- Cursor: recorre el historial del alumno por semestre y asignatura
  DECLARE cur_kardex CURSOR FOR
    SELECT
      cu.idSemestre,
      se.nombre AS semestre,
      a.idAsignatura,
      a.nombre AS asignatura,
      a.creditos,
      i.calificacionFinal
    FROM tInscribe i
    JOIN tCurso cu      ON cu.idCurso = i.idCurso
    JOIN tSemestre se   ON se.idSemestre = cu.idSemestre
    JOIN tAsignatura a  ON a.idAsignatura = cu.idAsignatura
    WHERE i.numCuenta = p_numCuenta
    ORDER BY cu.idSemestre, a.nombre;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

  -- Tabla temporal de salida
  DROP TEMPORARY TABLE IF EXISTS tmp_kardex;
  CREATE TEMPORARY TABLE tmp_kardex (
    numCuenta INT,
    semestre VARCHAR(50),
    asignatura VARCHAR(50),
    creditos INT,
    calificacionFinal INT,
    estado VARCHAR(20),
    creditosAcumulados INT
  );

  OPEN cur_kardex;

  loop_k: LOOP
    FETCH cur_kardex
      INTO v_idSemestre, v_semestre, v_idAsignatura, v_asignatura, v_creditos, v_calif;

    IF done = 1 THEN
      LEAVE loop_k;
    END IF;

    -- Estado según calificación
    IF v_calif IS NULL THEN
      SET v_estado = 'SIN CALIFICAR';
    ELSEIF v_calif >= 5 THEN
      SET v_estado = 'APROBADA';
      SET v_creditos_acumulados = v_creditos_acumulados + v_creditos;
    ELSE
      SET v_estado = 'REPROBADA';
    END IF;

    -- Insertar fila al kardex
    INSERT INTO tmp_kardex
      (numCuenta, semestre, asignatura, creditos, calificacionFinal, estado, creditosAcumulados)
    VALUES
      (p_numCuenta, v_semestre, v_asignatura, v_creditos, v_calif, v_estado, v_creditos_acumulados);

  END LOOP;

  CLOSE cur_kardex;

  -- Devolver kardex
  SELECT *
  FROM tmp_kardex
  ORDER BY semestre, asignatura;

END $$

DELIMITER ;


CALL sp_kardex_alumno(10);