DROP VIEW IF EXISTS v_profesores_mas_reprobados;

CREATE VIEW v_profesores_mas_reprobados AS
SELECT
  p.idProfesor,
  CONCAT(p.nombres, ' ', p.aPaterno, IFNULL(CONCAT(' ', p.aMaterno), '')) AS nombreCompleto,
  COUNT(*) AS alumnosReprobados
FROM tProfesor p
JOIN tCurso cu
  ON cu.idProfesor = p.idProfesor
JOIN tInscribe i
  ON i.idCurso = cu.idCurso
WHERE i.calificacionFinal IS NOT NULL
  AND i.calificacionFinal < 6
GROUP BY p.idProfesor, nombreCompleto
ORDER BY alumnosReprobados DESC;


SELECT * FROM v_profesores_mas_reprobados;