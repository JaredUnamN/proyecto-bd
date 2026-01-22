DELIMITER $$

DROP TRIGGER IF EXISTS trg_inscribe_bitacora_ai $$
CREATE TRIGGER trg_inscribe_bitacora_ai
AFTER INSERT ON tInscribe
FOR EACH ROW
BEGIN
  CALL sp_registrar_bitacora_inscripcion(
    NEW.folio,
    NEW.numCuenta,
    NEW.idCurso,
    NEW.fechaInscripción
  );
END $$

DELIMITER ;
