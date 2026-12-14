-- =========================================================================
-- 1. USUARIOS (3 administradores + 12 árbitros)
-- Nota: los usuarios 14 y 15 se dan de baja al final del script para que
-- el trigger validar_asignacion permita insertar primero su histórico
-- =========================================================================
INSERT INTO Usuarios (email, contraseña, activo) VALUES
('admin.general@comite.es', '12345678', TRUE),
('admin.designaciones@comite.es', '12345678', TRUE),
('admin.material@comite.es', '12345678', TRUE),
('carlos.mendoza@comite.es', '12345678', TRUE),
('laura.sanchez@comite.es', '12345678', TRUE),
('javier.morales@comite.es', '12345678', TRUE),
('elena.torres@comite.es', '12345678', TRUE),
('miguel.navarro@comite.es', '12345678', TRUE),
('sofia.herrera@comite.es', '12345678', TRUE),
('pablo.dominguez@comite.es', '12345678', TRUE),
('lucia.romero@comite.es', '12345678', TRUE),
('david.ortega@comite.es', '12345678', TRUE),
('marta.jimenez@comite.es', '12345678', TRUE),
('antonio.perez@comite.es', '12345678', TRUE),
('isabel.serrano@comite.es', '12345678', TRUE);

-- =========================================================================
-- 2. ADMINISTRADORES (IDs 1 al 3)
-- =========================================================================
INSERT INTO Administradores (rol, usuarioId) VALUES
('Coordinador General', 1),
('Responsable de Designaciones', 2),
('Encargado de Material', 3);

-- =========================================================================
-- 3. ARBITROS (IDs 1 al 12, todos con DNI válido módulo 23)
-- =========================================================================
INSERT INTO Arbitros (nombreCompleto, dni, ciudad, telefono, usuarioId) VALUES
('Carlos Mendoza Ruiz',    '23000001R', 'Málaga',   611111111, 4),
('Laura Sánchez Gómez',    '23000025W', 'Málaga',   611111112, 5),
('Javier Morales López',   '46000003A', 'Sevilla',  611111113, 6),
('Elena Torres Díaz',      '46000050G', 'Málaga',   611111114, 7),
('Miguel Ángel Navarro',   '69000005M', 'Granada',  611111115, 8),
('Sofía Herrera Castro',   '34500006Y', 'Córdoba',  611111116, 9),
('Pablo Domínguez Gil',    '57500007F', 'Málaga',   611111117, 10),
('Lucía Romero Vega',      '11500008P', 'Marbella', 611111118, 11),
('David Ortega Molina',    '80500009D', 'Sevilla',  611111119, 12),
('Marta Jiménez Pardo',    '25300010X', 'Granada',  611111120, 13),
('Antonio Pérez Ramos',    '48300011B', 'Córdoba',  611111121, 14),
('Isabel Serrano Cruz',    '71300012N', 'Málaga',   611111122, 15);

-- =========================================================================
-- 4. DISPONIBILIDADES (franjas en las que SÍ están disponibles)
-- Árbitros 1, 2, 5, 6, 8, 9 y 10 disponibles la próxima semana;
-- Árbitros 3, 4 y 7 sin disponibilidad en los próximos 7 días (vuelven después)
-- =========================================================================
INSERT INTO Disponibilidades (inicio, fin, observaciones, arbitroId) VALUES
(DATE_SUB(NOW(), INTERVAL 65 DAY), DATE_ADD(NOW(), INTERVAL 15 DAY),  'Disponibilidad temporada completa',        1),
(DATE_SUB(NOW(), INTERVAL 65 DAY), DATE_ADD(NOW(), INTERVAL 15 DAY),  'Disponibilidad total mañanas y tardes',    2),
(DATE_SUB(NOW(), INTERVAL 65 DAY), DATE_SUB(NOW(), INTERVAL 12 HOUR), 'Disponible hasta esta jornada',            3),
(DATE_ADD(NOW(), INTERVAL 10 DAY), DATE_ADD(NOW(), INTERVAL 25 DAY),  'Vuelta tras viaje de trabajo',           3),
(DATE_SUB(NOW(), INTERVAL 65 DAY), DATE_SUB(NOW(), INTERVAL 12 HOUR), 'Disponible antes de exámenes',             4),
(DATE_ADD(NOW(), INTERVAL 12 DAY), DATE_ADD(NOW(), INTERVAL 25 DAY),  'Disponible tras exámenes universitarios',  4),
(DATE_SUB(NOW(), INTERVAL 65 DAY), DATE_ADD(NOW(), INTERVAL 15 DAY),  'Disponibilidad fines de semana y tardes',  5),
(DATE_SUB(NOW(), INTERVAL 65 DAY), DATE_ADD(NOW(), INTERVAL 15 DAY),  'Disponibilidad completa',                  6),
(DATE_SUB(NOW(), INTERVAL 65 DAY), DATE_SUB(NOW(), INTERVAL 12 HOUR), 'Disponible hasta lesión leve',             7),
(DATE_ADD(NOW(), INTERVAL 14 DAY), DATE_ADD(NOW(), INTERVAL 28 DAY),  'Alta médica estimada',                     7),
(DATE_SUB(NOW(), INTERVAL 65 DAY), DATE_ADD(NOW(), INTERVAL 15 DAY),  'Disponibilidad completa',                  8),
(DATE_SUB(NOW(), INTERVAL 65 DAY), DATE_ADD(NOW(), INTERVAL 15 DAY),  'Disponibilidad completa',                  9),
(DATE_SUB(NOW(), INTERVAL 10 DAY), DATE_ADD(NOW(), INTERVAL 15 DAY),  'Disponible para primeras designaciones',  10),
(DATE_SUB(NOW(), INTERVAL 65 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY),  'Disponibilidad previa a la baja',         11),
(DATE_SUB(NOW(), INTERVAL 65 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY),  'Disponibilidad previa a la baja',         12);

