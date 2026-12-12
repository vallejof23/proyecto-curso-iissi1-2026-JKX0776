-- =========================================================================
-- BLOQUE 1: PARTIDOS Y DESIGNACIONES
-- =========================================================================
-- 1. Muestra los arbitros activos disponibles la proxima semana, su rango de disponibilidad y su proxima indisponibilidad si tiene
SELECT 
    a.id,
    a.nombreCompleto,
    a.ciudad,
    a.telefono,
    u.email,
    DATE(NOW()) AS disponibleDesde,
    DATE(DATE_ADD(NOW(), INTERVAL 7 DAY)) AS disponibleHasta
FROM Arbitros a
JOIN Usuarios u ON a.usuarioId = u.id
LEFT JOIN Disponibilidades d 
    ON d.arbitroId = a.id 
   AND d.inicio >= DATE_ADD(NOW(), INTERVAL 7 DAY)
WHERE u.activo = TRUE
  AND NOT EXISTS (
      SELECT 1
      FROM Disponibilidades d2
      WHERE d2.arbitroId = a.id
        AND d2.inicio < DATE_ADD(NOW(), INTERVAL 7 DAY)
        AND d2.fin > NOW()
  )
GROUP BY a.id, a.nombreCompleto, a.ciudad, a.telefono, u.email
ORDER BY a.nombreCompleto ASC;


-- 2. Muestra los partidos no suspendidos a los que les falta algun cargo obligatorio (Principal, Auxiliar o Mesa)
SELECT 
    p.id,
    p.fecha,
    p.lugar,
    p.categoria,
    p.equipoLocal,
    p.equipoVisitante,
    COUNT(a.id) AS arbitrosAsignados,
    SUM(a.cargo = 'Principal') AS tienePrincipal,
    SUM(a.cargo = 'Auxiliar') AS tieneAuxiliar,
    SUM(a.cargo = 'Mesa') AS totalMesas
FROM Partidos p
LEFT JOIN Asignaciones a ON p.id = a.partidoId
WHERE p.suspendido = FALSE
GROUP BY p.id, p.fecha, p.lugar, p.categoria, p.equipoLocal, p.equipoVisitante
HAVING COUNT(DISTINCT a.cargo) < 3
ORDER BY p.fecha ASC;


-- 3. Muestra los partidos ya disputados y no suspendidos que siguen sin resultado, del mas antiguo al mas reciente
SELECT 
    p.id,
    p.fecha,
    p.categoria,
    p.lugar,
    p.equipoLocal,
    p.equipoVisitante,
    ar.nombreCompleto AS arbitroPrincipal,
    ar.telefono,
    u.email
FROM Partidos p
LEFT JOIN Resultados r ON p.id = r.partidoId
LEFT JOIN Asignaciones a ON p.id = a.partidoId AND a.cargo = 'Principal'
LEFT JOIN Arbitros ar ON a.arbitroId = ar.id
LEFT JOIN Usuarios u ON ar.usuarioId = u.id
WHERE p.suspendido = FALSE
  AND p.fecha < NOW()
  AND r.id IS NULL
ORDER BY p.fecha ASC;


-- 4. Muestra el historial de partidos suspendidos ordenados del mas antiguo al mas reciente junto con sus arbitros asignados
SELECT 
    p.id,
    p.jornada,
    p.fecha,
    p.categoria,
    p.competicion,
    p.lugar,
    p.equipoLocal,
    p.equipoVisitante,
    GROUP_CONCAT(CONCAT(ar.nombreCompleto, ' (', a.cargo, ')') SEPARATOR ', ') AS arbitrosAsignados
FROM Partidos p
LEFT JOIN Asignaciones a ON p.id = a.partidoId
LEFT JOIN Arbitros ar ON a.arbitroId = ar.id
WHERE p.suspendido = TRUE
GROUP BY p.id, p.jornada, p.fecha, p.categoria, p.competicion, p.lugar, p.equipoLocal, p.equipoVisitante
ORDER BY p.fecha ASC;


-- 5. Muestra el historial completo de partidos jugados y programados de un club concreto (como local o visitante)
SELECT 
    p.id,
    p.jornada,
    p.fecha,
    p.categoria,
    p.competicion,
    p.lugar,
    p.equipoLocal,
    p.equipoVisitante,
    r.puntosLocal,
    r.puntosVisitante,
    IF(p.suspendido = TRUE, 'Suspendido',
        IF(r.id IS NOT NULL, 'Finalizado',
            IF(p.fecha < NOW(), 'Pendiente de resultado', 'Programado')
        )
    ) AS estado
