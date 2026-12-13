# GesReferee

## Miembros del grupo L8-AM-G6

1. Bardín Díaz, Simón
2. Fernández Vallejo, Rubén
3. Braulio Reyes, Abel


## 1. Introducción al problema

El comité de árbitros de baloncesto organiza el arbitraje de partidos de distintas categorías (Senior, Junior, Cadete, Infantil, Mini), géneros (Masculino, Femenino, Mixto) y competiciones (A, B, C). Cada partido necesita un equipo arbitral compuesto por varios árbitros con diferentes cargos (Principal, Auxiliar y Mesa).

Como usuarios estarán nuestros árbitros, a quienes designaremos y pagaremos, y nuestros administradores, encargados de las designaciones, la gestión del material y el control contable del comité.

Actualmente, las designaciones, los resultados, las incidencias y los pagos se gestionan mediante hojas de cálculo, mensajes por correo electrónico o Telegram e incluso en papel. Mediante hojas de cálculo los designadores organizan la jornada y la envían por correo o mensajería; al terminar, cada árbitro principal envía el resultado adjuntando las incidencias si las hubiera. Esta situación genera solapamientos o huecos sin cubrir en las designaciones, dificultad para que cada árbitro consulte sus partidos, errores en el cálculo de la contabilidad e incidencias sin seguimiento.

El objetivo es centralizar en una aplicación la gestión de árbitros, partidos, designaciones, incidencias, pedidos de material y nóminas, con acceso diferenciado según el rol (administrador o árbitro).


## 2. Glosario de términos

* **Árbitro auxiliar:** Miembro del equipo arbitral que asiste durante el desarrollo del encuentro.
* **Árbitro principal:** Máxima autoridad del equipo arbitral en un partido y único responsable autorizado para registrar el resultado final.
* **Cargo:** Rol específico que asume un árbitro (`Principal`, `Auxiliar` o `Mesa`).
* **Categoría:** Clasificación de los partidos (`Senior`, `Junior`, `Cadete`, `Infantil` y `Mini`).
* **Comité de árbitros:** Entidad organizadora encargada de gestionar el arbitraje.
* **Designación / Asignación:** Asignación formal de un árbitro a un partido específico con un cargo concreto.
* **Disponibilidad (franja de indisponibilidad):** Franjas de fecha y hora en las que un árbitro indica que **no** puede ser designado. Si no registra ninguna franja en un horario, se considera disponible.
* **Equipo arbitral:** Conjunto de árbitros asignados a un mismo partido.
* **Honorario (o Precio):** Importe económico fijado por el administrador al crear un partido.
* **Incidencia:** Registro formal de cualquier suceso destacable durante un encuentro.
* **Nómina:** Cuenta individual asociada a cada árbitro donde se acumula su saldo económico por los partidos arbitrados y finalizados.
* **Oficial de mesa:** Miembro del equipo arbitral encargado de las labores de control (acta, cronómetro y marcador).
* **Partido suspendido:** Estado de un encuentro que ha sido cancelado o aplazado y no contabiliza para resultados ni nóminas.


## 3. Visión general del sistema

### 3.1. Requisitos generales

Necesitamos un sistema que cumpla con los siguientes requisitos establecidos:

* Aplicación con autenticación y control de acceso por rol.
* Gestión de árbitros, partidos, designaciones, disponibilidades, resultados, incidencias, pedidos de material y nóminas.
* Consulta de partidos con filtros por categoría, género, competición, jornada y fecha.


### 3.2. Usuarios del sistema

Los usuarios del sistema serán los siguientes:

* **Administrador:** Gestor del comité; se encarga de gestionar usuarios, árbitros, partidos, designaciones, pedidos de material y consultar toda la contabilidad y las incidencias.
* **Árbitro:** Usuario con acceso al sistema; puede consultar sus partidos, gestionar sus franjas de indisponibilidad, realizar pedidos de material, registrar resultados (si es Principal) e incidencias de sus partidos, y consultar su nómina.


## 4. Catálogo de requisitos

### 4.1. Requisitos funcionales

#### R.F.01. Filtrar Partidos
Como usuario quiero filtrar los partidos por categoría, género, competición, jornada y fecha, y ver cuántos árbitros tiene designados cada uno, para encontrar rápidamente los que me interesan.
* Cada filtro, solo o combinado, devuelve únicamente los partidos que cumplen todas las condiciones.
* Se muestra el número de árbitros designados de cada partido, incluidos los que no tienen ninguno.
* Sin resultados se muestra un mensaje informativo.
* Se debe aplicar la regla de negocio R.N.05.

#### R.F.02. Consultar Partidos con Equipo Arbitral Incompleto
Como administrador quiero consultar los partidos no suspendidos que todavía no tienen cubiertos los tres cargos obligatorios (Principal, Auxiliar y al menos un oficial de Mesa), indicando qué cargos les faltan, para saber en qué partidos tengo que designar árbitros.
* Un partido sin ninguna designación aparece como incompleto con los 3 cargos pendientes.
* Un partido con Principal, Auxiliar y al menos un oficial de Mesa no aparece.
* Se deben aplicar las reglas de negocio R.N.06 y R.N.15.

#### R.F.03. Consultar Árbitros Candidatos para un Partido
Como administrador quiero consultar los árbitros que se pueden designar en un partido concreto para elegir a quién designar sin incumplir las reglas de negocio.
* Solo aparecen los árbitros activos (`activo = TRUE`), que no están ya designados en ese partido, que no tienen otro partido que se solape con él y que no han indicado indisponibilidad en esa franja.
* Un árbitro que no ha registrado ninguna franja se considera disponible.
* Se deben aplicar las reglas de negocio R.N.06, R.N.07, R.N.14 y R.N.20.

#### R.F.04. Consultar mis Partidos
Como árbitro quiero consultar los partidos que tengo asignados, con mi cargo, mis observaciones y el resultado si ya se ha registrado, para organizar mi agenda.
* Se listan solo los partidos donde el árbitro tiene designación.
* Se muestran fecha, lugar, equipos, cargo, observaciones y resultado (si lo tiene).
* Los partidos suspendidos aparecen marcados como suspendidos.
* Se deben aplicar las reglas de negocio R.N.13 y R.N.15.

