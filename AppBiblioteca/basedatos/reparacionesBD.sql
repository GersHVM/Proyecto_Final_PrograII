-- ======================================================
-- Base de datos: reparaciones
-- Estudiante: Gerson Villegas Mora
-- Proyecto Final: Sistema de Reparaciones (Programacion II)
-- ======================================================

CREATE DATABASE reparaciones
GO

USE reparaciones
GO

--  Tabla padre: Usuarios 
CREATE TABLE Usuarios
(
    UsuarioID           INT IDENTITY(1,1) PRIMARY KEY,
    Nombre              VARCHAR(60) NOT NULL,
    CorreoElectronico   VARCHAR(100) NOT NULL,
    Telefono            VARCHAR(20) NULL
)
GO

--  Tabla padre: Tecnicos 
CREATE TABLE Tecnicos
(
    TecnicoID       INT IDENTITY(1,1) PRIMARY KEY,
    Nombre          VARCHAR(60) NOT NULL,
    Especialidad    VARCHAR(60) NOT NULL
)
GO

--  Tabla: Equipos 
CREATE TABLE Equipos
(
    EquipoID    INT IDENTITY(1,1) PRIMARY KEY,
    TipoEquipo  VARCHAR(50) NOT NULL,
    Modelo      VARCHAR(50) NOT NULL,
    UsuarioID   INT NOT NULL,
    CONSTRAINT FK_Equipos_Usuarios FOREIGN KEY (UsuarioID) REFERENCES Usuarios(UsuarioID)
)
GO

--  Tabla: Reparaciones 
CREATE TABLE Reparaciones
(
    ReparacionID    INT IDENTITY(1,1) PRIMARY KEY,
    EquipoID        INT NOT NULL,
    FechaSolicitud  DATETIME NOT NULL,
    Estado          VARCHAR(30) NOT NULL,
    CONSTRAINT FK_Reparaciones_Equipos FOREIGN KEY (EquipoID) REFERENCES Equipos(EquipoID)
)
GO

--  Tabla: Asignaciones 
CREATE TABLE Asignaciones
(
    AsignacionID    INT IDENTITY(1,1) PRIMARY KEY,
    ReparacionID    INT NOT NULL,
    TecnicoID       INT NOT NULL,
    FechaAsignacion DATETIME NOT NULL,
    CONSTRAINT FK_Asignaciones_Reparaciones FOREIGN KEY (ReparacionID) REFERENCES Reparaciones(ReparacionID),
    CONSTRAINT FK_Asignaciones_Tecnicos FOREIGN KEY (TecnicoID) REFERENCES Tecnicos(TecnicoID)
)
GO

--  Tabla: DetallesReparacion 
CREATE TABLE DetallesReparacion
(
    DetalleID       INT IDENTITY(1,1) PRIMARY KEY,
    ReparacionID    INT NOT NULL,
    Descripcion     VARCHAR(200) NOT NULL,
    FechaInicio     DATETIME NULL,
    FechaFin        DATETIME NULL,
    CONSTRAINT FK_Detalles_Reparaciones FOREIGN KEY (ReparacionID) REFERENCES Reparaciones(ReparacionID)
)
GO

-- Datos de prueba (con IF NOT EXISTS para que el script se
-- pueda volver a correr sin duplicar informacion)

IF NOT EXISTS (SELECT 1 FROM Usuarios)
BEGIN
    INSERT INTO Usuarios (Nombre, CorreoElectronico, Telefono) VALUES ('Maria Fernandez', 'maria.fernandez@correo.com', '8888-1111')
    INSERT INTO Usuarios (Nombre, CorreoElectronico, Telefono) VALUES ('Jose Ramirez', 'jose.ramirez@correo.com', '8888-2222')
    INSERT INTO Usuarios (Nombre, CorreoElectronico, Telefono) VALUES ('Miguel Solano', 'miguel.solano@correo.com', '8888-3333')
END
GO

IF NOT EXISTS (SELECT 1 FROM Tecnicos)
BEGIN
    INSERT INTO Tecnicos (Nombre, Especialidad) VALUES ('Andres Vargas', 'Hardware')
    INSERT INTO Tecnicos (Nombre, Especialidad) VALUES ('Laura Chinchilla', 'Redes')
    INSERT INTO Tecnicos (Nombre, Especialidad) VALUES ('Kevin Alfaro', 'Software')
END
GO

