-- 2) Agregar estas restricciones al modelo ya creado
--  Investigar por ejemplo : ALTER TABLE table_name ADD CONSTRAINT
-- MyUniqueConstraint CHECK (CONDITION);

-- 2.1 Incorporar la restricción CHECK sobre la tabla Libros, columna cantidad de
-- páginas para incorporar solo números >0

ALTER TABLE [dbo].[Libros]
ADD CONSTRAINT check_paginas
CHECK (CantPaginas > 0);

-- 2.2 Incorporar la restricción Default sobre la tabla Libros, columna puntos con el
-- valor (1)

ALTER TABLE [dbo].[Libros]
ADD CONSTRAINT df_punto_libro
DEFAULT 1 FOR Punto

-- 3) Listar los Libros (nombres y cantidad de páginas) ordenado por la cantidad de páginas descendentes

SELECT NombreLibro, CantPaginas 
FROM Libros
ORDER BY CantPaginas ASC -- Si no pusiera el "asc" igual me devolveria como el ejemplo, ya que lo hace por default

-- 4) Obtener los primeros 4 Estudiantes (StudentId, Nombre+Apellido, fecha de Nacimiento)
-- ordenado por fecha de nacimiento ascendente

SELECT TOP 4 studentId, Nombre + Apellido AS 'Nombre y Apellido', FechaNacimiento
FROM Estudiantes
ORDER BY FechaNacimiento ASC


-- 5) Luego ejecutar la misma consulta con la cláusula WITH TIES y explicar brevemente que es
-- lo que puede verificar

SELECT TOP 4 WITH TIES studentId, Nombre + Apellido AS 'Nombre y Apellido', FechaNacimiento
FROM Estudiantes
ORDER BY FechaNacimiento ASC

-- El WITH TIES es una extension del "TOP", lo que hace el top es limitar la cantidad de valores que trae.
-- En este caso, el top dice traer los 4 primeros estudiantes, pero al agregar el WITH TIES, traemos 5 estudiantes
-- ya que estamos ordenando por FechaNacimiento y hay 2 que coinciden en la fechad de nacimiento. Si esto mismo 
-- hicieramos con studentId, por ejemplo, nos traeria solo los 4 estudiantes, ya que el id es unico por estudiante

-- 6) Informar los Prestamos (borrowId,studentId,bookId, * CantDias) 
-- *Cantidad de días que llevan prestados los libros.

SELECT borrowId,studentId,bookId, DATEDIFF(DAY , DiaPrestamo, getdate()) AS 'Cantidad de dias Prestado', DiaCompra
FROM Prestamos 

-- 7) Informar los Prestamos (borrowId, studentId, Nombre y Apellido del estudiante, bookId,
-- NombreLibro, * CantDias) * Cantidad de días que llevan prestados los libros, de aquellos
-- libros comprados en el mes de agosto

SELECT p.borrowId,e.Nombre + e.Apellido AS 'Nombre Completo', p.studentId, l.bookId, l.NombreLibro, 
	DATEDIFF(DAY, p.DiaPrestamo, GETDATE()) AS 'Dias prestado', p.DiaCompra
FROM Prestamos p
INNER JOIN Estudiantes e ON p.studentId = e.studentId
INNER JOIN Libros l ON p.bookId = l.bookId
WHERE MONTH(p.DiaPrestamo) = 8

-- 8) Informar todos los Estudiantes que nunda han realizado un prestamo.

SELECT e.studentId,e.Nombre + e.Apellido AS 'Nombre Completo', e.FechaNacimiento, e.Genero, e.Clase, e.Punto, p.DiaPrestamo
FROM Estudiantes e
LEFT JOIN Prestamos p ON e.studentId = p.studentId
WHERE p.DiaPrestamo is NULL

-- 9) Insertar dos nuevos Estudiante con valores seleccionados por usted.
-- Luego Re-Ejecutar la consulta del punto 8 y realizar una breve concusión del resultado
-- obtenido.

INSERT INTO Estudiantes (Nombre, Apellido, FechaNacimiento, Genero, Clase, Punto)
VALUES ('Camila', 'Medero', '2002-10-28', 'F', '11E', 684)

