DROP VIEW IF EXISTS v_alumnos_promedio_menor_7;

CREATE VIEW v_alumnos_promedio_menor_7 AS
SELECT
  e.numCuenta,
  CONCAT(e.nombres, ' ', e.aPaterno, IFNULL(CONCAT(' ', e.aMaterno), '')) AS nombreCompleto,
  c.nombre AS carrera,
  ROUND(AVG(i.calificacionFinal), 2) AS promedioGeneral
FROM tEstudiante e
JOIN tCarrera c
  ON c.idCarrera = e.idCarrera
JOIN tInscribe i
  ON i.numCuenta = e.numCuenta
WHERE i.calificacionFinal IS NOT NULL
GROUP BY e.numCuenta, nombreCompleto, c.nombre
HAVING AVG(i.calificacionFinal) < 7;

SELECT * FROM v_alumnos_promedio_menor_7;