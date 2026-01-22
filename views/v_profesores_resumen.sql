DROP VIEW IF EXISTS v_profesores_resumen;

CREATE VIEW v_profesores_resumen AS
SELECT
  p.idProfesor,
  CONCAT(p.nombres, ' ', p.aPaterno, IFNULL(CONCAT(' ', p.aMaterno), '')) AS nombreCompleto,
  p.areaEspecializacion,
  COUNT(DISTINCT cu.idCurso) AS cursosQueImparte,
  COUNT(DISTINCT cu.idAsignatura) AS materiasDistintasQueImparte,
FROM tProfesor p
LEFT JOIN tCurso cu
  ON cu.idProfesor = p.idProfesor
LEFT JOIN tSedeCarrera sc
  ON sc.idCarrera = cu.idCarrera
GROUP BY
  p.idProfesor, nombreCompleto, p.areaEspecializacion;

SELECT * FROM v_profesores_resumen;