#### R.F.05. Consultar Partidos Pendientes de Resultado
Como administrador quiero consultar los partidos que ya han comenzado, no están suspendidos y todavía no tienen resultado, junto con su árbitro principal, para reclamar los resultados que faltan.
* Si el partido no tiene principal designado aparece igualmente.
* Se deben aplicar las reglas de negocio R.N.09 y R.N.15.

#### R.F.06. Consultar Incidencias
Como administrador quiero consultar las incidencias de los partidos para hacer seguimiento y tomar decisiones.
* Se listan las incidencias con partido, fecha del partido, árbitro que la registró e informe descriptivo.
* Se puede filtrar por partido, categoría y fecha, y buscar un texto en el informe.
* Se muestran de la más reciente a la más antigua.
* Se debe aplicar la regla de negocio R.N.10.

#### R.F.07. Consultar Árbitros con Mayor Carga de Designaciones
Como administrador quiero consultar qué árbitro o árbitros tienen más designaciones en un periodo para repartir la carga de trabajo de forma equilibrada.
* Solo cuentan los partidos no suspendidos del periodo indicado.
* Si varios árbitros empatan con el máximo, se muestran todos.
* Se debe aplicar la regla de negocio R.N.15.

#### R.F.08. Consultar Agenda de un Árbitro
Como administrador quiero consultar en una única lista, ordenada por fecha y hora, los partidos designados y las franjas en las que no está disponible un árbitro, para ver sus compromisos antes de designarle.
* Los partidos suspendidos no aparecen.
* Un árbitro solo puede consultar su propia agenda.
* Se deben aplicar las reglas de negocio R.N.07 y R.N.13.

#### R.F.09. Consultar Árbitros Polivalentes
Como administrador quiero consultar los árbitros que han sido designados alguna vez como Principal, como Auxiliar y como oficial de Mesa para identificar a los que pueden cubrir cualquier vacante del equipo arbitral.
* Un árbitro al que le falta alguno de los tres cargos no aparece.
* No aparecen los árbitros de baja.
* Se deben aplicar las reglas de negocio R.N.06 y R.N.14.

#### R.F.10. Consultar Gasto del Comité por Categoría
Como administrador quiero consultar, por categoría y en un periodo, el número de partidos contabilizados, el gasto total y los honorarios mínimo, máximo y medio, mostrando solo las categorías cuyo gasto supera un presupuesto indicado, para controlar los costes del comité.
* Solo cuentan los partidos con resultado y no suspendidos del periodo indicado.
* El gasto de una categoría es la suma de los honorarios de todos los árbitros designados en sus partidos.
* Las categorías se muestran de mayor a menor gasto.
* Se deben aplicar las reglas de negocio R.N.11, R.N.12 y R.N.15.

#### R.F.11. Consultar Contabilidad
Como árbitro quiero consultar mi saldo acumulado en nómina y el desglose de partidos para conocer lo que se me debe.
* Se muestra el saldo acumulado y la lista de partidos que lo componen.
* Los partidos suspendidos o sin resultado no suman.
* Un árbitro solo ve su propia contabilidad.
* Se deben aplicar las reglas de negocio R.N.12, R.N.13 y R.N.15.

#### R.F.12. Consultar Contabilidad General
Como administrador quiero consultar la contabilidad de todos los árbitros para controlar los pagos del comité.
* Se muestra el saldo por árbitro y el resumen económico general (separando activos y dados de baja).
* Se puede filtrar por árbitro y por rango de fechas.
* La suma de totales individuales coincide con el total general.

#### R.F.13. Gestionar mi Disponibilidad
Como árbitro quiero registrar las franjas de fecha y hora en las que no puedo arbitrar para que el comité no me designe en ellas.
* Se puede crear una franja de indisponibilidad indicando fecha y hora de inicio (`inicio`), fecha y hora de fin (`fin`) y observaciones opcionales.
* La fecha y hora de fin debe ser posterior a la de inicio.
* Un árbitro puede modificar o eliminar sus registros de indisponibilidad, y solo los suyos.
* Se deben aplicar las reglas de negocio R.N.13 y R.N.19.

#### R.F.14. Consultar Disponibilidad de los Árbitros
Como administrador quiero consultar la disponibilidad de los árbitros para elegir a quién designar en cada partido.
* Se puede filtrar por fecha o rango de fechas y ver qué árbitros activos están disponibles.
* Los árbitros con una franja de indisponibilidad o con otra designación en esa franja aparecen como no disponibles.
* Se deben aplicar las reglas de negocio R.N.07 y R.N.13.

#### R.F.15. Consultar y Gestionar Pedidos de los Árbitros
Como administrador quiero consultar y resolver los pedidos de material de los árbitros para saber quién ha pedido ropa o equipamiento, cuál ha pedido y si ya ha sido gestionado.
* Se puede filtrar por estado (`resuelto` / pendiente) y por tipo de producto.
* Al marcar un pedido como resuelto se registra el administrador que lo gestionó.


### 4.1.1. Requisitos de información

#### R.I.01. Información de usuario
Como administrador quiero almacenar los datos de acceso de cada usuario para autenticarlos.
* Se almacenan `email` (único), `contraseña` y `activo` (booleano, verdadero por defecto).
* Un usuario es Administrador o Árbitro; el Administrador tiene un atributo `rol`.

#### R.I.02. Información de árbitro
Como administrador quiero almacenar los datos personales y de contacto de cada árbitro para gestionarlo.
* Se almacenan `nombreCompleto`, `dni` (único), `ciudad` y `telefono` (único, 9 dígitos).
* Cada árbitro está asociado a un único usuario.

#### R.I.03. Información de partido
Como administrador quiero almacenar los datos de cada partido para planificarlo y arbitrarlo.
* Se almacenan: identificador (`id`), `categoria`, `competicion`, `genero`, `jornada`, `lugar`, `fecha` (y hora), `equipoLocal`, `equipoVisitante`, `suspendido` (booleano, falso por defecto) y `precio`.
* El resultado se almacena aparte (R.I.08) y no existe hasta que se juega el partido.

