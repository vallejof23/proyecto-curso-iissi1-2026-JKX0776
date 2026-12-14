-- =========================================================================
-- TRIGGER 1: validar_partido (BEFORE INSERT ON Partidos)
-- =========================================================================

-- [1.1 NEGATIVO] Jornada <= 0 -> Debe fallar ('La jornada es obligatoria y debe ser mayor que 0.')
INSERT INTO Partidos (categoria, competicion, genero, jornada, lugar, fecha, equipoLocal, equipoVisitante, suspendido, precio)
VALUES ('Senior', 'A', 'Masculino', 0, 'Pabellón Test 1', DATE_ADD(NOW(), INTERVAL 20 DAY), 'CB Local', 'CB Visitante', FALSE, 40.00);

-- [1.2 NEGATIVO] Lugar o equipo vacío -> Debe fallar ('El lugar, el equipo local y el equipo visitante son obligatorios.')
INSERT INTO Partidos (categoria, competicion, genero, jornada, lugar, fecha, equipoLocal, equipoVisitante, suspendido, precio)
VALUES ('Senior', 'A', 'Masculino', 20, '   ', DATE_ADD(NOW(), INTERVAL 20 DAY), 'CB Local', 'CB Visitante', FALSE, 40.00);

-- [1.3 NEGATIVO] Mismo equipo local y visitante -> Debe fallar ('El equipo local y el equipo visitante no pueden ser el mismo.')
INSERT INTO Partidos (categoria, competicion, genero, jornada, lugar, fecha, equipoLocal, equipoVisitante, suspendido, precio)
VALUES ('Senior', 'A', 'Masculino', 20, 'Pabellón Test 1', DATE_ADD(NOW(), INTERVAL 20 DAY), 'CB Unicaja', '  cb unicaja ', FALSE, 40.00);

-- [1.4 NEGATIVO] Precio negativo -> Debe fallar ('El precio del partido no puede ser negativo.')
INSERT INTO Partidos (categoria, competicion, genero, jornada, lugar, fecha, equipoLocal, equipoVisitante, suspendido, precio)
VALUES ('Senior', 'A', 'Masculino', 20, 'Pabellón Test 1', DATE_ADD(NOW(), INTERVAL 20 DAY), 'CB Local', 'CB Visitante', FALSE, -15.00);

-- [1.5 NEGATIVO] Solapamiento en mismo lugar (< 120 min del Partido 14) -> Debe fallar
INSERT INTO Partidos (categoria, competicion, genero, jornada, lugar, fecha, equipoLocal, equipoVisitante, suspendido, precio)
VALUES ('Junior', 'B', 'Femenino', 20, 'Pabellón Martín Carpena', DATE_ADD(@fecha_p14, INTERVAL 60 MINUTE), 'CB Local', 'CB Visitante', FALSE, 35.00);

-- [1.6 POSITIVO] Mismo lugar justo 120 minutos después del Partido 14 -> Debe funcionar
INSERT INTO Partidos (categoria, competicion, genero, jornada, lugar, fecha, equipoLocal, equipoVisitante, suspendido, precio)
VALUES ('Junior', 'B', 'Femenino', 20, 'Pabellón Martín Carpena', DATE_ADD(@fecha_p14, INTERVAL 120 MINUTE), 'CB Local', 'CB Visitante', FALSE, 35.00);


-- =========================================================================
-- TRIGGER 2: validar_asignacion (BEFORE INSERT ON Asignaciones)
-- =========================================================================

-- [2.1 NEGATIVO] Árbitro de baja (árbitro 11) -> Debe fallar ('No se puede designar a un árbitro que está de baja.')
INSERT INTO Asignaciones (cargo, observaciones, arbitroId, partidoId)
VALUES ('Principal', NULL, 11, 18);

-- [2.2 NEGATIVO] Cargo Principal ya cubierto en Partido 16 -> Debe fallar ('Ese cargo ya está cubierto en este partido.')
INSERT INTO Asignaciones (cargo, observaciones, arbitroId, partidoId)
VALUES ('Principal', NULL, 5, 16);

-- [2.3 NEGATIVO] Más de 3 oficiales de Mesa en Partido 18 -> Los 3 primeros funcionan, el 4º debe fallar
INSERT INTO Asignaciones (cargo, observaciones, arbitroId, partidoId) VALUES ('Mesa', NULL, 1, 18);
INSERT INTO Asignaciones (cargo, observaciones, arbitroId, partidoId) VALUES ('Mesa', NULL, 2, 18);
INSERT INTO Asignaciones (cargo, observaciones, arbitroId, partidoId) VALUES ('Mesa', NULL, 9, 18);
-- Este 4º oficial de mesa debe fallar ('No se pueden asignar más de 3 oficiales de mesa en un mismo partido.'):
INSERT INTO Asignaciones (cargo, observaciones, arbitroId, partidoId) VALUES ('Mesa', NULL, 8, 18);

