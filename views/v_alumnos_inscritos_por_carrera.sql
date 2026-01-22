DROP VIEW IF EXISTS v_alumnos_inscritos_por_carrera;

CREATE VIEW v_alumnos_inscritos_por_carrera AS
SELECT
  c.idCarrera,
  c.nombre AS carrera,
  COUNT(DISTINCT i.numCuenta) AS alumnosInscritos
FROM tCarrera c
LEFT JOIN tEstudiante e
  ON e.idCarrera = c.idCarrera
LEFT JOIN tInscribe i
  ON i.numCuenta = e.numCuenta
GROUP BY c.idCarrera, c.nombre;

SELECT * FROM v_alumnos_inscritos_por_carrera;