#### R.I.04. Información de asignación
Como administrador quiero almacenar la designación de un árbitro en un partido para saber quién arbitra y con qué función.
* Se almacenan el árbitro, el partido, el `cargo` y las `observaciones` (opcionales).
* Un partido puede tener varias designaciones y un árbitro varias.
* La pareja árbitro–partido es única.

#### R.I.05. Información de incidencia
Como árbitro quiero almacenar el informe de una incidencia para dejar constancia de lo ocurrido.
* Se almacenan el `informe` (descripción), el `partidoId` al que pertenece (único) y el `arbitroId` del autor que la registra.

#### R.I.06. Información de nóminas
Como administrador quiero almacenar la nómina de cada árbitro para controlar los pagos.
* Cada árbitro tiene una única fila asociada en `Nominas` con su `saldo` acumulado (no negativo).
* El saldo se actualiza automáticamente al registrar el resultado de cada partido no suspendido en el que ha sido designado.

#### R.I.07. Información de valores enumerados
Como administrador quiero que ciertos campos tomen valores cerrados para evitar datos incoherentes.
* **Categoría:** `Senior`, `Junior`, `Cadete`, `Infantil`, `Mini`.
* **Competición:** `A`, `B`, `C`.
* **Género:** `Masculino`, `Femenino`, `Mixto`.
* **Cargo:** `Principal`, `Auxiliar`, `Mesa`.
* **Producto (Pedidos):** `Camiseta`, `Pantalones`, `Chaqueta`, `Silbato`.
* **Talla (Pedidos):** `XS`, `S`, `M`, `L`, `XL`, `Sin Talla`.

#### R.I.08. Información de resultado
Como árbitro quiero almacenar el resultado de un partido para dejar constancia de su marcador.
* Se almacenan `puntosLocal`, `puntosVisitante` y `partidoId`.
* Cada resultado pertenece a un único partido y un partido tiene como máximo un resultado.

#### R.I.09. Información de disponibilidad
Como árbitro quiero almacenar mis franjas de indisponibilidad para que el comité las tenga en cuenta al designar.
* Se almacenan fecha y hora de `inicio`, fecha y hora de `fin`, `observaciones` (opcional) y `arbitroId`.
* Cada registro pertenece a un único árbitro y un árbitro puede tener varios.


### 4.1.2. Reglas de negocio

#### R.N.01. Email único.
Como administrador, quiero que cada usuario tenga un email único, aportado por él mismo y no asignado por el comité, para identificar sin confusión a cada persona al iniciar sesión.
* Prueba: no se puede crear un usuario con un email ya registrado.
* Prueba: se rechaza un email con formato incorrecto (por ejemplo, sin `@`).

#### R.N.02. Contraseña segura.
Como administrador, quiero que la contraseña tenga al menos 8 caracteres.
* Prueba: una contraseña de menos de 8 caracteres se rechaza.

#### R.N.03. Gestión de usuarios.
Como administrador, quiero ser quien cree y dé de baja a los usuarios y quien modifique su DNI, nombre completo y ciudad, mientras que cada árbitro solo pueda modificar su contraseña, teléfono y email, para que el comité controle quién accede al sistema y nadie pueda alterar su identidad ni descuadrar los pagos.
* Prueba: un árbitro que intenta crear o dar de baja a un usuario recibe un error de permisos.
* Prueba: un árbitro puede cambiar su contraseña, su teléfono y su email.
* Prueba: un árbitro que intenta cambiar su DNI, nombre o ciudad recibe un error de permisos.
* Prueba: un árbitro no puede poner un email que ya pertenece a otro usuario.

#### R.N.04. DNI único y válido.
Como administrador, quiero que el DNI de un árbitro sea único, con 8 dígitos y letra de control correcta (módulo 23), para evitar duplicados que afecten a los pagos.
* Prueba: se rechaza un DNI que ya está registrado en otro árbitro.
* Prueba: se rechaza un DNI con más o menos de 8 dígitos.
* Prueba: se rechaza un DNI cuya letra no corresponde a sus números.
* Prueba: un DNI correcto y no repetido se acepta.

#### R.N.05. Partidos válidos.
Como administrador, quiero que todo partido tenga fecha y hora, lugar, jornada positiva, equipo local, equipo visitante, categoría (`Senior`, `Junior`, `Cadete`, `Infantil`, `Mini`), género (`Masculino`, `Femenino`, `Mixto`) y competición (`A`, `B`, `C`), que los dos equipos sean distintos y que no haya dos partidos no suspendidos en el mismo lugar con horarios solapados (se estima una duración de 2 horas), sea cual sea su categoría o género, para poder filtrar, designar y pagar sin conflictos de instalaciones.
* Prueba: no se puede crear un partido sin alguno de esos datos.
* Prueba: se rechaza un partido cuyo equipo local y visitante son el mismo.
* Prueba: se rechaza un partido en el mismo lugar, fecha y hora que otro.
* Prueba: se rechaza un partido en el mismo lugar que empiece dentro de las 2 horas de otro (por ejemplo, 10:00 y 11:00).
* Prueba: se acepta un partido en el mismo lugar que empiece cuando el anterior ya ha terminado (10:00 y 12:00).
* Prueba: se acepta un partido a la misma fecha y hora en un lugar distinto.

#### R.N.06. Composición del equipo arbitral.
Como administrador, quiero que un partido solo se considere completo cuando tenga un árbitro `Principal`, un `Auxiliar` y al menos un oficial de `Mesa` (con un máximo de 1 Principal, 1 Auxiliar y hasta 4 oficiales de Mesa), y que cada árbitro tenga un único cargo en el mismo partido, para evitar partidos sin cubrir y que nadie figure con dos cargos y cobre dos veces.
* Prueba: un partido con Principal y Auxiliar pero sin Mesa aparece como "incompleto".
* Prueba: un partido con Principal, Auxiliar y 1 o más oficiales de Mesa (hasta 4) aparece como "completo".
* Prueba: se rechaza asignar un segundo cargo al mismo árbitro en el mismo partido.
* Prueba: se rechaza designar un segundo Principal, un segundo Auxiliar o un quinto oficial de Mesa en el mismo partido.

