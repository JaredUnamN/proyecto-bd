DELIMITER $$

DROP TRIGGER IF EXISTS trg_inscribe_validar_carrera_insert $$
CREATE TRIGGER trg_inscribe_validar_carrera_insert
BEFORE INSERT ON tInscribe
FOR EACH ROW
BEGIN
  DECLARE v_carrera_alumno INT;
  DECLARE v_carrera_curso  INT;
  DECLARE v_carrera_asig   INT;

  -- Carrera del alumno
  SELECT e.idCarrera
    INTO v_carrera_alumno
  FROM tEstudiante e
  WHERE e.numCuenta = NEW.numCuenta;

  -- Carrera y asignatura del curso
  SELECT cu.idCarrera, a.idCarrera
    INTO v_carrera_curso, v_carrera_asig
  FROM tCurso cu
  JOIN tAsignatura a ON a.idAsignatura = cu.idAsignatura
  WHERE cu.idCurso = NEW.idCurso;

  -- Validaciones
  IF v_carrera_alumno IS NULL OR v_carrera_curso IS NULL OR v_carrera_asig IS NULL THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Error: alumno/curso/asignatura no existe.';
  END IF;

  IF v_carrera_alumno <> v_carrera_curso OR v_carrera_alumno <> v_carrera_asig THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'No permitido: el alumno no puede inscribirse a una asignatura fuera de su carrera.';
  END IF;

END $$

DELIMITER ;