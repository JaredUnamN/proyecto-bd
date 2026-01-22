-- ------------------------------------------------------------ TABLA DE PORCENTAJES DE REP POR PROFESOR

CREATE TABLE IF NOT EXISTS tProfesorAlerta (
  idAlerta INT AUTO_INCREMENT PRIMARY KEY,
  idProfesor INT NOT NULL,
  nombreProfesor VARCHAR(120) NOT NULL,
  totalCalificados INT NOT NULL,
  totalReprobados INT NOT NULL,
  porcentajeReprobacion DECIMAL(6,2) NOT NULL,
  fechaGeneracion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

  INDEX (idProfesor),
  INDEX (fechaGeneracion),
  FOREIGN KEY (idProfesor) REFERENCES tProfesor(idProfesor)
    ON DELETE CASCADE ON UPDATE CASCADE
);