#### R.N.07. Sin solapamientos y respeto de la disponibilidad.
Como administrador, quiero que un árbitro no pueda ser designado en dos partidos cuyos horarios se solapen (se estima una duración de 2 horas más 30 minutos de margen de desplazamiento: 150 minutos) ni en una franja en la que haya indicado que no está disponible, para evitar los solapamientos de las hojas de cálculo y no designar a quien no puede acudir. Si el árbitro no ha indicado nada, se le considera disponible.
* Prueba: con un partido a las 10:00, se rechaza designarlo a las 11:00 y a las 12:15.
* Prueba: con un partido a las 10:00, se acepta designarlo a las 12:30.
* Prueba: se rechaza designar a un árbitro en una franja marcada como no disponible.
* Prueba: se acepta designar a un árbitro que no ha registrado ninguna disponibilidad.

#### R.N.08. Designaciones solo por el administrador.
Como administrador, quiero ser el único que cree, modifique o anule designaciones, mientras que los árbitros solo las consultan, para mantener un criterio único.
* Prueba: un árbitro que intenta crear, modificar o anular una designación recibe un error de permisos.
* Prueba: el administrador puede crear, modificar y anular designaciones.

#### R.N.09. Registro del resultado.
Como administrador, quiero que solo el árbitro principal designado en un partido registre su resultado, una única vez, después de la hora de inicio y solo si el partido no está suspendido, y que solo yo pueda corregirlo, para tener un origen fiable del resultado.
* Prueba: un auxiliar o un oficial de mesa no puede registrar el resultado.
* Prueba: el principal no puede registrarlo antes de la hora de inicio ni por segunda vez.
* Prueba: no se puede registrar el resultado de un partido suspendido ni con puntos negativos.
* Prueba: el principal puede registrarlo una vez iniciado el partido, y solo el administrador puede corregirlo después.

#### R.N.10. Incidencias.
Como administrador, quiero que las incidencias de un partido solo las registren los árbitros designados en él, con un informe obligatorio y un máximo de una incidencia por partido, para que todo lo ocurrido quede centralizado y el comité pueda revisarlo.
* Prueba: un árbitro no designado en el partido no puede registrar una incidencia.
* Prueba: se rechaza una incidencia sin informe o con texto vacío.
* Prueba: se rechaza una segunda incidencia en un partido que ya tiene una.
* Prueba: un árbitro designado puede registrar la incidencia de su partido.

#### R.N.11. Precio del partido.
Como administrador, quiero que cada partido tenga un precio fijado por mí al crearlo, no negativo, y que ese precio sea el honorario de cada árbitro designado en él, para que el pago no dependa de cálculos manuales.
* Prueba: no se puede crear un partido sin precio.
* Prueba: se rechaza un precio negativo.
* Prueba: un árbitro designado ve el precio de su partido.

#### R.N.12. Salario del árbitro.
Como administrador, quiero que el saldo en la nómina de cada árbitro se actualice automáticamente sumando los precios de los partidos que ha arbitrado al registrarse su resultado, sin contar los suspendidos, y que no se modifique arbitrariamente a mano, para evitar errores de cálculo.
* Prueba: un árbitro con dos partidos con resultado, de 30 € y 40 €, tiene un saldo de 70 €.
* Prueba: un partido sin resultado no suma al saldo.
* Prueba: un partido suspendido no suma al saldo.
* Prueba: la función `calcular_salario_arbitro` permite verificar que el histórico coincide con el saldo acumulado.

#### R.N.13. Visibilidad de datos.
Como árbitro, quiero ver y gestionar solo mis propios datos (partidos, disponibilidad y nómina), mientras que el administrador accede a todo, para proteger la privacidad económica y personal.
* Prueba: al consultar la contabilidad de otro árbitro, el sistema deniega el acceso.
* Prueba: un árbitro no puede modificar la disponibilidad de otro árbitro.
* Prueba: el administrador puede consultar los datos de todos los árbitros.

#### R.N.14. Baja lógica.
Como administrador, quiero que la baja de un usuario no borre sus datos (marcando `activo = FALSE`), que el usuario de baja no pueda iniciar sesión y que no se pueda dar de baja a un árbitro con designaciones futuras sin reasignarlas antes, para conservar el historial y no dejar partidos huérfanos.
* Prueba: tras dar de baja a un árbitro, sus partidos y su nómina siguen consultables por el administrador.
* Prueba: un usuario de baja no puede iniciar sesión.
* Prueba: dar de baja a un árbitro con un partido futuro no suspendido se rechaza hasta reasignarlo.

#### R.N.15. Partidos suspendidos.
Como administrador, quiero poder marcar un partido como suspendido, de modo que no admita resultado ni cuente para la nómina, aunque conserve sus designaciones por si se reprograma, para no pagar partidos que no se han jugado.
* Prueba: solo el administrador puede marcar un partido como suspendido.
* Prueba: un partido suspendido rechaza el registro de resultado.
* Prueba: un partido suspendido no suma a la nómina de los árbitros.
* Prueba: el árbitro sigue viendo el partido en su lista, marcado como suspendido.

#### R.N.16. Precio inalterable tras contabilizar el partido.
Como administrador, quiero que no se pueda cambiar el precio de un partido que ya tiene resultado, para que la nómina de los árbitros no quede descuadrada con efecto retroactivo.
* Prueba: se rechaza modificar el precio de un partido con resultado.

#### R.N.17. Designaciones inalterables tras contabilizar el partido.
Como administrador, quiero que no se pueda modificar ni eliminar una designación de un partido que ya tiene resultado, para conservar el historial de quién arbitró cada partido y no descuadrar los pagos.
* Prueba: se rechaza cambiar el cargo o eliminar una designación de un partido con resultado.

