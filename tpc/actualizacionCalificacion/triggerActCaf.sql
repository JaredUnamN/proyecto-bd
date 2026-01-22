
DELIMITER $$

DROP TRIGGER IF EXISTS trg_bitacora_cambio_calificacion $$
CREATE TRIGGER trg_bitacora_cambio_calificacion
AFTER UPDATE ON tInscribe
FOR EACH ROW
BEGIN
  -- Solo si cambió calificacionFinal (incluye NULL->valor o valor->otro)
  IF NOT (OLD.calificacionFinal <=> NEW.calificacionFinal) THEN
    CALL sp_registrar_cambio_calificacion(
      NEW.numCuenta,
      NEW.idCurso,
      OLD.calificacionFinal,
      NEW.calificacionFinal
    );
  END IF;
END $$

DELIMITER ;
