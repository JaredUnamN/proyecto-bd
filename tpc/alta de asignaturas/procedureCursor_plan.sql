
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_generar_plan_para_asignatura $$
CREATE PROCEDURE sp_generar_plan_para_asignatura(
  IN p_idAsignatura INT,
  IN p_idCarrera INT
)
BEGIN
  DECLARE done INT DEFAULT 0;
  DECLARE v_idSemestre INT;

  DECLARE cur_sem CURSOR FOR
    SELECT idSemestre
    FROM tSemestre
    ORDER BY idSemestre;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

  -- Validaciones mínimas
  IF p_idAsignatura IS NULL OR p_idCarrera IS NULL THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Datos inválidos para generar plan.';
  END IF;

  OPEN cur_sem;

  loop_sem: LOOP
    FETCH cur_sem INTO v_idSemestre;
    IF done = 1 THEN
      LEAVE loop_sem;
    END IF;

    INSERT IGNORE INTO tPlanCarrera (idCarrera, idAsignatura, idSemestre)
    VALUES (p_idCarrera, p_idAsignatura, v_idSemestre);

  END LOOP;

  CLOSE cur_sem;
END $$

DELIMITER ;