IF NOT EXISTS (SELECT 1 FROM Equipos)
BEGIN
    INSERT INTO Equipos (TipoEquipo, Modelo, UsuarioID) VALUES ('Laptop', 'Dell Inspiron 15', 1)
    INSERT INTO Equipos (TipoEquipo, Modelo, UsuarioID) VALUES ('Impresora', 'HP LaserJet Pro', 2)
    INSERT INTO Equipos (TipoEquipo, Modelo, UsuarioID) VALUES ('Computadora de escritorio', 'HP EliteDesk', 3)
END
GO

IF NOT EXISTS (SELECT 1 FROM Reparaciones)
BEGIN
    INSERT INTO Reparaciones (EquipoID, FechaSolicitud, Estado) VALUES (1, GETDATE(), 'Pendiente')
    INSERT INTO Reparaciones (EquipoID, FechaSolicitud, Estado) VALUES (2, GETDATE(), 'En proceso')
    INSERT INTO Reparaciones (EquipoID, FechaSolicitud, Estado) VALUES (3, GETDATE(), 'Finalizada')
END
GO

IF NOT EXISTS (SELECT 1 FROM Asignaciones)
BEGIN
    INSERT INTO Asignaciones (ReparacionID, TecnicoID, FechaAsignacion) VALUES (1, 1, GETDATE())
    INSERT INTO Asignaciones (ReparacionID, TecnicoID, FechaAsignacion) VALUES (2, 2, GETDATE())
    INSERT INTO Asignaciones (ReparacionID, TecnicoID, FechaAsignacion) VALUES (3, 3, GETDATE())
END
GO

IF NOT EXISTS (SELECT 1 FROM DetallesReparacion)
BEGIN
    INSERT INTO DetallesReparacion (ReparacionID, Descripcion, FechaInicio, FechaFin) VALUES (1, 'Diagnostico inicial de la laptop', GETDATE(), NULL)
    INSERT INTO DetallesReparacion (ReparacionID, Descripcion, FechaInicio, FechaFin) VALUES (2, 'Cambio de rodillo de la impresora', GETDATE(), NULL)
    INSERT INTO DetallesReparacion (ReparacionID, Descripcion, FechaInicio, FechaFin) VALUES (3, 'Formateo y reinstalacion de software', GETDATE(), GETDATE())
END
GO

SELECT * FROM Usuarios
SELECT * FROM Tecnicos
SELECT * FROM Equipos
SELECT * FROM Reparaciones
SELECT * FROM Asignaciones
SELECT * FROM DetallesReparacion

--  SELECT     INSERT     DELETE      UPDATE
/*

C CREATE
R READ
U UPDATE
D DELETE

*/

-- A partir de aqui empieza lo que agregue para el proyecto final: la tabla Login
-- y todos los procedimientos almacenados que reemplazan el SQL que antes escribia
-- directo en el C# (insertar, actualizar, eliminar y consultar de cada tabla).

-- Creo la tabla Login separada de Usuarios, porque Usuarios en mi proyecto son los
-- dueños de los equipos, no la gente que puede entrar al sistema. Son cosas distintas.
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'Login')
BEGIN
    CREATE TABLE Login
    (
        LoginID         INT IDENTITY(1,1) PRIMARY KEY,
        Usuario         VARCHAR(50)  NOT NULL UNIQUE, -- no puede repetirse el nombre de usuario
        Clave           VARCHAR(50)  NOT NULL,
        NombreCompleto  VARCHAR(100) NOT NULL         -- lo muestro despues en el menu
    )
END
GO

-- Dejo un usuario de prueba para poder entrar la primera vez sin tener que insertar nada a mano.
IF NOT EXISTS (SELECT 1 FROM Login)
BEGIN
    INSERT INTO Login (Usuario, Clave, NombreCompleto) VALUES ('admin', 'admin123', 'Administrador del sistema')
END
GO

-- Valida el usuario y la clave que la persona escribe en el Login.aspx.
-- Si coinciden, devuelve la fila (con el nombre incluido); si no, no devuelve nada.
CREATE OR ALTER PROCEDURE SP_Login_Validar
    @Usuario VARCHAR(50),
    @Clave   VARCHAR(50)
AS
BEGIN
    SELECT LoginID, Usuario, NombreCompleto
    FROM Login
    WHERE Usuario = @Usuario AND Clave = @Clave
END
GO

