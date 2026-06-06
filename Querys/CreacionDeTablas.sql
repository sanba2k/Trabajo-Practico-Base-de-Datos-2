-- 1)	Interpretar el siguiente modelo y realizar la creación de todas las tablas con sus
--		restricciones de claves principales y foráneas. Luego integrar O insertar los datos en este
--		orden 1) Estudiantes 2) Autores 3) Tipos 4) Libros 5) Prestamos.



DROP TABLE IF EXISTS Prestamos;
DROP TABLE IF EXISTS Libros;
DROP TABLE IF EXISTS Autores;
DROP TABLE IF EXISTS Tipos;
DROP TABLE IF EXISTS Estudiantes;


-- TABLAS

CREATE TABLE Estudiantes (
	studentId INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
	Nombre VARCHAR(20) NOT NULL,
	Apellido VARCHAR(20) NOT NULL,
	FechaNacimiento DATE NOT NULL,
	Genero VARCHAR(10) NOT NULL,
	Clase VARCHAR(7) NOT NULL,
	Punto INT NOT NULL
);

CREATE TABLE Autores(
	authorId INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
	Nombre VARCHAR(50) NOT NULL,
	Apellido VARCHAR(70) NOT NULL
);

CREATE TABLE Tipos(
	typeId INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
	DescripcionTipo VARCHAR(30) NOT NULL
);

CREATE TABLE Libros(
	bookId INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
	NombreLibro VARCHAR(90) NOT NULL,
	CantPaginas INT NOT NULL,
	Punto INT NOT NULL,
	authorId INT NOT NULL,
	typeId INT NOT NULL,

	CONSTRAINT fk_libros_autores
	FOREIGN KEY (authorId) REFERENCES Autores(authorId),

	CONSTRAINT fk_libros_tipos
	FOREIGN KEY (typeId) REFERENCES Tipos(typeId)
);

CREATE TABLE Prestamos (
	borrowId INT PRIMARY KEY IDENTITY(1,1),
	studentId INT NOT NULL,
	bookId INT NOT NULL,
	DiaPrestamo DATETIME,
	DiaCompra DATETIME,
	
	CONSTRAINT fk_prestamos_estudiantes
	FOREIGN KEY (studentId) REFERENCES Estudiantes(studentId),

	CONSTRAINT fk_prestamos_libros
	FOREIGN KEY (bookId) REFERENCES Libros(bookId)
);