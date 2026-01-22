DELIMITER $$

DROP PROCEDURE IF EXISTS sp_registrar_cambio_calificacion $$
CREATE PROCEDURE sp_registrar_cambio_calificacion(
  IN p_numCuenta INT,
  IN p_idCurso INT,
  IN p_califAnterior INT,
  IN p_califNueva INT
)
BEGIN
  -- DECLAREs primero
  DECLARE done INT DEFAULT 0;

  DECLARE v_profesor VARCHAR(120);
  DECLARE v_asignatura VARCHAR(50);
  DECLARE v_semestre VARCHAR(50);

  -- Cursor: obtiene profesor, asignatura y semestre del curso
  DECLARE cur_info CURSOR FOR
    SELECT
      CONCAT(p.nombres, ' ', p.aPaterno, IFNULL(CONCAT(' ', p.aMaterno), '')) AS nombreProfesor,
      a.nombre AS asignatura,
      s.nombre AS semestre
    FROM tCurso cu
    JOIN tProfesor p   ON p.idProfesor = cu.idProfesor
    JOIN tAsignatura a ON a.idAsignatura = cu.idAsignatura
    JOIN tSemestre s   ON s.idSemestre = cu.idSemestre
    WHERE cu.idCurso = p_idCurso;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

  -- Abrir cursor y leer 1 fila
  OPEN cur_info;

  FETCH cur_info INTO v_profesor, v_asignatura, v_semestre;

  CLOSE cur_info;

  -- Si no encontró el curso, aborta
  IF done = 1 OR v_profesor IS NULL OR v_asignatura IS NULL OR v_semestre IS NULL THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'No se pudo registrar el cambio: curso/profesor/asignatura/semestre no encontrado.';
  END IF;

  -- Insertar en bitácora
  INSERT INTO tBitacoraCambioCalificacion
    (nombreProfesor, asignatura, semestre, numCuenta, calificacionAnterior, calificacionNueva)
  VALUES
    (v_profesor, v_asignatura, v_semestre, p_numCuenta, p_califAnterior, p_califNueva);

END $$
DELIMITER ;