-- Procedimientos de Usuarios. Uso este mismo patron (Listar, ListarPorID, ListarCombo,
-- Insertar, Actualizar, Eliminar) en las otras 5 tablas, asi que aqui lo explico completo
-- y en las demas tablas solo dejo comentarios cortos donde cambia algo.

-- Trae todos los usuarios, lo uso para llenar el GridView completo.
CREATE OR ALTER PROCEDURE SP_Usuarios_Listar
AS
BEGIN
    SELECT UsuarioID, Nombre, CorreoElectronico, Telefono FROM Usuarios
END
GO

-- Trae un solo usuario por su ID, lo uso en el boton "Consultar".
CREATE OR ALTER PROCEDURE SP_Usuarios_ListarPorID
    @UsuarioID INT
AS
BEGIN
    SELECT UsuarioID, Nombre, CorreoElectronico, Telefono FROM Usuarios WHERE UsuarioID = @UsuarioID
END
GO

-- Version simplificada (solo ID y Nombre) para llenar el DropDownList de Equipos.
CREATE OR ALTER PROCEDURE SP_Usuarios_ListarCombo
AS
BEGIN
    SELECT UsuarioID, Nombre FROM Usuarios ORDER BY Nombre
END
GO

-- Inserta un usuario nuevo. No recibo el ID porque la tabla lo genera sola con IDENTITY.
CREATE OR ALTER PROCEDURE SP_Usuarios_Insertar
    @Nombre VARCHAR(60),
    @CorreoElectronico VARCHAR(100),
    @Telefono VARCHAR(20)
AS
BEGIN
    INSERT INTO Usuarios (Nombre, CorreoElectronico, Telefono) VALUES (@Nombre, @CorreoElectronico, @Telefono)
END
GO

-- Actualiza un usuario existente, por eso aqui si necesito el ID.
CREATE OR ALTER PROCEDURE SP_Usuarios_Actualizar
    @UsuarioID INT,
    @Nombre VARCHAR(60),
    @CorreoElectronico VARCHAR(100),
    @Telefono VARCHAR(20)
AS
BEGIN
    UPDATE Usuarios SET Nombre = @Nombre, CorreoElectronico = @CorreoElectronico, Telefono = @Telefono
    WHERE UsuarioID = @UsuarioID
END
GO

-- Elimina un usuario por ID.
CREATE OR ALTER PROCEDURE SP_Usuarios_Eliminar
    @UsuarioID INT
AS
BEGIN
    DELETE FROM Usuarios WHERE UsuarioID = @UsuarioID
END
GO

-- Procedimientos de Tecnicos (mismo patron que Usuarios).
CREATE OR ALTER PROCEDURE SP_Tecnicos_Listar
AS
BEGIN
    SELECT TecnicoID, Nombre, Especialidad FROM Tecnicos
END
GO

CREATE OR ALTER PROCEDURE SP_Tecnicos_ListarPorID
    @TecnicoID INT
AS
BEGIN
    SELECT TecnicoID, Nombre, Especialidad FROM Tecnicos WHERE TecnicoID = @TecnicoID
END
GO

-- Este combo lo uso despues en la pagina de Asignaciones.
CREATE OR ALTER PROCEDURE SP_Tecnicos_ListarCombo
AS
BEGIN
    SELECT TecnicoID, Nombre FROM Tecnicos ORDER BY Nombre
END
GO

CREATE OR ALTER PROCEDURE SP_Tecnicos_Insertar
    @Nombre VARCHAR(60),
    @Especialidad VARCHAR(60)
AS
BEGIN
    INSERT INTO Tecnicos (Nombre, Especialidad) VALUES (@Nombre, @Especialidad)
END
GO

CREATE OR ALTER PROCEDURE SP_Tecnicos_Actualizar
    @TecnicoID INT,
    @Nombre VARCHAR(60),
    @Especialidad VARCHAR(60)
AS
BEGIN
    UPDATE Tecnicos SET Nombre = @Nombre, Especialidad = @Especialidad WHERE TecnicoID = @TecnicoID
END
GO

CREATE OR ALTER PROCEDURE SP_Tecnicos_Eliminar
    @TecnicoID INT
AS
BEGIN
    DELETE FROM Tecnicos WHERE TecnicoID = @TecnicoID
END
GO

-- Procedimientos de Equipos. Aqui el Listar ya no es un SELECT simple: le hago un
-- INNER JOIN con Usuarios para traer el nombre del propietario en vez de solo su ID.
CREATE OR ALTER PROCEDURE SP_Equipos_Listar
AS
BEGIN
    SELECT e.EquipoID, e.TipoEquipo, e.Modelo, u.Nombre AS Propietario
    FROM Equipos e INNER JOIN Usuarios u ON e.UsuarioID = u.UsuarioID