FROM Partidos p
LEFT JOIN Resultados r ON p.id = r.partidoId
WHERE p.equipoLocal = 'CB Unicaja' OR p.equipoVisitante = 'CB Unicaja'
ORDER BY p.fecha DESC;



-- =========================================================================
-- BLOQUE 2: PLANTILLA ARBITRAL Y ACTIVIDAD
-- =========================================================================
-- 6. Muestra los arbitros con mas partidos no suspendidos entre la ultima y la proxima semana ordenados de mayor a menor
SELECT 
    ar.id,
    ar.nombreCompleto,
    COUNT(p.id) AS totalPartidos,
    SUM(p.fecha < NOW()) AS ultimaSemana,
    SUM(p.fecha >= NOW()) AS proximaSemana
FROM Arbitros ar
JOIN Asignaciones a ON ar.id = a.arbitroId
JOIN Partidos p ON a.partidoId = p.id
WHERE p.suspendido = FALSE
  AND p.fecha BETWEEN DATE_SUB(NOW(), INTERVAL 7 DAY) AND DATE_ADD(NOW(), INTERVAL 7 DAY)
GROUP BY ar.id, ar.nombreCompleto
ORDER BY totalPartidos DESC, ar.nombreCompleto ASC;


-- 7. Muestra el desglose de partidos no suspendidos de cada arbitro separado por rol
SELECT 
    ar.id,
    ar.nombreCompleto,
    COUNT(p.id) AS totalPartidos,
    SUM(p.id IS NOT NULL AND a.cargo = 'Principal') AS comoPrincipal,
    SUM(p.id IS NOT NULL AND a.cargo = 'Auxiliar') AS comoAuxiliar,
    SUM(p.id IS NOT NULL AND a.cargo = 'Mesa') AS comoMesa
FROM Arbitros ar
LEFT JOIN Asignaciones a ON ar.id = a.arbitroId
LEFT JOIN Partidos p ON a.partidoId = p.id AND p.suspendido = FALSE
GROUP BY ar.id, ar.nombreCompleto
ORDER BY totalPartidos DESC, ar.nombreCompleto ASC;


-- 8. Muestra el registro de arbitros dados de baja junto con sus datos de contacto y su historico de partidos
SELECT 
    ar.id,
    ar.nombreCompleto,
    ar.dni,
    ar.ciudad,
    ar.telefono,
    u.email,
    COUNT(p.id) AS partidosArbitrados,
    n.saldo AS saldoAcumulado
FROM Arbitros ar
JOIN Usuarios u ON ar.usuarioId = u.id
LEFT JOIN Nominas n ON ar.id = n.arbitroId
LEFT JOIN Asignaciones a ON ar.id = a.arbitroId
LEFT JOIN Partidos p ON a.partidoId = p.id AND p.suspendido = FALSE
WHERE u.activo = FALSE
GROUP BY ar.id, ar.nombreCompleto, ar.dni, ar.ciudad, ar.telefono, u.email, n.saldo
ORDER BY ar.nombreCompleto ASC;


-- 9. Muestra las parejas arbitrales (Principal y Auxiliar) que mas veces han coincidido en partidos disputados sin incidencias
SELECT 
    ar1.nombreCompleto AS arbitro1,
    ar2.nombreCompleto AS arbitro2,
    COUNT(p.id) AS partidosJuntosSinIncidencias
FROM Asignaciones a1
JOIN Asignaciones a2 ON a1.partidoId = a2.partidoId AND a1.arbitroId < a2.arbitroId
JOIN Partidos p ON a1.partidoId = p.id
JOIN Arbitros ar1 ON a1.arbitroId = ar1.id
JOIN Arbitros ar2 ON a2.arbitroId = ar2.id
LEFT JOIN Incidencias i ON p.id = i.partidoId
WHERE p.suspendido = FALSE
  AND p.fecha < NOW()
  AND a1.cargo IN ('Principal', 'Auxiliar')
  AND a2.cargo IN ('Principal', 'Auxiliar')
  AND i.id IS NULL
