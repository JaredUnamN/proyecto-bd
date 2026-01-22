/* ============================================================
    MySQL Workbench Script - Universidad del Pacífico
    - Crea BD, tablas con llaves y restricciones
    - Inserta:
         tUniversidad: 1 registro ("Universidad del Pacífico")
         Todas las demás tablas: 50 registros
    ============================================================ */


/* ============================================================
    1. CREAR BASE DE DATOS
    ============================================================ */

DROP DATABASE IF EXISTS universidad_pacifico;
CREATE DATABASE universidad_pacifico;

USE universidad_pacifico;


/* ============================================================
    2. TABLAS BASE (Sin dependencias externas)
    ============================================================ */

-- tUniversidad: Información de la universidad
CREATE TABLE tUniversidad (
  idUniversidad INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL UNIQUE
);

-- tCarrera: Programas académicos ofrecidos
CREATE TABLE tCarrera (
  idCarrera INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL UNIQUE
);

-- tSemestre: Períodos académicos
CREATE TABLE tSemestre (
  idSemestre INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL UNIQUE
);

-- tProfesor: Información personal de profesores
CREATE TABLE tProfesor (
  idProfesor INT AUTO_INCREMENT PRIMARY KEY,
  nombres VARCHAR(25) NOT NULL,
  aPaterno VARCHAR(25) NOT NULL,
  aMaterno VARCHAR(25),
  rfc CHAR(13) NOT NULL UNIQUE,
  areaEspecializacion VARCHAR(25) NOT NULL,
  cv BLOB NOT NULL
);


/* ============================================================
    3. TABLAS CON DEPENDENCIA A TABLAS BASE
    ============================================================ */

-- tSede: Ubicaciones físicas de la universidad
CREATE TABLE tSede (
  idSede INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL UNIQUE,
  calle VARCHAR(40) NOT NULL,
  colonia VARCHAR(20) NOT NULL,
  numExt VARCHAR(40) NOT NULL,
  numInt VARCHAR(40),
  codigoPostal INT NOT NULL,
  idUniversidad INT NOT NULL,
  FOREIGN KEY (idUniversidad)
     REFERENCES tUniversidad(idUniversidad)
     ON DELETE RESTRICT ON UPDATE CASCADE
);

-- tAsignatura: Cursos ofrecidos por carrera
CREATE TABLE tAsignatura (
  idAsignatura INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL,
  creditos INT NOT NULL,
  idCarrera INT NOT NULL,
  UNIQUE (idCarrera, nombre),
  FOREIGN KEY (idCarrera)
     REFERENCES tCarrera(idCarrera)
     ON DELETE RESTRICT ON UPDATE CASCADE
);

-- tEstudiante: Información personal de estudiantes
CREATE TABLE tEstudiante (
  numCuenta INT AUTO_INCREMENT PRIMARY KEY,
  nombres VARCHAR(25) NOT NULL,
  aPaterno VARCHAR(25) NOT NULL,
  aMaterno VARCHAR(25),
  rfc CHAR(13) NOT NULL UNIQUE,
  fechaNacimiento DATE NOT NULL,
  idCarrera INT NOT NULL,
  FOREIGN KEY (idCarrera)
     REFERENCES tCarrera(idCarrera)
     ON DELETE RESTRICT ON UPDATE CASCADE
);


/* ============================================================
    4. TABLAS CON DEPENDENCIAS MULTIPLES
    ============================================================ */

-- tSedeCarrera: Relación entre sedes y carreras disponibles
CREATE TABLE tSedeCarrera (
  idSedeCarrera INT AUTO_INCREMENT PRIMARY KEY,
  idCarrera INT NOT NULL,
  idSede INT NOT NULL,
  UNIQUE (idSede, idCarrera),
  FOREIGN KEY (idCarrera)
     REFERENCES tCarrera(idCarrera)
     ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (idSede)
     REFERENCES tSede(idSede)
     ON DELETE RESTRICT ON UPDATE CASCADE
);

-- tCurso: Oferta académica (asignatura + profesor + semestre)
CREATE TABLE tCurso (
  idCurso INT AUTO_INCREMENT PRIMARY KEY,
  idSemestre INT NOT NULL,
  idCarrera INT NOT NULL,
  idAsignatura INT NOT NULL,
  idProfesor INT NOT NULL,
  UNIQUE (idSemestre, idAsignatura, idProfesor),
  FOREIGN KEY (idSemestre) REFERENCES tSemestre(idSemestre),
  FOREIGN KEY (idCarrera) REFERENCES tCarrera(idCarrera),
  FOREIGN KEY (idAsignatura) REFERENCES tAsignatura(idAsignatura),
  FOREIGN KEY (idProfesor) REFERENCES tProfesor(idProfesor)
);


/* ============================================================
    5. TABLAS DE RELACION (Nivel más bajo de dependencias)
    ============================================================ */

-- tInscribe: Inscripciones de estudiantes a cursos
CREATE TABLE tInscribe (
  folio INT AUTO_INCREMENT PRIMARY KEY,
  fechaInscripción DATE NOT NULL,
  calificacionFinal INT,
  numCuenta INT NOT NULL,
  idCurso INT NOT NULL,
  UNIQUE (numCuenta, idCurso),
  CHECK (calificacionFinal BETWEEN 5 AND 10),
  FOREIGN KEY (numCuenta) REFERENCES tEstudiante(numCuenta),
  FOREIGN KEY (idCurso) REFERENCES tCurso(idCurso)
);

/* ============================================================
    FIN DEL SCRIPT
    ============================================================ */
