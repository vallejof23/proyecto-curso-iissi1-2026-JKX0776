DROP TABLE Asignaciones;
DROP TABLE Resultados;
DROP TABLE incidencias;
DROP TABLE partidos;
DROP TABLE pedidos;
DROP TABLE nominas;
DROP TABLE disponibilidades;
DROP TABLE arbitros;
DROP TABLE administradores;
DROP TABLE usuarios;


CREATE OR REPLACE TABLE Usuarios (
	id INT PRIMARY KEY AUTO_INCREMENT,
	email VARCHAR(255) UNIQUE NOT NULL,
	contraseña VARCHAR(255) NOT NULL CHECK(CHAR_LENGTH(contraseña) >= 8),
	activo BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE OR REPLACE TABLE Administradores (
	id INT PRIMARY KEY AUTO_INCREMENT,
	rol VARCHAR(255) NOT NULL,
	usuarioId INT UNIQUE NOT NULL,
	FOREIGN KEY(usuarioId) REFERENCES Usuarios(id)
		ON DELETE CASCADE
		ON UPDATE CASCADE
);

CREATE OR REPLACE TABLE Arbitros (
	id INT PRIMARY KEY AUTO_INCREMENT,
	nombreCompleto VARCHAR(255) NOT NULL,
	dni VARCHAR(255) UNIQUE NOT NULL,
	ciudad VARCHAR(255) NOT NULL,
	telefono INT UNIQUE NOT NULL CHECK (LENGTH(telefono) = 9),
	usuarioId INT UNIQUE NOT NULL,
	FOREIGN KEY(usuarioId) REFERENCES Usuarios(id)
		ON DELETE CASCADE
		ON UPDATE CASCADE
);

CREATE OR REPLACE TABLE Disponibilidades (
	id INT PRIMARY KEY AUTO_INCREMENT,
	inicio DATETIME NOT NULL,
	fin DATETIME NOT NULL,
	observaciones TEXT,
	arbitroId INT NOT NULL,
	FOREIGN KEY(arbitroId) REFERENCES Arbitros(id)
		ON DELETE RESTRICT
		ON UPDATE RESTRICT
);

CREATE OR REPLACE TABLE Nominas (
	id INT PRIMARY KEY AUTO_INCREMENT,
	arbitroId INT UNIQUE NOT NULL,
	saldo DECIMAL(10,2) NOT NULL CHECK (saldo >= 0),
	FOREIGN KEY(arbitroId) REFERENCES Arbitros(id)
		ON DELETE RESTRICT
		ON UPDATE RESTRICT
);


CREATE OR REPLACE TABLE Pedidos (
	id INT PRIMARY KEY AUTO_INCREMENT,
	producto ENUM ('Camiseta', 'Pantalones', 'Chaqueta', 'Silbato') NOT NULL,
	talla ENUM('XS', 'S', 'M', 'L', 'XL', 'Sin Talla') NOT NULL,
	unidades INT NOT NULL CHECK(unidades >= 1),
	comentario TEXT,
	arbitroId INT NOT NULL,
	resuelto BOOLEAN NOT NULL DEFAULT FALSE,
	administradorId INT,
	FOREIGN KEY(arbitroId) REFERENCES Arbitros(id)
		ON DELETE RESTRICT
		ON UPDATE RESTRICT,
	FOREIGN KEY (administradorId) REFERENCES Administradores(id)
		ON DELETE SET NULL 
		ON UPDATE SET NULL 
);


CREATE OR REPLACE TABLE Partidos (
	id INT PRIMARY KEY AUTO_INCREMENT,
	categoria ENUM ('Senior', 'Junior', 'Cadete', 'Infantil', 'Mini') NOT NULL,
	competicion ENUM ('A', 'B', 'C') NOT NULL,
	genero ENUM('Masculino', 'Femenino', 'Mixto') NOT NULL,
	jornada INT CHECK(jornada > 0),
	lugar VARCHAR(255) NOT NULL,
	fecha DATETIME NOT NULL,
	equipoLocal VARCHAR(255) NOT NULL,
	equipoVisitante VARCHAR(255) NOT NULL,
	suspendido BOOLEAN NOT NULL DEFAULT FALSE,
	precio DECIMAL(10,2) NOT NULL
);


CREATE OR REPLACE TABLE Incidencias (
	id INT PRIMARY KEY AUTO_INCREMENT,
	informe TEXT NOT NULL,
	partidoId INT UNIQUE NOT NULL,
	arbitroId INT NOT NULL,
	FOREIGN KEY(partidoId) REFERENCES Partidos(id)
		ON DELETE CASCADE
		ON UPDATE CASCADE,
	FOREIGN KEY(arbitroId) REFERENCES Arbitros(id)
		ON DELETE RESTRICT
		ON UPDATE RESTRICT
);


CREATE OR REPLACE TABLE Resultados (
	id INT PRIMARY KEY AUTO_INCREMENT,
	puntosLocal INT NOT NULL CHECK(puntosLocal >= 0),
	puntosVisitante INT NOT NULL CHECK(puntosVisitante >= 0),
	partidoId INT UNIQUE NOT NULL,
	FOREIGN KEY(partidoId) REFERENCES Partidos(id)
		ON DELETE CASCADE
		ON UPDATE CASCADE
);


CREATE OR REPLACE TABLE Asignaciones (
	id INT PRIMARY KEY AUTO_INCREMENT,
	cargo ENUM ('Principal', 'Auxiliar', 'Mesa') NOT NULL,
	observaciones TEXT,
	arbitroId INT NOT NULL,
	partidoId INT NOT NULL,
	UNIQUE (arbitroId, partidoId),
	FOREIGN KEY(arbitroId) REFERENCES Arbitros(id),
	FOREIGN KEY(partidoId) REFERENCES Partidos(id)
);
