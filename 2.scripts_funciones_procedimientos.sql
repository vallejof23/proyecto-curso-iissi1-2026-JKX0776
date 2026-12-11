-- PROCEDIMIENTO 1: crear_arbitro
-- Alta de usuario, ficha de árbitro y cuenta en Nominas
DELIMITER //
CREATE PROCEDURE crear_arbitro(
    IN p_email VARCHAR(255),
    IN p_contrasena VARCHAR(255),
    IN p_nombreCompleto VARCHAR(255),
    IN p_dni VARCHAR(255),
    IN p_ciudad VARCHAR(255),
    IN p_telefono INT
)
BEGIN
    DECLARE v_usuarioId INT;
    DECLARE v_arbitroId INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- R.N.04: Validar formato y letra del DNI mediante función
    IF NOT validar_dni(p_dni) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El DNI introducido no es válido.';
    END IF;

    START TRANSACTION;
        INSERT INTO Usuarios (email, contraseña, activo)
        VALUES (p_email, p_contrasena, TRUE);
        SET v_usuarioId = LAST_INSERT_ID();

        INSERT INTO Arbitros (nombreCompleto, dni, ciudad, telefono, usuarioId)
        VALUES (p_nombreCompleto, UPPER(p_dni), p_ciudad, p_telefono, v_usuarioId);
        SET v_arbitroId = LAST_INSERT_ID();

        INSERT INTO Nominas (arbitroId, saldo)
        VALUES (v_arbitroId, 0.00);
    COMMIT;
END //
DELIMITER ;



