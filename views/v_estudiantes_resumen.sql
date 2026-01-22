DROP VIEW IF EXISTS v_estudiantes_resumen;



CREATE VIEW v_estudiantes_resumen AS
SELECT
  e.numCuenta,
  CONCAT(e.nombres, ' ', e.aPaterno, IFNULL(CONCAT(' ', e.aMaterno), '')) AS nombreCompleto,
  c.nombre AS carrera,
  COUNT(i.folio) AS materiasInscritas,
  ROUND(AVG(i.calificacionFinal), 2) AS promedioGeneral
FROM tEstudiante e
JOIN tCarrera c
  ON c.idCarrera = e.idCarrera
LEFT JOIN tSedeCarrera sc
  ON sc.idCarrera = c.idCarrera
LEFT JOIN tInscribe i
  ON i.numCuenta = e.numCuenta
GROUP BY
  e.numCuenta, nombreCompleto, c.nombre;


SELECT * FROM v_estudiantes_resumen;