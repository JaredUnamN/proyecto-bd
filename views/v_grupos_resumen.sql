DROP VIEW IF EXISTS v_grupos_resumen;

CREATE VIEW v_grupos_resumen AS
SELECT
  cu.idCurso,
  se.nombre AS semestre,
  ca.nombre AS carrera,
  a.nombre AS asignatura,
  CONCAT(p.nombres, ' ', p.aPaterno, IFNULL(CONCAT(' ', p.aMaterno), '')) AS profesor,
  COUNT(i.folio) AS alumnosEnGrupo,
  SUM(CASE WHEN i.calificacionFinal IS NOT NULL AND i.calificacionFinal >= 6 THEN 1 ELSE 0 END) AS aprobados,
  SUM(CASE WHEN i.calificacionFinal IS NOT NULL AND i.calificacionFinal < 6 THEN 1 ELSE 0 END) AS reprobados
FROM tCurso cu
JOIN tSemestre se
  ON se.idSemestre = cu.idSemestre
JOIN tCarrera ca
  ON ca.idCarrera = cu.idCarrera
JOIN tAsignatura a
  ON a.idAsignatura = cu.idAsignatura
JOIN tProfesor p
  ON p.idProfesor = cu.idProfesor
LEFT JOIN tInscribe i
  ON i.idCurso = cu.idCurso
GROUP BY
  cu.idCurso, se.nombre, ca.nombre, a.nombre, profesor;

SELECT * FROM v_grupos_resumen;