#### R.N.18. No se puede suspender un partido con resultado.
Como administrador, quiero que no se pueda suspender un partido que ya tiene resultado registrado.
* Prueba: al intentar suspender un partido con resultado, salta un error.

#### R.N.19. Disponibilidades sin solapamiento.
Como árbitro, quiero que mis franjas de indisponibilidad no se puedan solapar entre sí y que la fecha/hora de fin sea siempre posterior a la de inicio, para evitar registros incoherentes.
* Prueba: se rechaza crear una franja cuya hora de fin sea menor o igual que la de inicio.
* Prueba: se rechaza crear una franja que se solape con otra del mismo árbitro.

#### R.N.20. Árbitros de baja no designables.
Como administrador, quiero que no se pueda designar a un árbitro de baja (`activo = FALSE`), para no asignar partidos a quien ya no puede acceder al sistema.
* Prueba: se rechaza designar a un árbitro cuyo usuario está de baja.

#### R.N.21. Incidencias solo desde el inicio del partido.
Como administrador, quiero que una incidencia solo se pueda registrar a partir de la hora de inicio del partido, para que recoja sucesos del encuentro y no previsiones.
* Prueba: se rechaza registrar una incidencia en un partido que todavía no ha empezado.

#### R.N.22. Los pedidos deben estar completos.
Como administrador, quiero que en un pedido aparezcan obligatoriamente el producto, la talla (o `Sin Talla` cuando no aplique) y las unidades (al menos 1), para que no haya pedidos incompletos.
* Prueba: se rechaza registrar un pedido al que le falte algún dato obligatorio o con unidades menores que 1.


### 4.2. Requisitos no funcionales

#### R.N.F.01. Seguridad de acceso
Como administrador, quiero que el acceso al sistema sea solo con email y contraseña, que la sesión se cierre tras 30 minutos de inactividad, que la cuenta se bloquee temporalmente tras 5 intentos fallidos y que cada acción se compruebe según el rol en el servidor, y no solo ocultando botones, para que nadie acceda a datos que no le corresponden.

#### R.N.F.02. Protección de datos personales
Como administrador, quiero que los datos personales (DNI, email y teléfono) se traten conforme a las leyes del Reglamento General de Protección de Datos y solo los vea quien los necesite, para cumplir la ley y proteger a los árbitros.

#### R.N.F.03. Usabilidad y uso en móvil
Como árbitro, quiero que la interfaz se adapte al móvil y que consultar mis partidos o registrar un resultado lleve menos de 1 minuto, para poder usarla desde el pabellón.

#### R.N.F.04. Rendimiento
Como administrador, quiero que las consultas y los listados respondan en menos de 2 segundos con 50 usuarios a la vez, para que el sistema siga siendo ágil cuando se publican las designaciones.

#### R.N.F.05. Compatibilidad y localización
Como árbitro, quiero que el sistema funcione en Chrome, Firefox, Edge y Safari sin instalar nada, con la interfaz en español, las fechas en formato dd/mm/aaaa y los importes en euros, para usarlo desde cualquier dispositivo.

#### R.N.F.06. Integridad de los datos
Como administrador, quiero que las operaciones importantes (alta de árbitro, designación de equipo arbitral, reprogramación y registro de resultado con pago) se ejecuten de forma transaccional (enteras o nada), y que los importes se guarden con 2 decimales exactos, para evitar datos a medias y errores de cálculo.

#### R.N.F.07. Copias de seguridad
Como administrador, quiero una copia de seguridad diaria que se pueda recuperar en un máximo de 24 horas, para no perder resultados ni contabilidad.

![Mapa de Historias de Usuario](img/mapa_historias_usuario.png)


## 5. Modelo conceptual

### 5.1. Diagramas de clases UML

![Modelado Conceptual](img/modelo_conceptual.jpg)

### 5.2. Escenarios de prueba

![](img/escenario_E1.png)
![](img/escenario_E2.png)
![](img/escenario_E3.png)
![](img/escenario_E4.png)
![](img/escenario_E5.png)
![](img/escenario_E6.png)


## 6. Matrices de trazabilidad

- Matriz de trazabilidad entre los elementos del modelo conceptual y los requisitos.