END
GO

CREATE OR ALTER PROCEDURE SP_Equipos_ListarPorID
    @EquipoID INT
AS
BEGIN
    SELECT e.EquipoID, e.TipoEquipo, e.Modelo, u.Nombre AS Propietario
    FROM Equipos e INNER JOIN Usuarios u ON e.UsuarioID = u.UsuarioID
    WHERE e.EquipoID = @EquipoID
END
GO

-- Combo con la descripcion del equipo (tipo + modelo), lo uso en Reparaciones.
CREATE OR ALTER PROCEDURE SP_Equipos_ListarCombo
AS
BEGIN
    SELECT EquipoID, TipoEquipo + ' - ' + Modelo AS Descripcion FROM Equipos ORDER BY EquipoID
END
GO

CREATE OR ALTER PROCEDURE SP_Equipos_Insertar
    @TipoEquipo VARCHAR(50),
    @Modelo VARCHAR(50),
    @UsuarioID INT
AS
BEGIN
    INSERT INTO Equipos (TipoEquipo, Modelo, UsuarioID) VALUES (@TipoEquipo, @Modelo, @UsuarioID)
END
GO

CREATE OR ALTER PROCEDURE SP_Equipos_Actualizar
    @EquipoID INT,
    @TipoEquipo VARCHAR(50),
    @Modelo VARCHAR(50),
    @UsuarioID INT
AS
BEGIN
    UPDATE Equipos SET TipoEquipo = @TipoEquipo, Modelo = @Modelo, UsuarioID = @UsuarioID
    WHERE EquipoID = @EquipoID
END
GO

CREATE OR ALTER PROCEDURE SP_Equipos_Eliminar
    @EquipoID INT
AS
BEGIN
    DELETE FROM Equipos WHERE EquipoID = @EquipoID
END
GO

-- Procedimientos de Reparaciones. El Listar hace JOIN con Equipos para mostrar
-- tipo y modelo en vez de solo el EquipoID.
CREATE OR ALTER PROCEDURE SP_Reparaciones_Listar
AS
BEGIN
    SELECT r.ReparacionID, e.TipoEquipo + ' - ' + e.Modelo AS Equipo, r.FechaSolicitud, r.Estado
    FROM Reparaciones r INNER JOIN Equipos e ON r.EquipoID = e.EquipoID
END
GO

CREATE OR ALTER PROCEDURE SP_Reparaciones_ListarPorID
    @ReparacionID INT
AS
BEGIN
    SELECT r.ReparacionID, e.TipoEquipo + ' - ' + e.Modelo AS Equipo, r.FechaSolicitud, r.Estado
    FROM Reparaciones r INNER JOIN Equipos e ON r.EquipoID = e.EquipoID
    WHERE r.ReparacionID = @ReparacionID
END
GO

-- Combo que uso en Asignaciones y en DetallesReparacion para elegir a cual
-- reparacion pertenece cada registro.
CREATE OR ALTER PROCEDURE SP_Reparaciones_ListarCombo
AS
BEGIN
    SELECT r.ReparacionID, CAST(r.ReparacionID AS VARCHAR) + ' - ' + e.TipoEquipo + ' (' + r.Estado + ')' AS Descripcion
    FROM Reparaciones r INNER JOIN Equipos e ON r.EquipoID = e.EquipoID
    ORDER BY r.ReparacionID
END
GO

CREATE OR ALTER PROCEDURE SP_Reparaciones_Insertar
    @EquipoID INT,
    @FechaSolicitud DATETIME,
    @Estado VARCHAR(30)
AS
BEGIN
    INSERT INTO Reparaciones (EquipoID, FechaSolicitud, Estado) VALUES (@EquipoID, @FechaSolicitud, @Estado)
END
GO

CREATE OR ALTER PROCEDURE SP_Reparaciones_Actualizar
    @ReparacionID INT,
    @EquipoID INT,
    @FechaSolicitud DATETIME,
    @Estado VARCHAR(30)
AS
BEGIN
    UPDATE Reparaciones SET EquipoID = @EquipoID, FechaSolicitud = @FechaSolicitud, Estado = @Estado
    WHERE ReparacionID = @ReparacionID
END
GO