-- 10) Realizar una copia derivada desde la tabla Estudiantes llamada Estudiantes_cpy. Utilizar
-- la sentencia SELECT INTO o INSERT SELECT

SELECT *
INTO Estudiantes_cpy
FROM Estudiantes

-- 11) Realizar la actualización y corrección de préstamo (DiaPrestamo) 
-- incrementando en 5 la cantidad de años

UPDATE Prestamos
SET DiaPrestamo = DATEADD(YEAR, 5, DiaPrestamo)

-- 12) Luego de la actualización realizada en el punto 11 realizar una consulta que informe el
-- tiempo promedio de préstamo por tipo de libro, solo de aquellos tipos de libros cuyo
-- promedio supera los 70 dias

SELECT t.DescripcionTipo, AVG(DATEDIFF(DAY, p.DiaPrestamo, GETDATE())) AS Dias
FROM Tipos t
INNER JOIN Libros l ON t.typeId = l.typeId
INNER JOIN Prestamos p ON l.bookId = p.bookId
GROUP BY t.DescripcionTipo
HAVING AVG(DATEDIFF(DAY, p.DiaPrestamo, GETDATE())) > 70

-- 13) Informar el top 5 de los autores más prestados. 

SELECT TOP 5 a.Apellido, COUNT(p.borrowId)	
FROM Autores a
INNER JOIN Libros l ON a.authorId = l.authorId
INNER JOIN Prestamos p ON l.bookId = p.bookId
GROUP BY a.Apellido
ORDER BY COUNT(p.borrowId) DESC

-- 14) A partir de la consulta del punto 8 realizar una vista llamada vw_EstudiantesSinPrestamos
	
CREATE VIEW vw_EstudiantesSinPrestamos AS

SELECT e.studentId,e.Nombre + e.Apellido AS 'Nombre Completo', e.FechaNacimiento, e.Genero, e.Clase, e.Punto, p.DiaPrestamo
FROM Estudiantes e
LEFT JOIN Prestamos p ON e.studentId = p.studentId
WHERE p.DiaPrestamo is NULL

-- 15) A partir de la consulta del punto 7 realizar un procedimiento almacenado que reciba
-- como parámetro el mes a consulta.

CREATE PROCEDURE SP_LibrosPrestadosDelMes
@MesPrestamo as int 
AS

SELECT p.borrowId,e.Nombre + e.Apellido AS 'Nombre Completo', p.studentId, l.bookId, l.NombreLibro, 
	DATEDIFF(DAY, p.DiaPrestamo, GETDATE()) AS 'Dias prestado', p.DiaCompra
FROM Prestamos p
INNER JOIN Estudiantes e ON p.studentId = e.studentId
INNER JOIN Libros l ON p.bookId = l.bookId
WHERE MONTH(p.DiaPrestamo) = @MesPrestamo

-- Ejecutamos

EXECUTE SP_LibrosPrestadosDelMes 09


-- 16) Realizar un procedimiento almacenado que reciba como parámetro el género, la clase y
-- fecha de préstamo desde y hasta. Deberá informar estudiantes que hayan concretado
-- prestamos y que cumplan con las condiciones que reciba como parámetro. El
-- procedimiento deberá informar Nombre y apellido del estudiante, Libro y fecha en que
-- se le prestó.

CREATE PROCEDURE SP_PrestamoConcretado
@Genero VARCHAR(10),
@Clase VARCHAR (7)
AS
SELECT e.Nombre, e.Apellido, e.Genero, e.Clase, l.NombreLibro, p.DiaPrestamo
FROM Estudiantes e
INNER JOIN Prestamos p ON e.studentId = p.studentId
INNER JOIN Libros l ON p.bookId = l.bookId
WHERE e.Genero = @Genero and e.Clase = @Clase 
-- Ejecutamos

EXECUTE SP_PrestamoConcretado 'F', '11B'

-- 17) Crear una función llamada udf_EdadEstudiante que reciba como parámetros el
-- studentId y retorne la edad. 

CREATE FUNCTION fn_edad_Alumno(@id int)
RETURNS INT
AS
BEGIN
	RETURN (
	SELECT DATEDIFF(YEAR, FechaNacimiento, GETDATE() ) AS Edad
	FROM estudiantes
	WHERE studentId = @id
	)
