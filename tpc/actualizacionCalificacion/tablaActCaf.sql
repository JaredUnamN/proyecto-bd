--  -----------------------------------ACTUALIZACION DE CALIFICACION 
CREATE TABLE IF NOT EXISTS tBitacoraCambioCalificacion (
  idBitacora INT AUTO_INCREMENT PRIMARY KEY,
  nombreProfesor VARCHAR(120) NOT NULL,
  asignatura VARCHAR(50) NOT NULL,
  semestre VARCHAR(50) NOT NULL,
  numCuenta INT NOT NULL,
  calificacionAnterior INT,
  calificacionNueva INT,
  fechaActualizacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

  INDEX (numCuenta),
  INDEX (fechaActualizacion)
);