GROUP BY ar1.id, ar1.nombreCompleto, ar2.id, ar2.nombreCompleto
ORDER BY partidosJuntosSinIncidencias DESC, ar1.nombreCompleto ASC;


-- 10. Muestra la distribucion geografica de los arbitros agrupados por ciudad, indicando cuantos estan activos y dados de baja
SELECT 
    a.ciudad,
    COUNT(a.id) AS totalArbitros,
    SUM(u.activo = TRUE) AS activos,
    SUM(u.activo = FALSE) AS deBaja
FROM Arbitros a
JOIN Usuarios u ON a.usuarioId = u.id
GROUP BY a.ciudad
ORDER BY activos DESC, totalArbitros DESC, a.ciudad ASC;


-- 11. Muestra los arbitros que han participado en partidos ya disputados de las 5 categorias
SELECT 
    ar.id,
    ar.nombreCompleto,
    COUNT(DISTINCT p.categoria) AS categoriasPitadas,
    COUNT(p.id) AS totalPartidosDisputados
FROM Arbitros ar
JOIN Asignaciones a ON ar.id = a.arbitroId
JOIN Partidos p ON a.partidoId = p.id
WHERE p.suspendido = FALSE
  AND p.fecha < NOW()
GROUP BY ar.id, ar.nombreCompleto
HAVING COUNT(DISTINCT p.categoria) = 5
ORDER BY totalPartidosDisputados DESC, ar.nombreCompleto ASC;


-- 12. Muestra el desglose de partidos disputados de cada arbitro por categoria
SELECT 
    ar.id,
    ar.nombreCompleto,
    COUNT(p.id) AS totalDisputados,
    SUM(p.id IS NOT NULL AND p.categoria = 'Senior') AS senior,
    SUM(p.id IS NOT NULL AND p.categoria = 'Junior') AS junior,
    SUM(p.id IS NOT NULL AND p.categoria = 'Cadete') AS cadete,
    SUM(p.id IS NOT NULL AND p.categoria = 'Infantil') AS infantil,
    SUM(p.id IS NOT NULL AND p.categoria = 'Mini') AS mini
FROM Arbitros ar
LEFT JOIN Asignaciones a ON ar.id = a.arbitroId
LEFT JOIN Partidos p ON a.partidoId = p.id AND p.suspendido = FALSE AND p.fecha < NOW()
GROUP BY ar.id, ar.nombreCompleto
ORDER BY totalDisputados DESC, ar.nombreCompleto ASC;


-- 13. Muestra los arbitros activos que llevan mas de un mes sin arbitrar ningun partido (o que nunca han arbitrado)
SELECT 
    ar.id,
    ar.nombreCompleto,
    ar.ciudad,
    ar.telefono,
    u.email,
    COUNT(p.id) AS totalPartidosDisputados,
    MAX(p.fecha) AS ultimoPartido,
    DATEDIFF(NOW(), MAX(p.fecha)) AS diasSinPitar
FROM Arbitros ar
JOIN Usuarios u ON ar.usuarioId = u.id
LEFT JOIN Asignaciones a ON ar.id = a.arbitroId
LEFT JOIN Partidos p ON a.partidoId = p.id AND p.suspendido = FALSE AND p.fecha < NOW()
WHERE u.activo = TRUE
GROUP BY ar.id, ar.nombreCompleto, ar.ciudad, ar.telefono, u.email
HAVING MAX(p.fecha) IS NULL OR MAX(p.fecha) < DATE_SUB(NOW(), INTERVAL 1 MONTH)
ORDER BY ultimoPartido ASC, ar.nombreCompleto ASC;



-- =========================================================================
-- BLOQUE 3: INCIDENCIAS
-- =========================================================================
-- 14. Muestra todas las incidencias registradas ordenadas de la mas reciente a la mas antigua junto con los datos del partido
SELECT 
    i.*,
    p.jornada,
    p.fecha AS fechaPartido,
    p.categoria,
    p.competicion,
    p.lugar,
    p.equipoLocal,
    p.equipoVisitante,
    ar.nombreCompleto AS arbitroPrincipal
FROM Incidencias i
JOIN Partidos p ON i.partidoId = p.id
LEFT JOIN Asignaciones a ON p.id = a.partidoId AND a.cargo = 'Principal'
LEFT JOIN Arbitros ar ON a.arbitroId = ar.id
ORDER BY p.fecha DESC, i.id DESC;


