-- 1. Calcular el salario acumulado de un arbitro (RN.12 / RF.11)
DROP FUNCTION IF EXISTS calcular_salario_historico_arbitro;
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
DROP FUNCTION IF EXISTS contar_partidos_arbitro;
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
DROP FUNCTION IF EXISTS es_arbitro_activo;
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
DROP FUNCTION IF EXISTS equipo_arbitral_completo;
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
DROP FUNCTION IF EXISTS partido_tiene_resultado;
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
DROP FUNCTION IF EXISTS ganador_partido;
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
DROP FUNCTION IF EXISTS total_unidades_pedidas;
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
DROP FUNCTION IF EXISTS es_arbitro_polivalente;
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




-- 9. Comprueba que el DNI tenga 8 números y la letra de control correcta
DELIMITER //
CREATE FUNCTION validar_dni(p_dni VARCHAR(255))
RETURNS BOOLEAN
DETERMINISTIC
BEGIN
    DECLARE v_numero INT;
    DECLARE v_letra CHAR(1);
    DECLARE v_resto INT;
    DECLARE v_letras VARCHAR(23) DEFAULT 'TRWAGMYFPDXBNJZSQVHLCKE';
    DECLARE v_letra_correcta CHAR(1);

    -- Comprobar que no es nulo y mide exactamente 9 caracteres
    IF p_dni IS NULL OR LENGTH(p_dni) <> 9 THEN
        RETURN FALSE;
    END IF;

    -- Comprobar que los 8 primeros caracteres son números
    IF LEFT(p_dni, 8) NOT REGEXP '^[0-9]+$' THEN
        RETURN FALSE;
    END IF;

    -- Separar los 8 números y pasar la letra final a mayúscula
    SET v_numero = CAST(LEFT(p_dni, 8) AS UNSIGNED);
    SET v_letra = UPPER(RIGHT(p_dni, 1));

    -- Calcular el módulo 23 y sacar la letra que corresponde en la cadena
    SET v_resto = v_numero MOD 23;
    SET v_letra_correcta = SUBSTRING(v_letras, v_resto + 1, 1);

    IF v_letra = v_letra_correcta THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END //
DELIMITER ;