|       | Usuario | Administrador | Árbitro | Disponibilidad | Nómina | Partido | Asignación | Incidencia | Resultado | Pedido | Categoría | Competición | Género | Cargo | Producto | Talla |
|:------|:--------|:--------------|:--------|:---------------|:-------|:--------|:-----------|:-----------|:----------|:-------|:----------|:------------|:-------|:------|:---------|:------|
| RI-01 | X       | X             |         |                |        |         |            |            |           |        |           |             |        |       |          |       |
| RI-02 | X       |               | X       |                |        |         |            |            |           |        |           |             |        |       |          |       |
| RI-03 |         |               |         |                |        | X       |            |            |           |        | X         | X           | X      |       |          |       |
| RI-04 |         |               | X       |                |        | X       | X          |            |           |        |           |             |        | X     |          |       |
| RI-05 |         |               | X       |                |        | X       |            | X          |           |        |           |             |        |       |          |       |
| RI-06 |         |               | X       |                | X      |         |            |            |           |        |           |             |        |       |          |       |
| RI-07 |         |               |         |                |        |         |            |            |           |        | X         | X           | X      | X     | X        | X     |
| RI-08 |         |               |         |                |        | X       |            |            | X         |        |           |             |        |       |          |       |
| RI-09 |         |               | X       | X              |        |         |            |            |           |        |           |             |        |       |          |       |
| RF-01 |         |               |         |                |        | X       | X          |            |           |        | X         | X           | X      |       |          |       |
| RF-02 |         |               |         |                |        | X       | X          |            |           |        |           |             |        | X     |          |       |
| RF-03 | X       |               | X       | X              |        | X       | X          |            |           |        |           |             |        |       |          |       |
| RF-04 |         |               | X       |                |        | X       | X          |            | X         |        |           |             |        | X     |          |       |
| RF-05 |         |               | X       |                |        | X       | X          |            | X         |        |           |             |        | X     |          |       |
| RF-06 |         |               | X       |                |        | X       |            | X          |           |        | X         |             |        |       |          |       |
| RF-07 |         |               | X       |                |        | X       | X          |            |           |        |           |             |        |       |          |       |
| RF-08 |         |               | X       | X              |        | X       | X          |            |           |        |           |             |        |       |          |       |
| RF-09 | X       |               | X       |                |        |         | X          |            |           |        |           |             |        | X     |          |       |
| RF-10 |         |               | X       |                |        | X       | X          |            | X         |        | X         |             |        |       |          |       |
| RF-11 |         |               | X       |                | X      | X       | X          |            | X         |        |           |             |        |       |          |       |
| RF-12 |         |               | X       |                | X      | X       | X          |            | X         |        |           |             |        |       |          |       |
| RF-13 |         |               | X       | X              |        |         |            |            |           |        |           |             |        |       |          |       |
| RF-14 |         |               | X       | X              |        | X       | X          |            |           |        |           |             |        |       |          |       |
| RF-15 |         | X             | X       |                |        |         |            |            |           | X      |           |             |        |       | X        | X     |
| RN-01 | X       |               |         |                |        |         |            |            |           |        |           |             |        |       |          |       |
| RN-02 | X       |               |         |                |        |         |            |            |           |        |           |             |        |       |          |       |
| RN-03 | X       | X             | X       |                |        |         |            |            |           |        |           |             |        |       |          |       |
| RN-04 |         |               | X       |                |        |         |            |            |           |        |           |             |        |       |          |       |
| RN-05 |         |               |         |                |        | X       |            |            |           |        | X         | X           | X      |       |          |       |
| RN-06 |         |               | X       |                |        | X       | X          |            |           |        |           |             |        | X     |          |       |
| RN-07 |         |               | X       | X              |        | X       | X          |            |           |        |           |             |        |       |          |       |
| RN-08 |         | X             |         |                |        |         | X          |            |           |        |           |             |        |       |          |       |
| RN-09 |         |               | X       |                |        | X       | X          |            | X         |        |           |             |        | X     |          |       |
| RN-10 |         |               | X       |                |        | X       | X          | X          |           |        |           |             |        |       |          |       |
| RN-11 |         |               |         |                |        | X       | X          |            |           |        |           |             |        |       |          |       |
| RN-12 |         |               | X       |                | X      | X       | X          |            | X         |        |           |             |        |       |          |       |
| RN-13 |         | X             | X       | X              | X      | X       |            |            |           |        |           |             |        |       |          |       |
| RN-14 | X       |               | X       |                |        | X       | X          |            |           |        |           |             |        |       |          |       |
| RN-15 |         | X             |         |                | X      | X       | X          |            | X         |        |           |             |        |       |          |       |
| RN-16 |         |               |         |                |        | X       |            |            | X         |        |           |             |        |       |          |       |
| RN-17 |         |               |         |                |        | X       | X          |            | X         |        |           |             |        | X     |          |       |
| RN-18 |         | X             |         |                |        | X       |            |            | X         |        |           |             |        |       |          |       |
| RN-19 |         |               | X       | X              |        |         |            |            |           |        |           |             |        |       |          |       |
| RN-20 | X       |               | X       |                |        |         | X          |            |           |        |           |             |        |       |          |       |
| RN-21 |         |               |         |                |        | X       |            | X          |           |        |           |             |        |       |          |       |
| RN-22 |         |               |         |                |        |         |            |            |           | X      |           |             |        |       | X        | X     |

-- fin entregable 2 --


## 7. Modelo relacional en 3FN

* Relaciones obtenidas al aplicar la transformación del modelo conceptual e implementadas en `Creación Tablas.sql`.

```mermaid
erDiagram
    USUARIOS ||--o| ADMINISTRADORES : "es"
    USUARIOS ||--o| ARBITROS : "es"
    ARBITROS ||--|| NOMINAS : "tiene"
    ARBITROS ||--o{ ASIGNACIONES : "es designado en"
    PARTIDOS ||--o{ ASIGNACIONES : "tiene"
    ARBITROS ||--o{ DISPONIBILIDADES : "registra"
    ARBITROS ||--o{ PEDIDOS : "realiza"
    ADMINISTRADORES ||--o{ PEDIDOS : "gestiona"
    PARTIDOS ||--o| RESULTADOS : "termina en"
    PARTIDOS ||--o| INCIDENCIAS : "sufre"
    ARBITROS ||--o{ INCIDENCIAS : "redacta"
```

```
Usuarios (id, email, contraseña, activo)
PK (id)
AK (email)

Administradores (id, rol, usuarioId)
PK (id)
AK (usuarioId)
FK (usuarioId)/Usuarios [ON DELETE CASCADE, ON UPDATE CASCADE]

Arbitros (id, nombreCompleto, dni, ciudad, telefono, usuarioId)
PK (id)
AK (dni)
AK (telefono)
AK (usuarioId)
FK (usuarioId)/Usuarios [ON DELETE CASCADE, ON UPDATE CASCADE]

Disponibilidades (id, inicio, fin, observaciones, arbitroId)
PK (id)
FK (arbitroId)/Arbitros [ON DELETE RESTRICT, ON UPDATE RESTRICT]

Nominas (id, arbitroId, saldo)
PK (id)
AK (arbitroId)
FK (arbitroId)/Arbitros [ON DELETE RESTRICT, ON UPDATE RESTRICT]

Pedidos (id, producto, talla, unidades, comentario, arbitroId, resuelto, administradorId)
PK (id)
FK (arbitroId)/Arbitros [ON DELETE RESTRICT, ON UPDATE RESTRICT]
FK (administradorId)/Administradores [ON DELETE SET NULL, ON UPDATE SET NULL]

Partidos (id, categoria, competicion, genero, jornada, lugar, fecha, equipoLocal, equipoVisitante, suspendido, precio)
PK (id)

Incidencias (id, informe, partidoId, arbitroId)
PK (id)
AK (partidoId)
FK (partidoId)/Partidos [ON DELETE CASCADE, ON UPDATE CASCADE]
FK (arbitroId)/Arbitros [ON DELETE RESTRICT, ON UPDATE RESTRICT]

Resultados (id, puntosLocal, puntosVisitante, partidoId)
PK (id)
AK (partidoId)
FK (partidoId)/Partidos [ON DELETE CASCADE, ON UPDATE CASCADE]

Asignaciones (id, cargo, observaciones, arbitroId, partidoId)
PK (id)
AK (arbitroId, partidoId)
FK (arbitroId)/Arbitros
FK (partidoId)/Partidos
```