-- =========================================================================
-- 5. NOMINAS (saldos exactos según los partidos finalizados con resultado)
-- =========================================================================
INSERT INTO Nominas (arbitroId, saldo) VALUES
(1,  225.00),
(2,  170.00),
(3,  115.00),
(4,  100.00),
(5,   25.00),
(6,   35.00),
(7,  115.00),
(8,   55.00),
(9,   65.00),
(10,   0.00),
(11,  75.00),
(12,  35.00);

-- =========================================================================
-- 6. PEDIDOS (3 resueltos y 5 pendientes)
-- =========================================================================
INSERT INTO Pedidos (producto, talla, unidades, comentario, arbitroId, resuelto, administradorId) VALUES
('Camiseta',   'L',  2, 'Urgente para jornada de copa',     1, TRUE,  3),
('Pantalones', 'M',  1, NULL,                               2, TRUE,  3),
('Silbato',    'Sin Talla',  3, 'Modelo clásico sin bola',          3, TRUE,  1),
('Chaqueta',   'XL', 1, 'Prefiero corte amplio',            4, FALSE, NULL),
('Camiseta',   'M',  2, 'Manga corta para pista cubierta',  7, FALSE, NULL),
('Pantalones', 'S',  1, NULL,                               8, FALSE, NULL),
('Chaqueta',   'L',  1, 'Para partidos de invierno',        9, FALSE, NULL),
('Silbato',    'Sin Talla',  2, 'Reposición por pérdida',           1, FALSE, NULL);

