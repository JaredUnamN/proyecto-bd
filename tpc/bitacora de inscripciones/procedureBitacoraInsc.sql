-- PROCEDURE PARA INSERTAR DATOS EN LA BITACORA
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_registrar_bitacora_inscripcion $$
CREATE PROCEDURE sp_registrar_bitacora_inscripcion(
  IN p_folio INT,
  IN p_numCuenta INT,
  IN p_idCurso INT,
  IN p_fechaInscripcion DATE
)
BEGIN
  DECLARE v_alumno VARCHAR(120);
  DECLARE v_asignatura VARCHAR(50);
  DECLARE v_profesor VARCHAR(120);
  DECLARE v_semestre VARCHAR(50);

  -- Alumno
  SELECT CONCAT(e.nombres, ' ', e.aPaterno, IFNULL(CONCAT(' ', e.aMaterno), ''))
    INTO v_alumno
  FROM tEstudiante e
  WHERE e.numCuenta = p_numCuenta;

  -- Curso -> Asignatura, Profesor, Semestre
  SELECT
    a.nombre,
    CONCAT(p.nombres, ' ', p.aPaterno, IFNULL(CONCAT(' ', p.aMaterno), '')),
    s.nombre
  INTO
    v_asignatura,
    v_profesor,
    v_semestre
  FROM tCurso cu
  JOIN tAsignatura a ON a.idAsignatura = cu.idAsignatura
  JOIN tProfesor p   ON p.idProfesor   = cu.idProfesor
  JOIN tSemestre s   ON s.idSemestre   = cu.idSemestre
  WHERE cu.idCurso = p_idCurso;

  -- Validación básica
  IF v_alumno IS NULL OR v_asignatura IS NULL OR v_profesor IS NULL OR v_semestre IS NULL THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'No se pudo registrar en bitácora: datos incompletos (alumno/curso).';
  END IF;

  -- Insertar bitácora
  INSERT INTO tBitacoraInscripcion
  (folio, numCuenta, alumnoNombreCompleto, idCurso, asignatura, fechaInscripcion, profesorNombreCompleto, semestre)
  VALUES
  (p_folio, p_numCuenta, v_alumno, p_idCurso, v_asignatura, p_fechaInscripcion, v_profesor, v_semestre);

END $$

DELIMITER ;