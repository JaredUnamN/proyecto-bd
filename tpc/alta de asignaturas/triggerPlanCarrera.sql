DELIMITER $$

DROP TRIGGER IF EXISTS trg_asignatura_generar_plan_ai $$
CREATE TRIGGER trg_asignatura_generar_plan_ai
AFTER INSERT ON tAsignatura
FOR EACH ROW
BEGIN
  CALL sp_generar_plan_para_asignatura(NEW.idAsignatura, NEW.idCarrera);
END $$

DELIMITER ;