CREATE OR ALTER PROCEDURE SP_Reparaciones_Eliminar
    @ReparacionID INT
AS
BEGIN
    DELETE FROM Reparaciones WHERE ReparacionID = @ReparacionID
END
GO

-- Procedimientos de Asignaciones. El Listar hace JOIN con Tecnicos para mostrar
-- el nombre del tecnico en vez de solo el TecnicoID. Los combos de Reparacion y
-- Tecnico que necesita el formulario ya los tengo arriba, no hace falta repetirlos.
CREATE OR ALTER PROCEDURE SP_Asignaciones_Listar
AS
BEGIN
    SELECT a.AsignacionID, a.ReparacionID, t.Nombre AS Tecnico, a.FechaAsignacion
    FROM Asignaciones a INNER JOIN Tecnicos t ON a.TecnicoID = t.TecnicoID
END
GO

CREATE OR ALTER PROCEDURE SP_Asignaciones_ListarPorID
    @AsignacionID INT
AS
BEGIN
    SELECT a.AsignacionID, a.ReparacionID, t.Nombre AS Tecnico, a.FechaAsignacion
    FROM Asignaciones a INNER JOIN Tecnicos t ON a.TecnicoID = t.TecnicoID
    WHERE a.AsignacionID = @AsignacionID
END
GO

CREATE OR ALTER PROCEDURE SP_Asignaciones_Insertar
    @ReparacionID INT,
    @TecnicoID INT,
    @FechaAsignacion DATETIME
AS
BEGIN
    INSERT INTO Asignaciones (ReparacionID, TecnicoID, FechaAsignacion) VALUES (@ReparacionID, @TecnicoID, @FechaAsignacion)
END
GO

CREATE OR ALTER PROCEDURE SP_Asignaciones_Actualizar
    @AsignacionID INT,
    @ReparacionID INT,
    @TecnicoID INT,
    @FechaAsignacion DATETIME
AS
BEGIN
    UPDATE Asignaciones SET ReparacionID = @ReparacionID, TecnicoID = @TecnicoID, FechaAsignacion = @FechaAsignacion
    WHERE AsignacionID = @AsignacionID
END
GO

CREATE OR ALTER PROCEDURE SP_Asignaciones_Eliminar
    @AsignacionID INT
AS
BEGIN
    DELETE FROM Asignaciones WHERE AsignacionID = @AsignacionID
END
GO

-- Procedimientos de DetallesReparacion. Esta tabla no necesita JOIN porque no
-- muestro datos de otra tabla en la grilla, por eso el Listar es un SELECT simple.
CREATE OR ALTER PROCEDURE SP_DetallesReparacion_Listar
AS
BEGIN
    SELECT DetalleID, ReparacionID, Descripcion, FechaInicio, FechaFin FROM DetallesReparacion
END
GO

CREATE OR ALTER PROCEDURE SP_DetallesReparacion_ListarPorID
    @DetalleID INT
AS
BEGIN
    SELECT DetalleID, ReparacionID, Descripcion, FechaInicio, FechaFin FROM DetallesReparacion WHERE DetalleID = @DetalleID
END
GO

-- FechaFin la dejo opcional (puede quedar NULL si la reparacion sigue en proceso).
CREATE OR ALTER PROCEDURE SP_DetallesReparacion_Insertar
    @ReparacionID INT,
    @Descripcion VARCHAR(200),
    @FechaInicio DATETIME = NULL,
    @FechaFin DATETIME = NULL
AS
BEGIN
    INSERT INTO DetallesReparacion (ReparacionID, Descripcion, FechaInicio, FechaFin)
    VALUES (@ReparacionID, @Descripcion, @FechaInicio, @FechaFin)
END
GO

CREATE OR ALTER PROCEDURE SP_DetallesReparacion_Actualizar
    @DetalleID INT,
    @ReparacionID INT,
    @Descripcion VARCHAR(200),
    @FechaInicio DATETIME = NULL,
    @FechaFin DATETIME = NULL
AS
BEGIN
    UPDATE DetallesReparacion
    SET ReparacionID = @ReparacionID, Descripcion = @Descripcion, FechaInicio = @FechaInicio, FechaFin = @FechaFin
    WHERE DetalleID = @DetalleID
END
GO

CREATE OR ALTER PROCEDURE SP_DetallesReparacion_Eliminar
    @DetalleID INT
AS
BEGIN
    DELETE FROM DetallesReparacion WHERE DetalleID = @DetalleID
END
GO