-- [2.4 NEGATIVO] Solapamiento de árbitro (< 150 min) -> Creamos partido en otro pabellón a +120 min del Partido 14 (donde arbitra el 1)
INSERT INTO Partidos (categoria, competicion, genero, jornada, lugar, fecha, equipoLocal, equipoVisitante, suspendido, precio)
VALUES ('Senior', 'A', 'Masculino', 21, 'Pabellón Prueba Solape', DATE_ADD(@fecha_p14, INTERVAL 120 MINUTE), 'CB Norte', 'CB Sur', FALSE, 40.00);
SET @partido_solape = LAST_INSERT_ID();
-- Asignar árbitro 1 debe fallar ('El árbitro tiene otro partido que se solapa (2h de partido + 30 min de desplazamiento).'):
INSERT INTO Asignaciones (cargo, observaciones, arbitroId, partidoId)
VALUES ('Principal', NULL, 1, @partido_solape);

-- [2.5 NEGATIVO] Sin disponibilidad registrada (árbitro 3 no está disponible en +4 días, fecha del Partido 16) -> Debe fallar
INSERT INTO Asignaciones (cargo, observaciones, arbitroId, partidoId)
VALUES ('Mesa', NULL, 3, 16);

-- [2.6 POSITIVO] Árbitro activo (5), disponible, sin solapamientos y cargo libre (Mesa en Partido 16) -> Debe funcionar
INSERT INTO Asignaciones (cargo, observaciones, arbitroId, partidoId)
VALUES ('Mesa', 'Asignación de prueba válida', 5, 16);


-- =========================================================================
-- TRIGGER 3: eliminar_asignacion_finalizada (BEFORE DELETE ON Asignaciones)
-- =========================================================================

-- [3.1 NEGATIVO] Borrar asignación de un partido con resultado (Partido 1) -> Debe fallar
DELETE FROM Asignaciones
WHERE partidoId = 1 AND arbitroId = 3;

-- [3.2 POSITIVO] Borrar asignación de un partido sin resultado (la creada en 2.6 en Partido 16) -> Debe funcionar
DELETE FROM Asignaciones
WHERE partidoId = 16 AND arbitroId = 5;


-- =========================================================================
-- TRIGGER 4: validar_incidencia (BEFORE INSERT ON Incidencias)
-- =========================================================================

-- [4.1 NEGATIVO] Informe vacío en Partido 3 (disputado, sin incidencia, árbitro 1 designado) -> Debe fallar
INSERT INTO Incidencias (informe, partidoId, arbitroId)
VALUES ('    ', 3, 1);

-- [4.2 NEGATIVO] Segunda incidencia en Partido 1 (ya tiene una) -> Debe fallar
INSERT INTO Incidencias (informe, partidoId, arbitroId)
VALUES ('Intento de segunda incidencia.', 1, 3);

-- [4.3 NEGATIVO] Partido no comenzado (Partido 14, futuro, árbitro 1 designado) -> Debe fallar
INSERT INTO Incidencias (informe, partidoId, arbitroId)
VALUES ('Incidencia antes del inicio.', 14, 1);

-- [4.4 NEGATIVO] Árbitro no designado (árbitro 5 en Partido 3) -> Debe fallar
INSERT INTO Incidencias (informe, partidoId, arbitroId)
VALUES ('Informe de un árbitro que no estaba en el partido.', 3, 5);

-- [4.5 POSITIVO] Incidencia válida (Partido 3, ya jugado, sin incidencia, árbitro 1 designado) -> Debe funcionar
INSERT INTO Incidencias (informe, partidoId, arbitroId)
VALUES ('Fallo puntual en el marcador electrónico durante el segundo cuarto.', 3, 1);


-- =========================================================================
-- TRIGGER 5: validar_baja_arbitro (BEFORE UPDATE ON Usuarios)
-- =========================================================================

-- [5.1 NEGATIVO] Dar de baja al usuario 4 (Árbitro 1, con partidos futuros no suspendidos) -> Debe fallar
UPDATE Usuarios
SET activo = FALSE
WHERE id = 4;

-- [5.2 POSITIVO] Dar de baja al usuario 13 (Árbitro 10, sin partidos futuros) -> Debe funcionar
UPDATE Usuarios
SET activo = FALSE
WHERE id = 13;


