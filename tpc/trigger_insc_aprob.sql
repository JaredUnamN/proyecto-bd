-- ------------------------ALUMNO QUE NO SE PUEDA INSCRIBIR A UN CURSO DE UNA MATERIA QUE YA APROBO


DELIMITER $$

DROP TRIGGER IF EXISTS trg_inscribe_no_recursar_si_aprobo $$
CREATE TRIGGER trg_inscribe_no_recursar_si_aprobo
BEFORE INSERT ON tInscribe
FOR EACH ROW
BEGIN
  DECLARE v_idAsignatura_nueva INT;
  DECLARE v_min_calif_previa INT;

  -- Asignatura del curso al que se quiere inscribir
  SELECT cu.idAsignatura
    INTO v_idAsignatura_nueva
  FROM tCurso cu
  WHERE cu.idCurso = NEW.idCurso;

  IF v_idAsignatura_nueva IS NULL THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'No permitido: el curso no existe.';
  END IF;

  -- Peor calificación previa del alumno en esa misma asignatura (si existe)
  SELECT MIN(i.calificacionFinal)
    INTO v_min_calif_previa
  FROM tInscribe i
  JOIN tCurso cu_prev
    ON cu_prev.idCurso = i.idCurso
  WHERE i.numCuenta = NEW.numCuenta
    AND cu_prev.idAsignatura = v_idAsignatura_nueva
    AND i.calificacionFinal IS NOT NULL;

  -- Si ya hay historial, solo permitir si alguna vez tuvo < 5
  IF v_min_calif_previa IS NOT NULL AND v_min_calif_previa > 5 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'No permitido: el alumno ya aprobó esta asignatura y no puede recursarla.';
  END IF;

END $$

DELIMITER ;