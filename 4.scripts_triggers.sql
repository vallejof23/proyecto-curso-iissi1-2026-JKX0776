-- =========================================================================
-- ELIMINACIÓN DE TRIGGERS
-- =========================================================================
DROP TRIGGER IF EXISTS validar_partido;
DROP TRIGGER IF EXISTS validar_asignacion;
DROP TRIGGER IF EXISTS eliminar_asignacion_finalizada;
DROP TRIGGER IF EXISTS validar_incidencia;
DROP TRIGGER IF EXISTS validar_baja_arbitro;
DROP TRIGGER IF EXISTS validar_disponibilidad;
DROP TRIGGER IF EXISTS validar_resultado;
DROP TRIGGER IF EXISTS actualizacion_partido;
DROP TRIGGER IF EXISTS validar_disyuncion_admin;
DROP TRIGGER IF EXISTS validar_disyuncion_arbitro;


-- TRIGGER 1: RN.05 Y RN.11
DELIMITER //
CREATE TRIGGER validar_partido
BEFORE INSERT ON Partidos
FOR EACH ROW
BEGIN
    -- R.N.05: Jornada obligatoria y positiva
    IF NEW.jornada IS NULL OR NEW.jornada <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La jornada es obligatoria y debe ser mayor que 0.';
    END IF;

    -- R.N.05: Lugar y equipos obligatorios y no vacíos
    IF TRIM(NEW.lugar) = '' OR TRIM(NEW.equipoLocal) = '' OR TRIM(NEW.equipoVisitante) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El lugar, el equipo local y el equipo visitante son obligatorios.';
    END IF;

    -- R.N.05: Los dos equipos deben ser distintos
    IF LOWER(TRIM(NEW.equipoLocal)) = LOWER(TRIM(NEW.equipoVisitante)) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El equipo local y el equipo visitante no pueden ser el mismo.';
    END IF;

    -- R.N.11: El precio no puede ser negativo
    IF NEW.precio < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El precio del partido no puede ser negativo.';
    END IF;

    -- R.N.05: Sin solapamiento en el mismo lugar (margen de 2 horas)
    IF EXISTS (
        SELECT 1 FROM Partidos
        WHERE lugar = NEW.lugar
          AND suspendido = FALSE
          AND ABS(TIMESTAMPDIFF(MINUTE, fecha, NEW.fecha)) < 120
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ya existe un partido para ese lugar con menos de dos horas de diferencia.';
    END IF;
END //
DELIMITER ;





-- TRIGGER 2: RN.06, RN.07, RN.20
DELIMITER //
CREATE TRIGGER validar_asignacion BEFORE INSERT ON Asignaciones
FOR EACH ROW
BEGIN
    DECLARE v_activo BOOLEAN;
    DECLARE v_fecha DATETIME;
    DECLARE v_num_mesas INT;

    -- R.N.20: Comprobar que el usuario del árbitro no está de baja
    SELECT u.activo INTO v_activo
    FROM Arbitros a
    JOIN Usuarios u ON a.usuarioId = u.id
    WHERE a.id = NEW.arbitroId;

    IF v_activo = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se puede designar a un árbitro que está de baja.';
    END IF;

    SELECT fecha INTO v_fecha
    FROM Partidos
    WHERE id = NEW.partidoId;

    -- R.N.06: Máximo un Principal y un Auxiliar por partido
    IF NEW.cargo IN ('Principal', 'Auxiliar') AND EXISTS (
        SELECT 1 FROM Asignaciones
        WHERE partidoId = NEW.partidoId
          AND cargo = NEW.cargo
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ese cargo ya está cubierto en este partido.';
    END IF;

    -- R.N.06: Máximo 3 oficiales de Mesa por partido
    IF NEW.cargo = 'Mesa' THEN
        SELECT COUNT(*) INTO v_num_mesas
        FROM Asignaciones
        WHERE partidoId = NEW.partidoId
          AND cargo = 'Mesa';

        IF v_num_mesas >= 3 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No se pueden asignar más de 3 oficiales de mesa en un mismo partido.';
        END IF;
    END IF;

    -- R.N.07: Sin solapamientos (2h de partido + 30 min de desplazamiento = 150 min)
    IF EXISTS (
        SELECT 1
        FROM Asignaciones asig
        JOIN Partidos p ON asig.partidoId = p.id
        WHERE asig.arbitroId = NEW.arbitroId
          AND p.suspendido = FALSE
          AND ABS(TIMESTAMPDIFF(MINUTE, p.fecha, v_fecha)) < 150
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El árbitro tiene otro partido que se solapa (2h de partido + 30 min de desplazamiento).';
    END IF;

    -- R.N.07: El árbitro debe tener una franja de disponibilidad que cubra todo el partido (2h)
    IF NOT EXISTS (
        SELECT 1 FROM Disponibilidades
        WHERE arbitroId = NEW.arbitroId
          AND inicio <= v_fecha
          AND fin >= DATE_ADD(v_fecha, INTERVAL 2 HOUR)
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El árbitro no tiene disponibilidad registrada para la franja horaria de este partido.';
    END IF;
END //
DELIMITER ;




-- TRIGGER 3: RN.17
DELIMITER //
CREATE TRIGGER eliminar_asignacion_finalizada BEFORE DELETE ON Asignaciones
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1 FROM Resultados
        WHERE partidoId = OLD.partidoId
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No es posible borrar una asignación de un partido finalizado con resultado.';
    END IF;
END //
DELIMITER ;




-- TRIGGER 4: RN.10, RN.21
DELIMITER //
CREATE TRIGGER validar_incidencia BEFORE INSERT ON Incidencias
FOR EACH ROW
BEGIN
    DECLARE v_fecha DATETIME;

    -- R.N.10: Descripción obligatoria y no vacía
    IF TRIM(NEW.informe) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La descripción de la incidencia no puede estar vacía.';
    END IF;

    -- R.N.10: Máximo una incidencia por partido
    IF EXISTS (
        SELECT 1 FROM Incidencias
        WHERE partidoId = NEW.partidoId
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Este partido ya tiene una incidencia registrada.';
    END IF;

    -- R.N.21: Solo a partir de la hora de inicio del partido
    SELECT fecha INTO v_fecha
    FROM Partidos
    WHERE id = NEW.partidoId;

    IF v_fecha > NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No es posible registrar una incidencia en un partido no comenzado.';
    END IF;

    -- R.N.10: Solo árbitros designados en ese partido
    IF NOT EXISTS (
        SELECT 1 FROM Asignaciones
        WHERE partidoId = NEW.partidoId
          AND arbitroId = NEW.arbitroId
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No es posible registrar una incidencia sin un árbitro designado.';
    END IF;
END //
DELIMITER ;



-- TRIGGER 5: RN.14
DELIMITER //
CREATE TRIGGER validar_baja_arbitro BEFORE UPDATE ON Usuarios
FOR EACH ROW
BEGIN
    IF OLD.activo = TRUE AND NEW.activo = FALSE THEN
        IF EXISTS (
            SELECT 1
            FROM Arbitros ar
            JOIN Asignaciones asig ON ar.id = asig.arbitroId
            JOIN Partidos p ON asig.partidoId = p.id
            WHERE ar.usuarioId = NEW.id
              AND p.suspendido = FALSE
              AND p.fecha > NOW()
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No se puede dar de baja a un árbitro con designaciones futuras sin reasignarlas antes.';
        END IF;
    END IF;
END //
DELIMITER ;



-- TRIGGER 6: RN.19
DELIMITER //
CREATE TRIGGER validar_disponibilidad BEFORE INSERT ON Disponibilidades
FOR EACH ROW
BEGIN
    IF NEW.fin <= NEW.inicio THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La hora de fin debe ser posterior a la de inicio.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM Disponibilidades
        WHERE arbitroId = NEW.arbitroId
          AND NEW.inicio < fin
          AND NEW.fin > inicio
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La franja se solapa con otra disponibilidad ya registrada para este árbitro.';
    END IF;
END //
DELIMITER ;




-- TRIGGER 7: RN.09, RN.15
DELIMITER //
CREATE TRIGGER validar_resultado BEFORE INSERT ON Resultados
FOR EACH ROW
BEGIN
    DECLARE v_fecha DATETIME;
    DECLARE v_suspendido BOOLEAN;

    SELECT fecha, suspendido
    INTO v_fecha, v_suspendido
    FROM Partidos
    WHERE id = NEW.partidoId;

    IF v_suspendido = TRUE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se puede registrar el resultado de un partido suspendido.';
    END IF;

    IF v_fecha > NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se puede registrar el resultado antes de la hora de inicio del partido.';
    END IF;
END //
DELIMITER ;




-- TRIGGER 8: RN.16, RN.18
DELIMITER //
CREATE TRIGGER actualizacion_partido BEFORE UPDATE ON Partidos
FOR EACH ROW
BEGIN
    DECLARE v_tiene_resultado BOOLEAN;

    SELECT EXISTS (
        SELECT 1 FROM Resultados WHERE partidoId = OLD.id
    ) INTO v_tiene_resultado;

    -- R.N.16: Precio inalterable tras contabilizar el partido
    IF NEW.precio <> OLD.precio AND v_tiene_resultado THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se puede modificar el precio de un partido que ya tiene resultado.';
    END IF;

    -- R.N.18: No se puede suspender un partido si tenía resultado
    IF OLD.suspendido = FALSE AND NEW.suspendido = TRUE AND v_tiene_resultado THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se puede suspender un partido con resultado.';
    END IF;
END //
DELIMITER ;




-- TRIGGER 9: Disyunción Usuarios (impide registrar como Administrador a un usuario que ya es Árbitro)
DELIMITER //
CREATE TRIGGER validar_disyuncion_admin
BEFORE INSERT ON Administradores
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Arbitros
        WHERE usuarioId = NEW.usuarioId
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Este usuario ya está registrado como árbitro y no puede ser administrador.';
    END IF;
END //
DELIMITER ;




-- TRIGGER 10: Disyunción Usuarios (impide registrar como Árbitro a un usuario que ya es Administrador)
DELIMITER //
CREATE TRIGGER validar_disyuncion_arbitro
BEFORE INSERT ON Arbitros
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Administradores
        WHERE usuarioId = NEW.usuarioId
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Este usuario ya está registrado como administrador y no puede ser árbitro.';
    END IF;
END //
DELIMITER ;