-- =========================================================================
-- 7. PARTIDOS (19 partidos: pasados con resultado, pendientes de acta,
-- suspendidos y futuros completos/incompletos)
-- =========================================================================
INSERT INTO Partidos (categoria, competicion, genero, jornada, lugar, fecha, equipoLocal, equipoVisitante, suspendido, precio) VALUES
('Senior',   'A', 'Masculino', 1,  'Pabellón Martín Carpena',    DATE_SUB(NOW(), INTERVAL 60 DAY), 'CB Unicaja',     'CB Marbella',     FALSE, 45),
('Junior',   'A', 'Femenino',  2,  'Polideportivo Ciudad Jardín',DATE_SUB(NOW(), INTERVAL 50 DAY), 'CD Teatinos',    'CB El Palo',      FALSE, 35),
('Cadete',   'B', 'Masculino', 3,  'Pabellón Carranque',         DATE_SUB(NOW(), INTERVAL 45 DAY), 'CB Unicaja',     'CB Torremolinos', FALSE, 30),
('Infantil', 'B', 'Mixto',     4,  'Pabellón El Limón',          DATE_SUB(NOW(), INTERVAL 40 DAY), 'CB Rincón',      'CB Estepona',     FALSE, 25),
('Mini',     'C', 'Mixto',     5,  'Polideportivo Tiro Pichón',  DATE_SUB(NOW(), INTERVAL 35 DAY), 'CB Fuengirola',  'CB Unicaja',      FALSE, 20),
('Senior',   'A', 'Masculino', 6,  'Pabellón Martín Carpena',    DATE_SUB(NOW(), INTERVAL 25 DAY), 'CB Marbella',    'CD Teatinos',     TRUE,  45),
('Senior',   'A', 'Masculino', 7,  'Pabellón Carranque',         DATE_SUB(NOW(), INTERVAL 20 DAY), 'CB El Palo',     'CB Unicaja',      FALSE, 45),
('Junior',   'B', 'Femenino',  8,  'Polideportivo Ciudad Jardín',DATE_SUB(NOW(), INTERVAL 15 DAY), 'CB Torremolinos','CB Rincón',       FALSE, 35),
('Cadete',   'A', 'Masculino', 9,  'Pabellón El Limón',          DATE_SUB(NOW(), INTERVAL 10 DAY), 'CB Estepona',    'CB Fuengirola',   FALSE, 30),
('Senior',   'B', 'Femenino',  10, 'Pabellón Martín Carpena',    DATE_SUB(NOW(), INTERVAL 6 DAY),  'CB Unicaja',     'CD Teatinos',     FALSE, 40),
('Infantil', 'A', 'Masculino', 11, 'Pabellón Carranque',         DATE_SUB(NOW(), INTERVAL 4 DAY),  'CB Marbella',    'CB El Palo',      FALSE, 25),
('Cadete',   'B', 'Masculino', 12, 'Polideportivo Ciudad Jardín',DATE_SUB(NOW(), INTERVAL 2 DAY),  'CB Torremolinos','CB Estepona',     FALSE, 30),
('Mini',     'C', 'Mixto',     13, 'Polideportivo Tiro Pichón',  DATE_SUB(NOW(), INTERVAL 1 DAY),  'CB Rincón',      'CB Fuengirola',   FALSE, 20),
('Senior',   'A', 'Masculino', 14, 'Pabellón Martín Carpena',    DATE_ADD(NOW(), INTERVAL 2 DAY),  'CB Unicaja',     'CB Rincón',       FALSE, 45),
('Junior',   'A', 'Femenino',  15, 'Pabellón Carranque',         DATE_ADD(NOW(), INTERVAL 3 DAY),  'CD Teatinos',    'CB Marbella',     TRUE,  35),
('Cadete',   'B', 'Masculino', 16, 'Polideportivo Ciudad Jardín',DATE_ADD(NOW(), INTERVAL 4 DAY),  'CB El Palo',     'CB Fuengirola',   FALSE, 30),
('Infantil', 'C', 'Mixto',     17, 'Pabellón El Limón',          DATE_ADD(NOW(), INTERVAL 6 DAY),  'CB Torremolinos','CB Unicaja',      FALSE, 25),
('Senior',   'B', 'Masculino', 18, 'Pabellón Martín Carpena',    DATE_ADD(NOW(), INTERVAL 10 DAY), 'CB Estepona',    'CB Marbella',     FALSE, 40),
('Junior',   'C', 'Masculino', 8,  'Polideportivo Tiro Pichón',  DATE_SUB(NOW(), INTERVAL 8 DAY),  'CB Fuengirola',  'CB Torremolinos', TRUE,  30);

-- =========================================================================
-- 8. ASIGNACIONES
-- =========================================================================
INSERT INTO Asignaciones (cargo, observaciones, arbitroId, partidoId) VALUES
-- Partido 1 (-60d, Senior, con resultado e incidencia)
('Principal', NULL, 3, 1),
('Auxiliar',  NULL, 1, 1),
('Mesa',      NULL, 11, 1),

-- Partido 2 (-50d, Junior, con resultado e incidencia)
('Principal', NULL, 3, 2),
('Auxiliar',  NULL, 6, 2),
('Mesa',      NULL, 2, 2),
('Mesa',      NULL, 12, 2),

-- Partido 3 (-45d, Cadete, con resultado, sin incidencia)
('Principal', NULL, 1, 3),
('Auxiliar',  NULL, 2, 3),
('Mesa',      NULL, 7, 3),
('Mesa',      NULL, 11, 3),

-- Partido 4 (-40d, Infantil, con resultado e incidencia)
('Principal', NULL, 4, 4),
('Auxiliar',  NULL, 5, 4),
('Mesa',      NULL, 1, 4),

