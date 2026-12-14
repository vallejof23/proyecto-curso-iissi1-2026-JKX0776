-- =========================================================================
-- ELIMINACIÓN DE PROCEDIMIENTOS
-- =========================================================================
DROP PROCEDURE IF EXISTS crear_arbitro;
DROP PROCEDURE IF EXISTS registrar_resultado_y_pagar;
DROP PROCEDURE IF EXISTS marcar_pedido_resuelto;
DROP PROCEDURE IF EXISTS actualizar_perfil_arbitro;
DROP PROCEDURE IF EXISTS reprogramar_partido;
DROP PROCEDURE IF EXISTS asignar_equipo_arbitral;
DROP PROCEDURE IF EXISTS suspender_partido;
DROP PROCEDURE IF EXISTS reasignar_asignacion;
DROP PROCEDURE IF EXISTS dar_baja_arbitro;
DROP PROCEDURE IF EXISTS crear_pedido;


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
    DECLARE v_precio DECIMAL(10,2);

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
-- Cambia fecha y lugar de un partido sin resultado (y lo reactiva)
-- validando fecha futura, pista libre y disponibilidad del equipo arbitral ya asignado
DROP PROCEDURE IF EXISTS reprogramar_partido;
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

    -- Comprobar que la nueva fecha sea futura
    IF p_nuevaFecha <= NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La nueva fecha del partido debe ser posterior al momento actual.';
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

    -- R.N.07: Comprobar que todos los árbitros asignados tengan disponibilidad en la nueva franja (2h)
    IF EXISTS (
        SELECT 1
        FROM Asignaciones a
        WHERE a.partidoId = p_partidoId
          AND NOT EXISTS (
              SELECT 1
              FROM Disponibilidades d
              WHERE d.arbitroId = a.arbitroId
                AND d.inicio <= p_nuevaFecha
                AND d.fin >= DATE_ADD(p_nuevaFecha, INTERVAL 2 HOUR)
          )
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Alguno de los árbitros designados no tiene disponibilidad registrada en la nueva franja horaria.';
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




-- PROCEDIMIENTO 7: suspender_partido
-- Marca un partido como suspendido conservando sus designaciones (RN.15 / RN.18)
DELIMITER //
CREATE PROCEDURE suspender_partido(
    IN p_partidoId INT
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

    -- Comprobar que no está ya suspendido
    SELECT suspendido INTO v_suspendido
    FROM Partidos
    WHERE id = p_partidoId;

    IF v_suspendido = TRUE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El partido ya está marcado como suspendido.';
    END IF;

    -- Dispara el trigger actualizacion_partido (RN.18: impide suspender si ya tiene resultado)
    START TRANSACTION;
        UPDATE Partidos
        SET suspendido = TRUE
        WHERE id = p_partidoId;
    COMMIT;
END //
DELIMITER ;




-- PROCEDIMIENTO 8: reasignar_asignacion
-- Quita a un árbitro de una asignación concreta y se la asigna a otro
DELIMITER //
CREATE PROCEDURE reasignar_asignacion(
    IN p_asignacionId INT,
    IN p_nuevoArbitroId INT
)
BEGIN
    DECLARE v_arbitroActualId INT;
    DECLARE v_partidoId INT;
    DECLARE v_cargo VARCHAR(20);
    DECLARE v_observaciones TEXT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Comprobar que la asignación existe
    IF NOT EXISTS (
        SELECT 1 FROM Asignaciones WHERE id = p_asignacionId
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La asignación indicada no existe.';
    END IF;

    -- Comprobar que el árbitro sustituto existe
    IF NOT EXISTS (
        SELECT 1 FROM Arbitros WHERE id = p_nuevoArbitroId
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El árbitro sustituto indicado no existe.';
    END IF;

    SELECT arbitroId, partidoId, cargo, observaciones
    INTO v_arbitroActualId, v_partidoId, v_cargo, v_observaciones
    FROM Asignaciones
    WHERE id = p_asignacionId;

    IF v_arbitroActualId = p_nuevoArbitroId THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El árbitro sustituto debe ser distinto al árbitro actualmente asignado.';
    END IF;

    -- Se hace DELETE + INSERT en transacción para que se disparen los triggers existentes
    START TRANSACTION;
        -- Dispara eliminar_asignacion_finalizada (impide cambiar partidos ya con resultado)
        DELETE FROM Asignaciones
        WHERE id = p_asignacionId;

        -- Dispara validar_asignacion (activo, solapamientos, disponibilidades y cargos)
        INSERT INTO Asignaciones (cargo, observaciones, arbitroId, partidoId)
        VALUES (v_cargo, v_observaciones, p_nuevoArbitroId, v_partidoId);
    COMMIT;
END //
DELIMITER ;



-- PROCEDIMIENTO 9: dar_baja_arbitro
-- Realiza la baja lógica de un árbitro (activo = FALSE) conservando su histórico (RN.14)
DELIMITER //
CREATE PROCEDURE dar_baja_arbitro(
    IN p_arbitroId INT
)
BEGIN
    DECLARE v_usuarioId INT;
    DECLARE v_activo BOOLEAN;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Comprobar que el árbitro existe y obtener su cuenta de usuario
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
        SET MESSAGE_TEXT = 'El árbitro ya se encuentra dado de baja.';
    END IF;

    -- Dispara el trigger validar_baja_arbitro (impide la baja si tiene partidos futuros sin reasignar)
    START TRANSACTION;
        UPDATE Usuarios
        SET activo = FALSE
        WHERE id = v_usuarioId;
    COMMIT;
END //
DELIMITER ;


-- PROCEDIMIENTO 10: crear_pedido
-- Registra un pedido de material de un árbitro activo validando producto, talla y unidades (RF.15 / RN.22)
DELIMITER //
CREATE PROCEDURE crear_pedido(
    IN p_arbitroId INT,
    IN p_producto VARCHAR(50),
    IN p_talla VARCHAR(20),
    IN p_unidades INT,
    IN p_comentario TEXT
)
BEGIN
    DECLARE v_activo BOOLEAN;
    DECLARE v_tallaFinal VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Comprobar que el árbitro existe y está activo
    SELECT u.activo INTO v_activo
    FROM Arbitros ar
    JOIN Usuarios u ON ar.usuarioId = u.id
    WHERE ar.id = p_arbitroId;

    IF v_activo IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El árbitro indicado no existe.';
    END IF;

    IF v_activo = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Un árbitro dado de baja no puede realizar pedidos.';
    END IF;

    -- Validar producto
    IF p_producto IS NULL OR p_producto NOT IN ('Camiseta', 'Pantalones', 'Chaqueta', 'Silbato') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El producto indicado no es válido.';
    END IF;

    -- Validar unidades
    IF p_unidades IS NULL OR p_unidades < 1 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Debe solicitar al menos 1 unidad.';
    END IF;

    -- Validar coherencia entre producto y talla
    IF p_producto = 'Silbato' THEN
        SET v_tallaFinal = 'Sin Talla';
    ELSE
        IF p_talla IS NULL OR p_talla NOT IN ('XS', 'S', 'M', 'L', 'XL') THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Debe indicar una talla válida (XS, S, M, L, XL) para esta prenda.';
        END IF;
        SET v_tallaFinal = p_talla;
    END IF;

    START TRANSACTION;
        INSERT INTO Pedidos (producto, talla, unidades, comentario, arbitroId, resuelto, administradorId)
        VALUES (p_producto, v_tallaFinal, p_unidades, p_comentario, p_arbitroId, FALSE, NULL);
    COMMIT;
END //
DELIMITER ;