Restricciones declarativas de atributos:

* **Usuarios:** `email` `UNIQUE NOT NULL`; `contraseña` `NOT NULL CHECK(CHAR_LENGTH(contraseña) >= 8)` (RN-02); `activo` `BOOLEAN NOT NULL DEFAULT TRUE` (RN-14).
* **Administradores:** `rol` `NOT NULL`; `usuarioId` `UNIQUE NOT NULL`.
* **Arbitros:** `nombreCompleto` y `ciudad` `NOT NULL`; `dni` `UNIQUE NOT NULL` (RN-04); `telefono` `INT UNIQUE NOT NULL CHECK(LENGTH(telefono) = 9)`; `usuarioId` `UNIQUE NOT NULL`.
* **Disponibilidades:** `inicio`, `fin` (`DATETIME`) y `arbitroId` `NOT NULL`; `observaciones` opcional.
* **Nominas:** `arbitroId` `UNIQUE NOT NULL`; `saldo` `DECIMAL(10,2) NOT NULL CHECK(saldo >= 0)`.
* **Pedidos:** `producto` `ENUM('Camiseta', 'Pantalones', 'Chaqueta', 'Silbato') NOT NULL`; `talla` `ENUM('XS', 'S', 'M', 'L', 'XL', 'Sin Talla') NOT NULL`; `unidades` `INT NOT NULL CHECK(unidades >= 1)` (RN-22); `comentario` opcional; `resuelto` `BOOLEAN NOT NULL DEFAULT FALSE`; `arbitroId` `NOT NULL`; `administradorId` opcional (se rellena al resolver el pedido).
* **Partidos:** `categoria` `ENUM('Senior', 'Junior', 'Cadete', 'Infantil', 'Mini') NOT NULL`; `competicion` `ENUM('A', 'B', 'C') NOT NULL`; `genero` `ENUM('Masculino', 'Femenino', 'Mixto') NOT NULL`; `jornada` `INT CHECK(jornada > 0)`; `lugar`, `fecha`, `equipoLocal`, `equipoVisitante` y `precio` `NOT NULL`; `suspendido` `BOOLEAN NOT NULL DEFAULT FALSE` (RN-15).
* **Incidencias:** `informe` `TEXT NOT NULL` (RN-10); `partidoId` `UNIQUE NOT NULL` (máximo una incidencia por partido); `arbitroId` `NOT NULL`.
* **Resultados:** `puntosLocal` y `puntosVisitante` `INT NOT NULL CHECK(>= 0)` (RN-09); `partidoId` `UNIQUE NOT NULL` (máximo un resultado por partido).
* **Asignaciones:** `cargo` `ENUM('Principal', 'Auxiliar', 'Mesa') NOT NULL`; `observaciones` opcional; `UNIQUE(arbitroId, partidoId)` (RN-06).

Notas de la transformación:

* **Nóminas:** Se materializa en la tabla `Nominas` con relación 1 a 1 respecto a `Arbitros` (`arbitroId UNIQUE`). Se inicializa a `0.00` en el alta transaccional del árbitro (`crear_arbitro`) y se actualiza automáticamente al registrar resultados (`registrar_resultado_y_pagar`), pudiendo auditarse su histórico mediante la función `calcular_salario_arbitro` (RN-12).
* **Asignaciones:** Procede de la asociación muchos a muchos entre `Arbitros` y `Partidos`. Se añade una clave subrogada `id` para simplificar operaciones como `reasignar_asignacion` y se mantiene la clave alternativa `UNIQUE(arbitroId, partidoId)` para impedir que un árbitro tenga dos cargos en el mismo partido. No se impone `UNIQUE(partidoId, cargo)` porque un mismo partido admite varios oficiales de `Mesa` (hasta 4, controlado por trigger junto al límite de 1 `Principal` y 1 `Auxiliar`).
* **Disponibilidades:** Almacena únicamente franjas de no disponibilidad (`inicio` y `fin` en formato `DATETIME`), asumiendo que cualquier franja sin registro implica disponibilidad del árbitro (RN-07).
* **Resultados e Incidencias:** Ambas mantienen multiplicidad 1 a 0..1 con `Partidos`, garantizada de forma declarativa mediante la restricción `UNIQUE` sobre `partidoId`.
* **Pedidos:** Incorpora los campos `resuelto` y `administradorId` para llevar la trazabilidad de qué administrador gestionó cada solicitud (mediante el procedimiento `marcar_pedido_resuelto`).
* **Enumeraciones:** Se implementan con `ENUM` nativo de MariaDB al ser dominios cerrados y pequeños.
* **Restricciones no declarativas:** Los solapamientos horarios de partidos, designaciones y disponibilidades, la validación de DNI, el control de bajas con partidos futuros, las restricciones de cargos, el momento de registro de resultados/incidencias y la inalterabilidad tras contabilizar un partido se garantizan mediante triggers (`Triggers.sql`), funciones (`Funciones.sql`) y procedimientos transaccionales (`Procedimientos2.sql`).
* **3FN:** Todas las relaciones están en Tercera Forma Normal: los atributos no clave dependen funcionalmente y de forma completa de la clave primaria `id` (y de sus claves candidatas), sin grupos repetitivos ni dependencias transitivas.


## 7.1. Justificación de la estrategia de transformación de jerarquías

Justificación de la relación disjunta y completa de `Usuarios` (`Administradores`, `Arbitros`):

