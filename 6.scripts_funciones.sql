-- =========================================================================
-- ELIMINACIÓN DE FUNCIONES
-- =========================================================================
DROP FUNCTION IF EXISTS calcular_salario_arbitro;
DROP FUNCTION IF EXISTS contar_partidos_arbitro;
DROP FUNCTION IF EXISTS es_arbitro_activo;
DROP FUNCTION IF EXISTS equipo_arbitral_completo;
DROP FUNCTION IF EXISTS partido_tiene_resultado;
DROP FUNCTION IF EXISTS ganador_partido;
DROP FUNCTION IF EXISTS total_unidades_pedidas;
DROP FUNCTION IF EXISTS es_arbitro_polivalente;
DROP FUNCTION IF EXISTS esta_arbitro_disponible;
DROP FUNCTION IF EXISTS contar_victorias_equipo;
DROP FUNCTION IF EXISTS estado_partido;
DROP FUNCTION IF EXISTS obtener_arbitro_principal;



-- 1. Calcular el salario acumulado de un arbitro (RN.12 / RF.11)
DELIMITER //
CREATE FUNCTION calcular_salario_arbitro(p_arbitro_id INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_salario DECIMAL(10,2);

    -- Sumamos el precio de los partidos no suspendidos y con resultado del arbitro
    SELECT SUM(p.precio) INTO v_salario
    FROM Asignaciones a
    JOIN Partidos p ON a.partidoId = p.id
    JOIN Resultados r ON p.id = r.partidoId
    WHERE a.arbitroId = p_arbitro_id
      AND p.suspendido = FALSE;

    -- Si no tiene partidos contabilizados, SUM devuelve NULL y lo ponemos a 0
    IF v_salario IS NULL THEN
        SET v_salario = 0.00;
    END IF;

    RETURN v_salario;
END //
DELIMITER ;


-- 2. Contar cuantos partidos activos (no suspendidos) tiene asignados un arbitro
DELIMITER //
CREATE FUNCTION contar_partidos_arbitro(p_arbitro_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_total INT;

    SELECT COUNT(*) INTO v_total
    FROM Asignaciones a
    JOIN Partidos p ON a.partidoId = p.id
    WHERE a.arbitroId = p_arbitro_id
      AND p.suspendido = FALSE;

    RETURN v_total;
END //
DELIMITER ;


-- 3. Comprobar si un arbitro esta activo o dado de baja (RN.14 / RN.20)
DELIMITER //
CREATE FUNCTION es_arbitro_activo(p_arbitro_id INT)
RETURNS BOOLEAN
READS SQL DATA
BEGIN
    DECLARE v_activo BOOLEAN;

    -- Buscamos en la tabla Usuarios si la cuenta del arbitro esta activa
    SELECT u.activo INTO v_activo
    FROM Arbitros a
    JOIN Usuarios u ON a.usuarioId = u.id
    WHERE a.id = p_arbitro_id;

    -- Si el id del arbitro no existe, devolvemos FALSE
    IF v_activo IS NULL THEN
        RETURN FALSE;
    END IF;

    RETURN v_activo;
END //
DELIMITER ;


-- 4. Saber si un partido tiene el equipo arbitral completo (RF.02 / RN.06)
DELIMITER //
CREATE FUNCTION equipo_arbitral_completo(p_partido_id INT)
RETURNS BOOLEAN
READS SQL DATA
BEGIN
    DECLARE v_principal INT;
    DECLARE v_auxiliar INT;
    DECLARE v_mesa INT;

    -- Contamos por separado cuantos arbitros hay de cada cargo en ese partido
    SELECT COUNT(*) INTO v_principal
    FROM Asignaciones
    WHERE partidoId = p_partido_id AND cargo = 'Principal';

    SELECT COUNT(*) INTO v_auxiliar
    FROM Asignaciones
    WHERE partidoId = p_partido_id AND cargo = 'Auxiliar';

    SELECT COUNT(*) INTO v_mesa
    FROM Asignaciones
    WHERE partidoId = p_partido_id AND cargo = 'Mesa';

    -- Hace falta al menos un Principal, un Auxiliar y un oficial de Mesa
    IF v_principal = 1 AND v_auxiliar = 1 AND v_mesa >= 1 THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END //
DELIMITER ;


-- 5. Comprobar si un partido ya tiene resultado registrado (RN.09 / RN.16)
DELIMITER //
CREATE FUNCTION partido_tiene_resultado(p_partido_id INT)
RETURNS BOOLEAN
READS SQL DATA
BEGIN
    DECLARE v_existe INT;

    SELECT COUNT(*) INTO v_existe
    FROM Resultados
    WHERE partidoId = p_partido_id;

    IF v_existe > 0 THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END //
DELIMITER ;


-- 6. Obtener el nombre del equipo ganador de un partido
DELIMITER //
CREATE FUNCTION ganador_partido(p_partido_id INT)
RETURNS VARCHAR(255)
READS SQL DATA
BEGIN
    DECLARE v_existe INT;
    DECLARE v_puntos_local INT;
    DECLARE v_puntos_visitante INT;
    DECLARE v_local VARCHAR(255);
    DECLARE v_visitante VARCHAR(255);

    -- Primero miramos si el partido ya tiene marcador guardado
    SELECT COUNT(*) INTO v_existe
    FROM Resultados
    WHERE partidoId = p_partido_id;

    IF v_existe = 0 THEN
        RETURN 'Sin resultado';
    END IF;

    -- Obtenemos los puntos y los nombres de los equipos
    SELECT r.puntosLocal, r.puntosVisitante, p.equipoLocal, p.equipoVisitante
    INTO v_puntos_local, v_puntos_visitante, v_local, v_visitante
    FROM Resultados r
    JOIN Partidos p ON r.partidoId = p.id
    WHERE p.id = p_partido_id;

    -- Comparamos los puntos para devolver el ganador
    IF v_puntos_local > v_puntos_visitante THEN
        RETURN v_local;
    ELSEIF v_puntos_visitante > v_puntos_local THEN
        RETURN v_visitante;
    ELSE
        RETURN 'Empate';
    END IF;
END //
DELIMITER ;


-- 7. Calcular el total de prendas o material que ha pedido un arbitro (RF.15)
DELIMITER //
CREATE FUNCTION total_unidades_pedidas(p_arbitro_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_total INT;

    SELECT SUM(unidades) INTO v_total
    FROM Pedidos
    WHERE arbitroId = p_arbitro_id;

    -- Si el arbitro no ha hecho ningun pedido, devolvemos 0
    IF v_total IS NULL THEN
        SET v_total = 0;
    END IF;

    RETURN v_total;
END //
DELIMITER ;


-- 8. Comprobar si un arbitro es polivalente (ha arbitrado en los 3 cargos) (RF.09)
DELIMITER //
CREATE FUNCTION es_arbitro_polivalente(p_arbitro_id INT)
RETURNS BOOLEAN
READS SQL DATA
BEGIN
    DECLARE v_principal INT;
    DECLARE v_auxiliar INT;
    DECLARE v_mesa INT;

    -- Miramos cuantas veces ha estado designado en cada cargo
    SELECT COUNT(*) INTO v_principal
    FROM Asignaciones
    WHERE arbitroId = p_arbitro_id AND cargo = 'Principal';

    SELECT COUNT(*) INTO v_auxiliar
    FROM Asignaciones
    WHERE arbitroId = p_arbitro_id AND cargo = 'Auxiliar';

    SELECT COUNT(*) INTO v_mesa
    FROM Asignaciones
    WHERE arbitroId = p_arbitro_id AND cargo = 'Mesa';

    -- Si tiene al menos 1 designacion en cada cargo, es polivalente
    IF v_principal > 0 AND v_auxiliar > 0 AND v_mesa > 0 THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END //
DELIMITER ;


-- 9. Comprobar si un arbitro esta activo y disponible en una fecha concreta (RF.14 / RN.07 / RN.20)
DELIMITER //
CREATE FUNCTION esta_arbitro_disponible(p_arbitro_id INT, p_fecha DATE)
RETURNS BOOLEAN
READS SQL DATA
BEGIN
    DECLARE v_activo BOOLEAN;
    DECLARE v_disponible INT;
    DECLARE v_partidos INT;

    -- Comprobamos si el arbitro existe y esta activo
    SELECT u.activo INTO v_activo
    FROM Arbitros a
    JOIN Usuarios u ON a.usuarioId = u.id
    WHERE a.id = p_arbitro_id;

    IF v_activo IS NULL OR v_activo = FALSE THEN
        RETURN FALSE;
    END IF;

    -- Comprobamos si tiene alguna franja de disponibilidad registrada en esa fecha
    SELECT COUNT(*) INTO v_disponible
    FROM Disponibilidades
    WHERE arbitroId = p_arbitro_id
      AND p_fecha BETWEEN DATE(inicio) AND DATE(fin);

    -- Comprobamos si ya tiene un partido no suspendido asignado ese dia
    SELECT COUNT(*) INTO v_partidos
    FROM Asignaciones a
    JOIN Partidos p ON a.partidoId = p.id
    WHERE a.arbitroId = p_arbitro_id
      AND p.suspendido = FALSE
      AND DATE(p.fecha) = p_fecha;

    IF v_disponible > 0 AND v_partidos = 0 THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END //
DELIMITER ;


-- 10. Contar cuantas victorias tiene un equipo en partidos no suspendidos con resultado
DELIMITER //
CREATE FUNCTION contar_victorias_equipo(p_equipo VARCHAR(255))
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_local INT;
    DECLARE v_visitante INT;

    -- Contamos las victorias jugando como local
    SELECT COUNT(p.id) INTO v_local
    FROM Partidos p
    JOIN Resultados r ON p.id = r.partidoId
    WHERE p.suspendido = FALSE
      AND p.equipoLocal = p_equipo
      AND r.puntosLocal > r.puntosVisitante;

    -- Contamos las victorias jugando como visitante
    SELECT COUNT(p.id) INTO v_visitante
    FROM Partidos p
    JOIN Resultados r ON p.id = r.partidoId
    WHERE p.suspendido = FALSE
      AND p.equipoVisitante = p_equipo
      AND r.puntosVisitante > r.puntosLocal;

    RETURN v_local + v_visitante;
END //
DELIMITER ;


-- 11. Obtener el estado actual de un partido concreto (RF.04 / RF.05 / RN.15)
DELIMITER //
CREATE FUNCTION estado_partido(p_partido_id INT)
RETURNS VARCHAR(50)
READS SQL DATA
BEGIN
    DECLARE v_existe INT;
    DECLARE v_suspendido BOOLEAN;
    DECLARE v_fecha DATETIME;
    DECLARE v_tiene_resultado INT;

    -- Primero comprobamos si el partido existe
    SELECT COUNT(partidos.id) INTO v_existe
    FROM Partidos
    WHERE id = p_partido_id;

    IF v_existe = 0 THEN
        RETURN 'Partido no encontrado';
    END IF;

    -- Obtenemos si esta suspendido y su fecha
    SELECT suspendido, fecha INTO v_suspendido, v_fecha
    FROM Partidos
    WHERE id = p_partido_id;

    IF v_suspendido = TRUE THEN
        RETURN 'Suspendido';
    END IF;

    -- Comprobamos si ya tiene resultado registrado
    SELECT COUNT(resultados.id) INTO v_tiene_resultado
    FROM Resultados
    WHERE partidoId = p_partido_id;

    IF v_tiene_resultado > 0 THEN
        RETURN 'Finalizado';
    ELSEIF v_fecha < NOW() THEN
        RETURN 'Pendiente de resultado';
    ELSE
        RETURN 'Programado';
    END IF;
END //
DELIMITER ;


-- 12. Obtener el nombre del arbitro principal asignado a un partido concreto (RF.05 / RN.09)
DELIMITER //
CREATE FUNCTION obtener_arbitro_principal(p_partido_id INT)
RETURNS VARCHAR(255)
READS SQL DATA
BEGIN
    DECLARE v_existe INT;
    DECLARE v_nombre VARCHAR(255);

    -- Comprobamos si el partido tiene arbitro principal designado
    SELECT COUNT(asignaciones.id) INTO v_existe
    FROM Asignaciones
    WHERE partidoId = p_partido_id
      AND cargo = 'Principal';

    IF v_existe = 0 THEN
        RETURN 'Sin asignar';
    END IF;

    -- Obtenemos el nombre completo del arbitro principal
    SELECT ar.nombreCompleto INTO v_nombre
    FROM Asignaciones a
    JOIN Arbitros ar ON a.arbitroId = ar.id
    WHERE a.partidoId = p_partido_id
      AND a.cargo = 'Principal';

    RETURN v_nombre;
END //
DELIMITER ;




-- 1. calcular_salario_arbitro(arbitro_id)
-- Esperado: 225.00 (Carlos Mendoza) y 0.00 (Marta Jiménez)
SELECT calcular_salario_arbitro(1) AS salario_carlos,
       calcular_salario_arbitro(10) AS salario_marta;

-- 2. contar_partidos_arbitro(arbitro_id)
-- Esperado: 11 (partidos no suspendidos del árbitro 1; excluye el partido 19)
SELECT contar_partidos_arbitro(1) AS partidos_activos_carlos;

-- 3. es_arbitro_activo(arbitro_id)
-- Esperado: 1 (TRUE, árbitro 1 activo) y 0 (FALSE, árbitro 11 dado de baja)
SELECT es_arbitro_activo(1) AS carlos_activo,
       es_arbitro_activo(11) AS antonio_activo;

-- 4. equipo_arbitral_completo(partido_id)
-- Esperado: 1 (TRUE, partido 14 completo) y 0 (FALSE, partido 17 sin auxiliar)
SELECT equipo_arbitral_completo(14) AS partido14_completo,
       equipo_arbitral_completo(17) AS partido17_completo;

-- 5. partido_tiene_resultado(partido_id)
-- Esperado: 1 (TRUE, partido 1 con marcador) y 0 (FALSE, partido 11 pendiente)
SELECT partido_tiene_resultado(1) AS partido1_con_resultado,
       partido_tiene_resultado(11) AS partido11_con_resultado;

-- 6. ganador_partido(partido_id)
-- Esperado: 'CB Unicaja' (ganó 84-79 en partido 1) y 'Sin resultado' (partido 11)
SELECT ganador_partido(1) AS ganador_partido1,
       ganador_partido(11) AS ganador_partido11;

-- 7. total_unidades_pedidas(arbitro_id)
-- Esperado: 4 (2 camisetas + 2 silbatos del árbitro 1) y 0 (árbitro 5 sin pedidos)
SELECT total_unidades_pedidas(1) AS unidades_carlos,
       total_unidades_pedidas(5) AS unidades_miguel;

-- 8. es_arbitro_polivalente(arbitro_id)
-- Esperado: 1 (TRUE, árbitro 1 tiene los 3 cargos) y 0 (FALSE, árbitro 3 nunca fue Mesa)
SELECT es_arbitro_polivalente(1) AS carlos_polivalente,
       es_arbitro_polivalente(3) AS javier_polivalente;

-- 9. esta_arbitro_disponible(arbitro_id, fecha)
-- Esperado: 1 (TRUE, árbitro 5 disponible y libre) y 0 (FALSE, árbitro 3 sin disponibilidad en +4 días)
SELECT esta_arbitro_disponible(5, DATE_ADD(CURDATE(), INTERVAL 5 DAY)) AS miguel_disponible,
       esta_arbitro_disponible(3, DATE_ADD(CURDATE(), INTERVAL 4 DAY)) AS javier_disponible;

-- 10. contar_victorias_equipo(nombre_equipo)
-- Esperado: 5 (victorias de CB Unicaja en partidos 1, 3, 5, 7 y 10)
SELECT contar_victorias_equipo('CB Unicaja') AS victorias_unicaja;

-- 11. estado_partido(partido_id)
-- Esperado: 'Finalizado', 'Suspendido', 'Pendiente de resultado', 'Programado' y 'Partido no encontrado'
SELECT estado_partido(1)   AS estado_p1,
       estado_partido(6)   AS estado_p6,
       estado_partido(11)  AS estado_p11,
       estado_partido(14)  AS estado_p14,
       estado_partido(999) AS estado_inexistente;

-- 12. obtener_arbitro_principal(partido_id)
-- Esperado: 'Javier Morales López' (partido 1) y 'Sin asignar' (partido 18)
SELECT obtener_arbitro_principal(1)  AS principal_p1,
       obtener_arbitro_principal(18) AS principal_p18;