-- Partido 5 (-35d, Mini, con resultado, sin incidencia)
('Principal', NULL, 2, 5),
('Auxiliar',  NULL, 1, 5),
('Mesa',      NULL, 8, 5),

-- Partido 6 (-25d, Senior, SUSPENDIDO)
('Principal', 'Suspendido por goteras en pista', 3, 6),
('Auxiliar',  NULL, 4, 6),
('Mesa',      NULL, 7, 6),

-- Partido 7 (-20d, Senior, con resultado e incidencia)
('Principal', NULL, 4, 7),
('Auxiliar',  NULL, 2, 7),
('Mesa',      NULL, 7, 7),

-- Partido 8 (-15d, Junior, con resultado e incidencia)
('Principal', NULL, 3, 8),
('Auxiliar',  'Partido de tutoría', 9, 8),
('Mesa',      NULL, 8, 8),
('Mesa',      NULL, 1, 8),

-- Partido 9 (-10d, Cadete, PENDIENTE de resultado)
('Principal', NULL, 1, 9),
('Auxiliar',  NULL, 2, 9),
('Mesa',      NULL, 9, 9),

-- Partido 10 (-6d, Senior, con resultado, sin incidencia)
('Principal', NULL, 2, 10),
('Auxiliar',  NULL, 1, 10),
('Mesa',      NULL, 7, 10),

-- Partido 11 (-4d, Infantil, PENDIENTE de resultado)
('Principal', NULL, 2, 11),
('Auxiliar',  NULL, 9, 11),
('Mesa',      NULL, 8, 11),

-- Partido 12 (-2d, Cadete, con resultado e incidencia)
('Principal', NULL, 1, 12),
('Auxiliar',  NULL, 4, 12),
('Mesa',      NULL, 9, 12),

-- Partido 13 (-1d, Mini, PENDIENTE de resultado)
('Principal', NULL, 3, 13),
('Auxiliar',  NULL, 1, 13),
('Mesa',      NULL, 8, 13),

-- Partido 14 (+2d, Senior, futuro COMPLETO)
('Principal', NULL, 1, 14),
('Auxiliar',  NULL, 2, 14),
('Mesa',      NULL, 8, 14),

-- Partido 15 (+3d, Junior, futuro SUSPENDIDO)
('Principal', NULL, 2, 15),
('Auxiliar',  NULL, 9, 15),

-- Partido 16 (+4d, Cadete, futuro INCOMPLETO: falta Mesa)
('Principal', NULL, 1, 16),
('Auxiliar',  NULL, 9, 16),

-- Partido 17 (+6d, Infantil, futuro INCOMPLETO: falta Auxiliar)
('Principal', NULL, 2, 17),
('Mesa',      NULL, 8, 17),

-- Partido 18 (+10d, Senior, futuro INCOMPLETO: 0 asignaciones)

-- Partido 19 (-8d, Junior, pasado SUSPENDIDO)
('Principal', NULL, 1, 19),
('Auxiliar',  NULL, 3, 19),
('Mesa',      NULL, 7, 19);

-- =========================================================================
-- 9. RESULTADOS (9 partidos contabilizados; 9, 11 y 13 quedan pendientes)
-- =========================================================================
INSERT INTO Resultados (puntosLocal, puntosVisitante, partidoId) VALUES
(84, 79, 1),
(68, 62, 2),
(71, 65, 3),
(54, 49, 4),
(42, 48, 5),
(77, 82, 7),
(61, 58, 8),
(73, 70, 10),
(66, 64, 12);

-- =========================================================================
-- 10. INCIDENCIAS (6 informes en distintas fechas, categorías y árbitros)
-- =========================================================================
INSERT INTO Incidencias (informe, partidoId, arbitroId) VALUES
('Retraso de 15 minutos en el inicio por fallo en el reloj de posesión.', 1, 3),
('Falta descalificante al entrenador visitante en el tercer cuarto.',     2, 3),
('Protestas reiteradas desde la grada que obligaron a detener el juego.', 4, 4),
('Lesión fortuita de un jugador local; se llamó a asistencia médica.',    7, 4),
('El equipo visitante presentó las licencias fuera de plazo.',            8, 3),
('Desperfecto en el aro de la canasta norte tras un mate en el 4º cuarto.', 12, 1);

-- =========================================================================
-- 11. BAJA DE LOS ARBITROS 11 Y 12 (sin partidos futuros)
-- =========================================================================
UPDATE Usuarios
SET activo = FALSE
WHERE id IN (14, 15);