Al tratarse de una jerarquía completa (todo usuario es Administrador o Árbitro) y disjunta, existían tres opciones clásicas: tabla única, tabla solo por subclase o tabla por superclase y subclase. Con una tabla única, los atributos específicos (`dni`, `nombreCompleto`, `ciudad`, `telefono` frente a `rol`) quedarían a `NULL` en gran parte de las filas. Con tablas solo por subclase, la unicidad del `email` (RN-01), el inicio de sesión y la baja lógica (`activo`, RN-14) quedarían duplicados y obligarían a mantener lógica extra entre dos tablas.

Por ello se ha optado por una tabla para la superclase (`Usuarios`, con `id`, `email`, `contraseña` y `activo`) y una tabla por cada subclase (`Administradores` y `Arbitros`), cada una con su propia clave primaria subrogada `id` y una clave ajena `usuarioId UNIQUE NOT NULL` referenciando a `Usuarios(id)` con `ON DELETE CASCADE ON UPDATE CASCADE`. Así se evitan nulos derivados de la jerarquía y se centralizan el acceso, el email único y la baja lógica en un único lugar, a cambio de realizar un `JOIN` al consultar el perfil completo.


## 8. Matriz de trazabilidad MC/SQL

Relación entre los elementos del modelo SQL (tablas, restricciones declarativas, triggers, funciones y procedimientos) y las entidades y reglas de negocio del modelo conceptual:

| Elemento SQL | Entidad / Tabla afectada | Reglas de negocio / Requisitos cubiertos |
|:-------------|:-------------------------|:-----------------------------------------|
| `Usuarios` (`UNIQUE email`, `CHECK contraseña >= 8`, `activo`) | Usuario | RI-01, RN-01, RN-02, RN-14 |
| `Administradores` (`UNIQUE usuarioId`, FK) | Administrador | RI-01, RN-03, RN-08 |
| `Arbitros` (`UNIQUE dni`, `UNIQUE telefono`, `CHECK LENGTH = 9`, `UNIQUE usuarioId`) | Árbitro | RI-02, RN-03, RN-04 |
| `Disponibilidades` (FK `arbitroId`) | Disponibilidad | RI-09, RF-13, RF-14, RN-07, RN-19 |
| `Nominas` (`UNIQUE arbitroId`, `CHECK saldo >= 0`) | Nómina | RI-06, RF-11, RF-12, RN-12 |
| `Pedidos` (`ENUM producto`, `ENUM talla`, `CHECK unidades >= 1`, `resuelto`, FKs) | Pedido, Producto, Talla | RI-07, RF-15, RN-22 |
| `Partidos` (`ENUM categoria/competicion/genero`, `CHECK jornada > 0`, `suspendido`) | Partido, Categoría, Competición, Género | RI-03, RI-07, RF-01, RN-05, RN-11, RN-15 |
| `Incidencias` (`UNIQUE partidoId`, `informe NOT NULL`, FKs) | Incidencia | RI-05, RF-06, RN-10, RN-21 |
| `Resultados` (`UNIQUE partidoId`, `CHECK puntos >= 0`, FK) | Resultado | RI-08, RN-09 |
| `Asignaciones` (`ENUM cargo`, `UNIQUE(arbitroId, partidoId)`, FKs) | Asignación, Cargo | RI-04, RI-07, RN-06 |
| Trigger `validar_partido` (`BEFORE INSERT ON Partidos`) | Partido | RN-05, RN-11 |
| Trigger `validar_asignacion` (`BEFORE INSERT ON Asignaciones`) | Asignación, Árbitro, Partido, Disponibilidad | RN-06, RN-07, RN-20 |
| Trigger `eliminar_asignacion_finalizada` (`BEFORE DELETE ON Asignaciones`) | Asignación, Resultado | RN-17 |
| Trigger `validar_incidencia` (`BEFORE INSERT ON Incidencias`) | Incidencia, Partido, Asignación | RN-10, RN-21 |
| Trigger `validar_baja_arbitro` (`BEFORE UPDATE ON Usuarios`) | Usuario, Árbitro, Asignación, Partido | RN-14 |
| Trigger `validar_disponibilidad` (`BEFORE INSERT ON Disponibilidades`) | Disponibilidad | RF-13, RN-19 |
| Trigger `validar_resultado` (`BEFORE INSERT ON Resultados`) | Resultado, Partido | RN-09, RN-15 |
| Trigger `actualizacion_partido` (`BEFORE UPDATE ON Partidos`) | Partido, Resultado | RN-16, RN-18 |
| Función `validar_dni` | Árbitro | RN-04 |
| Función `calcular_salario_arbitro` | Nómina, Asignación, Partido, Resultado | RF-11, RN-12, RN-15 |
| Funciones `equipo_arbitral_completo`, `es_arbitro_polivalente`, `es_arbitro_activo`, `partido_tiene_resultado`, `ganador_partido`, `contar_partidos_arbitro`, `total_unidades_pedidas` | Partido, Asignación, Árbitro, Resultado, Pedido | RF-02, RF-09, RF-15, RN-06, RN-09, RN-14, RN-16, RN-20 |
| Funciones `arbitrosDisponiblesFecha`, `clasificacionLiga`, `fichaTecnicaPartido`, `cargosPartido` | Árbitro, Disponibilidad, Partido, Resultado, Asignación, Incidencia | RF-01, RF-04, RF-14 |
| Procedimiento `crear_arbitro` | Usuario, Árbitro, Nómina | RN-01, RN-02, RN-04, RNF-06 |
| Procedimiento `registrar_resultado_y_pagar` | Resultado, Nómina, Asignación, Partido | RN-09, RN-12, RNF-06 |
| Procedimiento `marcar_pedido_resuelto` | Pedido, Administrador | RF-15, RN-22 |
| Procedimiento `actualizar_perfil_arbitro` | Usuario, Árbitro | RN-03, RN-14 |
| Procedimiento `reprogramar_partido` | Partido, Asignación, Disponibilidad, Resultado | RN-05, RN-07, RN-15, RNF-06 |
| Procedimientos `asignar_equipo_arbitral`, `reasignar_asignacion` | Asignación, Partido, Árbitro | RN-06, RN-07, RN-17, RN-20, RNF-06 |

-- fin entregable 3 --

## Referencias