-- 15. Muestra el resumen de incidencias por categoria, comparando partidos disputados, partidos con incidencias y total de incidencias
SELECT 
    p.categoria,
    COUNT(DISTINCT p.id) AS partidosDisputados,
    COUNT(DISTINCT i.partidoId) AS partidosConIncidencias,
    COUNT(i.id) AS totalIncidencias,
    ROUND((COUNT(DISTINCT i.partidoId) / COUNT(DISTINCT p.id)) * 100, 2) AS porcentajePartidosAfectados
FROM Partidos p
LEFT JOIN Incidencias i ON p.id = i.partidoId
WHERE p.suspendido = FALSE AND p.fecha < NOW()
GROUP BY p.categoria
ORDER BY totalIncidencias DESC, porcentajePartidosAfectados DESC, p.categoria ASC;




-- 16. Arbitros con más incidencias
SELECT 
    ar.id,
    ar.nombreCompleto,
    COUNT(DISTINCT i.partidoId) AS partidosConIncidencias,
    COUNT(i.id) AS totalIncidencias,
    SUM(i.id IS NOT NULL AND a.cargo = 'Principal') AS incidenciasComoPrincipal
FROM Arbitros ar
LEFT JOIN Asignaciones a ON ar.id = a.arbitroId
LEFT JOIN Incidencias i ON a.partidoId = i.partidoId
GROUP BY ar.id, ar.nombreCompleto
ORDER BY totalIncidencias DESC, partidosConIncidencias DESC, ar.nombreCompleto ASC;



-- =========================================================================
-- BLOQUE 4: NOMINAS Y PEDIDOS
-- =========================================================================
-- 17. Muestra el saldo acumulado en nomina de cada arbitro junto con sus partidos disputados y la media cobrada por partido
SELECT 
    ar.id,
    ar.nombreCompleto,
    n.saldo AS saldoActual,
    COUNT(p.id) AS partidosDisputados,
    IF(COUNT(p.id) > 0, ROUND(n.saldo / COUNT(p.id), 2), 0) AS mediaPorPartido
FROM Arbitros ar
JOIN Usuarios u ON ar.usuarioId = u.id
LEFT JOIN Nominas n ON ar.id = n.arbitroId
LEFT JOIN Asignaciones a ON ar.id = a.arbitroId
LEFT JOIN Partidos p 
    ON a.partidoId = p.id 
   AND p.suspendido = FALSE 
   AND p.fecha < NOW()
GROUP BY ar.id, ar.nombreCompleto, u.activo, n.saldo
ORDER BY n.saldo DESC, ar.nombreCompleto ASC;


-- 18. Muestra todos los pedidos registrados ordenados del mas reciente al mas antiguo junto con los datos del arbitro y su saldo en nomina
SELECT 
    pe.*,
    ar.nombreCompleto,
    ar.ciudad,
    ar.telefono,
    u.email
FROM Pedidos pe
JOIN Arbitros ar ON pe.arbitroId = ar.id
JOIN Usuarios u ON ar.usuarioId = u.id
LEFT JOIN Nominas n ON ar.id = n.arbitroId
ORDER BY pe.id DESC;


-- 19. Muestra el resumen economico de nominas agrupado por estado del arbitro (activos y dados de baja)
SELECT 
    IF(u.activo = TRUE, 'Activo', 'De baja') AS estado,
    COUNT(ar.id) AS totalArbitros,
    SUM(n.saldo IS NOT NULL AND n.saldo > 0) AS arbitrosConSaldo,
    SUM(n.saldo) AS saldoTotalAcumulado,
    ROUND(AVG(n.saldo), 2) AS saldoMedio,
    MIN(n.saldo) AS saldoMinimo,
    MAX(n.saldo) AS saldoMaximo
FROM Arbitros ar
JOIN Usuarios u ON ar.usuarioId = u.id
LEFT JOIN Nominas n ON ar.id = n.arbitroId
GROUP BY u.activo
ORDER BY u.activo DESC;


-- 20. Pedidos pendientes de gestión
SELECT 
    pe.*,
    ar.nombreCompleto,
    ar.ciudad,
    ar.telefono,
    u.email
FROM Pedidos pe
JOIN Arbitros ar ON pe.arbitroId = ar.id
JOIN Usuarios u ON ar.usuarioId = u.id
WHERE pe.resuelto = FALSE
ORDER BY pe.id ASC;