-- =========================================================================
-- TRIGGER 6: validar_disponibilidad (BEFORE INSERT ON Disponibilidades)
-- =========================================================================

-- [6.1 NEGATIVO] Fin anterior o igual al inicio -> Debe fallar ('La hora de fin debe ser posterior a la de inicio.')
INSERT INTO Disponibilidades (inicio, fin, observaciones, arbitroId)
VALUES (DATE_ADD(NOW(), INTERVAL 40 DAY), DATE_ADD(NOW(), INTERVAL 39 DAY), 'Rango invertido', 3);

-- [6.2 NEGATIVO] Solapamiento con otra franja del árbitro 3 (+10d a +25d) -> Debe fallar
INSERT INTO Disponibilidades (inicio, fin, observaciones, arbitroId)
VALUES (DATE_ADD(NOW(), INTERVAL 12 DAY), DATE_ADD(NOW(), INTERVAL 15 DAY), 'Solapada', 3);

-- [6.3 POSITIVO] Franja válida sin solapamientos para el árbitro 3 (+30d a +35d) -> Debe funcionar
INSERT INTO Disponibilidades (inicio, fin, observaciones, arbitroId)
VALUES (DATE_ADD(NOW(), INTERVAL 30 DAY), DATE_ADD(NOW(), INTERVAL 35 DAY), 'Disponible mes siguiente', 3);


-- =========================================================================
-- TRIGGER 7: validar_resultado (BEFORE INSERT ON Resultados)
-- =========================================================================

-- [7.1 NEGATIVO] Resultado en partido suspendido (Partido 6) -> Debe fallar
INSERT INTO Resultados (puntosLocal, puntosVisitante, partidoId)
VALUES (70, 65, 6);

-- [7.2 NEGATIVO] Resultado en partido futuro no comenzado (Partido 14) -> Debe fallar
INSERT INTO Resultados (puntosLocal, puntosVisitante, partidoId)
VALUES (70, 65, 14);

-- [7.3 POSITIVO] Resultado válido en partido pasado, no suspendido y pendiente (Partido 9) -> Debe funcionar
INSERT INTO Resultados (puntosLocal, puntosVisitante, partidoId)
VALUES (72, 68, 9);


-- =========================================================================
-- TRIGGER 8: actualizacion_partido (BEFORE UPDATE ON Partidos)
-- =========================================================================

-- [8.1 NEGATIVO] Cambiar el precio de un partido con resultado (Partido 1) -> Debe fallar
UPDATE Partidos
SET precio = 60.00
WHERE id = 1;

-- [8.2 NEGATIVO] Suspender un partido que ya tiene resultado (Partido 1) -> Debe fallar
UPDATE Partidos
SET suspendido = TRUE
WHERE id = 1;

-- [8.3 POSITIVO] Cambiar precio y suspender un partido sin resultado (Partido 18) -> Debe funcionar
UPDATE Partidos
SET precio = 50.00, suspendido = TRUE
WHERE id = 18;


-- =========================================================================
-- TRIGGER 9: validar_disyuncion_admin (BEFORE INSERT ON Administradores)
-- =========================================================================

-- [9.1 NEGATIVO] Registrar como administrador al usuario 4 (ya es árbitro) -> Debe fallar
INSERT INTO Administradores (rol, usuarioId)
VALUES ('Administrador Duplicado', 4);

-- [9.2 POSITIVO] Crear un usuario nuevo y registrarlo como administrador -> Debe funcionar
INSERT INTO Usuarios (email, contraseña, activo)
VALUES ('nuevo.admin@comite.es', '12345678', TRUE);
INSERT INTO Administradores (rol, usuarioId)
VALUES ('Auxiliar de Comité', LAST_INSERT_ID());


-- =========================================================================
-- TRIGGER 10: validar_disyuncion_arbitro (BEFORE INSERT ON Arbitros)
-- =========================================================================

-- [10.1 NEGATIVO] Registrar como árbitro al usuario 1 (ya es administrador) -> Debe fallar
INSERT INTO Arbitros (nombreCompleto, dni, ciudad, telefono, usuarioId)
VALUES ('Admin Intento Arbitro', '12345678Z', 'Málaga', 699999990, 1);

-- [10.2 POSITIVO] Crear un usuario nuevo y registrarlo como árbitro -> Debe funcionar
INSERT INTO Usuarios (email, contraseña, activo)
VALUES ('nuevo.arbitro@comite.es', '12345678', TRUE);
INSERT INTO Arbitros (nombreCompleto, dni, ciudad, telefono, usuarioId)
VALUES ('Álvaro Prueba Ruiz', '12345678Z', 'Sevilla', 699999991, LAST_INSERT_ID());