END

SELECT dbo.fn_edad_Alumno(34) AS EdadEstudiante

-- 18) Eliminar el Tipo de Libro identificado con el typeId = 1.
-- Explicar cuál es el resultado de esta instrucción, que mensaje retorna y por qué.

DELETE FROM [Library].[dbo].[Tipos] WHERE typeId = 1

-- El mensaje es el siguiente "The DELETE statement conflicted with the REFERENCE
-- constraint "fk_libros_tipos". The conflict occurred in database "library", table "dbo.Libros", column 'typeId'." 
-- Basicamente, tipos esta referenciado en la tabla de Libros, por ende, si se quiere borrar el id del libro "1"
-- primero debe borrarse el tipo de libro o mejor dicho, su categoria. En el caso del ejemplo, para borrar el typeid "1",
-- primero deben borrarse los libros de ciencia ficcion de la tabla de libros. 

-- 19) Ejecutar la consulta del punto 8 insertando e informando el resultado desde una CTE.

WITH cte_Estudiantes_Sin_Prestamos AS (
	SELECT e.studentId,e.Nombre + e.Apellido AS 'Nombre Completo', 
		e.FechaNacimiento, e.Genero, e.Clase, e.Punto, p.DiaPrestamo
	FROM Estudiantes e
	LEFT JOIN Prestamos p ON e.studentId = p.studentId
	WHERE p.DiaPrestamo is NULL
)

Select studentId, [Nombre Completo], DiaPrestamo
From cte_Estudiantes_Sin_Prestamos

-- 20) Investigar qué forma hay de emular un order by en un view. Este view da error. Solucionarlo.

CREATE VIEW vw_Libros_Grandes
AS
SELECT TOP 100 PERCENT [bookId] -- Agregamos el "top 100", explicacion abajo
 ,[NombreLibro]
 ,[CantPaginas]
FROM [library].[dbo].[Libros]
WHERE [CantPaginas] >300
ORDER BY CantPaginas

-- Para emular un ORDER BY en una vista de SQL Server, la mejor práctica es utilizar la cláusula TOP 100 PERCENT 
-- junto con ORDER BY dentro de la definición de la vista. 
-- Esto permite incluir la ordenación a pesar de que el estándar SQL no lo permite directamente en vistas

-- Lo que alguna gente no sabe es que TOP admite una sintaxis alternativa que permite especificar un porcentaje 
-- de filas a devolver en lugar de un número absoluto. Esta es la cuestión que nos interesa 
-- ya que entonces basta con escribir: SELECT TOP 100 PERCENT [bookId] bla bla ORDER BY CantPaginas
-- para crear una vista de la tabla Libros Grandes que contienen todos los libros con mas de 300 paginas y organizado
-- por su cantidad de 

-- Fuente: https://www.campusmvp.es/recursos/post/TRUCO-Como-ordenar-las-vistas-de-SQL-Server.aspx

-- 21) Escribir un script simple que cree dos variables de tipo enteras (una llamada cantM y otra
-- llamada cantF), y les asigne los valores de la cantidad de Estudiantes Masculinos y
-- femeninos respectivamente.
-- Luego informar por pantalla que genero tiene mas alumnos.

-- Declaro las variables de tipo entero
DECLARE @cantF INT
DECLARE @cantM INT

-- Cuento la cantidad de mujeres
SELECT @cantF = COUNT(Genero)
FROM Estudiantes
WHERE Genero = 'f'

-- Cuento la cantidad de hombres
SELECT @cantM = COUNT(Genero)
FROM Estudiantes
WHERE Genero = 'm'

-- Pongo la condicion con if y comparo
IF @cantF > @cantM
BEGIN
	PRINT 'Hay mas mujeres'
end
ELSE IF @cantM > @cantF
BEGIN
	PRINT 'Hay mas hombres'
END
ELSE
BEGIN
	PRINT 'Hay la misma cantidad de hombres y mujeres'
END


-- 22) Informar de cada libro cual fue el primer estudiante que lo pidio y la fecha.

-- No se me ocurre como hacerlo en SQL




