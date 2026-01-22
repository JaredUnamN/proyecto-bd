CREATE TABLE IF NOT EXISTS tBitacoraInscripcion (
  idBitacora INT AUTO_INCREMENT PRIMARY KEY,
  folio INT NOT NULL,
  numCuenta INT NOT NULL,
  alumnoNombreCompleto VARCHAR(120) NOT NULL,
  idCurso INT NOT NULL,
  asignatura VARCHAR(50) NOT NULL,
  fechaInscripcion DATE NOT NULL,
  profesorNombreCompleto VARCHAR(120) NOT NULL,
  semestre VARCHAR(50) NOT NULL,
  fechaRegistro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

  INDEX (folio),
  INDEX (numCuenta),
  INDEX (idCurso)
);