-- PROCEDIMIENTO 2: registrar_resultado_y_pagar
-- Registra el marcador (solo por el Principal) y suma el precio en Nominas
DELIMITER //
CREATE PROCEDURE registrar_resultado_y_pagar(
    IN p_partidoId INT,
    IN p_arbitroId INT,
    IN p_puntosLocal INT,
    IN p_puntosVisitante INT
)
BEGIN
    DECLARE v_precio INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF NOT EXISTS (
        SELECT 1
        FROM Asignaciones
        WHERE partidoId = p_partidoId
          AND arbitroId = p_arbitroId
          AND cargo = 'Principal'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Solo el árbitro principal designado puede registrar el resultado.';
    END IF;

    SELECT precio INTO v_precio
    FROM Partidos
    WHERE id = p_partidoId;

    START TRANSACTION;
        INSERT INTO Resultados (puntosLocal, puntosVisitante, partidoId)
        VALUES (p_puntosLocal, p_puntosVisitante, p_partidoId);

        UPDATE Nominas n
        JOIN Asignaciones a ON n.arbitroId = a.arbitroId
        SET n.saldo = n.saldo + v_precio
        WHERE a.partidoId = p_partidoId;
    COMMIT;
END //
DELIMITER ;


-- PROCEDIMIENTO 3: marcar_pedido_resuelto
-- Marca un pedido como resuelto y registra el administrador que lo gestiona
DELIMITER //
CREATE PROCEDURE marcar_pedido_resuelto(
    IN p_pedidoId INT,
    IN p_administradorId INT
)
BEGIN
    DECLARE v_resuelto BOOLEAN;
    DECLARE v_adminActivo BOOLEAN;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Comprobar que el pedido existe
    IF NOT EXISTS (
        SELECT 1 FROM Pedidos WHERE id = p_pedidoId
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El pedido indicado no existe.';
    END IF;

    -- Comprobar que el pedido sigue pendiente
    SELECT resuelto INTO v_resuelto
    FROM Pedidos
    WHERE id = p_pedidoId;

    IF v_resuelto = TRUE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Este pedido ya está marcado como resuelto.';
    END IF;

    -- Comprobar que el administrador existe y su usuario está activo
    SELECT u.activo INTO v_adminActivo
    FROM Administradores ad
    JOIN Usuarios u ON ad.usuarioId = u.id
    WHERE ad.id = p_administradorId;

    IF v_adminActivo IS NULL OR v_adminActivo = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El administrador indicado no existe o está dado de baja.';
    END IF;

    START TRANSACTION;
        UPDATE Pedidos
        SET resuelto = TRUE,
            administradorId = p_administradorId
        WHERE id = p_pedidoId;
    COMMIT;
END //
DELIMITER ;




-- PROCEDIMIENTO 4: actualizar_perfil_arbitro
-- Permite a un árbitro actualizar solo su email, contraseña y/o teléfono (pasar NULL en los campos que no se quieran modificar)
DELIMITER //
CREATE PROCEDURE actualizar_perfil_arbitro(
    IN p_arbitroId INT,
    IN p_email VARCHAR(255),
    IN p_contrasena VARCHAR(255),
    IN p_telefono INT
)
BEGIN
    DECLARE v_usuarioId INT;
    DECLARE v_activo BOOLEAN;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_email IS NULL AND p_contrasena IS NULL AND p_telefono IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Debe indicar al menos un campo para actualizar.';
    END IF;

    SELECT ar.usuarioId, u.activo
    INTO v_usuarioId, v_activo
    FROM Arbitros ar
    JOIN Usuarios u ON ar.usuarioId = u.id
    WHERE ar.id = p_arbitroId;

    IF v_usuarioId IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El árbitro indicado no existe.';
    END IF;

    IF v_activo = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Un árbitro dado de baja no puede modificar su perfil.';
    END IF;

    START TRANSACTION;
        IF p_email IS NOT NULL THEN
            UPDATE Usuarios
            SET email = p_email
            WHERE id = v_usuarioId;
        END IF;

        IF p_contrasena IS NOT NULL THEN
            UPDATE Usuarios
            SET contraseña = p_contrasena
            WHERE id = v_usuarioId;
        END IF;

        IF p_telefono IS NOT NULL THEN
            UPDATE Arbitros
            SET telefono = p_telefono
            WHERE id = p_arbitroId;
        END IF;
    COMMIT;
END //
DELIMITER ;



-- PROCEDIMIENTO 5: reprogramar_partido
-- Cambia fecha y lugar de un partido sin resultado (y opcionalmente lo reactiva)
-- validando pista libre y disponibilidad del equipo arbitral ya asignado
DELIMITER //
CREATE PROCEDURE reprogramar_partido(
    IN p_partidoId INT,
    IN p_nuevaFecha DATETIME,
    IN p_nuevoLugar VARCHAR(255)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF NOT EXISTS (
        SELECT 1 FROM Partidos WHERE id = p_partidoId
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El partido indicado no existe.';
    END IF;

    IF p_nuevaFecha IS NULL OR p_nuevoLugar IS NULL OR TRIM(p_nuevoLugar) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La nueva fecha y el nuevo lugar son obligatorios.';
    END IF;

    -- No se puede reprogramar un partido que ya se jugó y tiene resultado
    IF EXISTS (
        SELECT 1 FROM Resultados WHERE partidoId = p_partidoId
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se puede reprogramar un partido que ya tiene resultado.';
    END IF;

    -- R.N.05: Comprobar pista libre en el nuevo horario (margen de 2 horas)
    IF EXISTS (
        SELECT 1 FROM Partidos
        WHERE id <> p_partidoId
          AND lugar = p_nuevoLugar
          AND suspendido = FALSE
          AND ABS(TIMESTAMPDIFF(MINUTE, fecha, p_nuevaFecha)) < 120
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ya existe otro partido en ese lugar con menos de dos horas de diferencia.';
    END IF;

    -- R.N.07: Comprobar que ningún árbitro asignado tenga solapamiento con otro partido (150 min)
    IF EXISTS (
        SELECT 1
        FROM Asignaciones a1
        JOIN Asignaciones a2 ON a1.arbitroId = a2.arbitroId
        JOIN Partidos p2 ON a2.partidoId = p2.id
        WHERE a1.partidoId = p_partidoId
          AND p2.id <> p_partidoId
          AND p2.suspendido = FALSE
          AND ABS(TIMESTAMPDIFF(MINUTE, p2.fecha, p_nuevaFecha)) < 150
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Alguno de los árbitros designados tiene otro partido que se solapa en la nueva fecha.';
    END IF;

    -- R.N.07: Comprobar que ningún árbitro asignado haya marcado indisponibilidad en la nueva franja
    IF EXISTS (
        SELECT 1
        FROM Asignaciones a
        JOIN Disponibilidades d ON a.arbitroId = d.arbitroId
        WHERE a.partidoId = p_partidoId
          AND d.inicio < DATE_ADD(p_nuevaFecha, INTERVAL 2 HOUR)
          AND d.fin > p_nuevaFecha
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Alguno de los árbitros designados no está disponible en la nueva franja horaria.';
    END IF;

    START TRANSACTION;
        UPDATE Partidos
        SET fecha = p_nuevaFecha,
            lugar = p_nuevoLugar,
            suspendido = FALSE
        WHERE id = p_partidoId;
    COMMIT;
END //
DELIMITER ;




-- PROCEDIMIENTO 6: asignar_equipo_arbitral
-- Designa al equipo arbitral (Principal, Auxiliar y entre 1 y 3 Mesas)
DELIMITER //
CREATE PROCEDURE asignar_equipo_arbitral(
    IN p_partidoId INT,
    IN p_principalId INT,
    IN p_auxiliarId INT,
    IN p_mesa1Id INT,
    IN p_mesa2Id INT,
    IN p_mesa3Id INT,
    IN p_observaciones TEXT
)
BEGIN
    DECLARE v_suspendido BOOLEAN;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Comprobar que el partido existe
    IF NOT EXISTS (
        SELECT 1 FROM Partidos WHERE id = p_partidoId
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El partido indicado no existe.';
    END IF;

    -- Comprobar que el partido no está suspendido
    SELECT suspendido INTO v_suspendido
    FROM Partidos
    WHERE id = p_partidoId;

    IF v_suspendido = TRUE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se puede asignar un equipo arbitral a un partido suspendido.';
    END IF;

    -- Principal, Auxiliar y al menos un oficial de Mesa son obligatorios
    IF p_principalId IS NULL OR p_auxiliarId IS NULL OR p_mesa1Id IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Es obligatorio indicar un árbitro Principal, un Auxiliar y al menos un oficial de Mesa.';
    END IF;

    -- Ningún árbitro puede repetirse en el mismo partido
    IF p_principalId = p_auxiliarId
       OR p_principalId = p_mesa1Id
       OR p_auxiliarId = p_mesa1Id
       OR (p_mesa2Id IS NOT NULL AND p_mesa2Id IN (p_principalId, p_auxiliarId, p_mesa1Id))
       OR (p_mesa3Id IS NOT NULL AND (
            p_mesa3Id IN (p_principalId, p_auxiliarId, p_mesa1Id)
            OR (p_mesa2Id IS NOT NULL AND p_mesa3Id = p_mesa2Id)
          ))
    THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Un mismo árbitro no puede ocupar dos cargos en el mismo partido.';
    END IF;

    -- si alguno falla el trigger validar_asignacion, se deshace todo
    START TRANSACTION;
        INSERT INTO Asignaciones (cargo, observaciones, arbitroId, partidoId)
        VALUES ('Principal', p_observaciones, p_principalId, p_partidoId);

        INSERT INTO Asignaciones (cargo, observaciones, arbitroId, partidoId)
        VALUES ('Auxiliar', p_observaciones, p_auxiliarId, p_partidoId);

        INSERT INTO Asignaciones (cargo, observaciones, arbitroId, partidoId)
        VALUES ('Mesa', p_observaciones, p_mesa1Id, p_partidoId);

        IF p_mesa2Id IS NOT NULL THEN
            INSERT INTO Asignaciones (cargo, observaciones, arbitroId, partidoId)
            VALUES ('Mesa', p_observaciones, p_mesa2Id, p_partidoId);
        END IF;

        IF p_mesa3Id IS NOT NULL THEN
            INSERT INTO Asignaciones (cargo, observaciones, arbitroId, partidoId)
            VALUES ('Mesa', p_observaciones, p_mesa3Id, p_partidoId);
        END IF;
    COMMIT;
END //
DELIMITER ;




