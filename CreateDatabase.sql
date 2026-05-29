-- ============================================================
-- AEROPORT DATABASE - SQL Server Script
-- ============================================================
CREATE DATABASE AeroportDBa
    COLLATE Cyrillic_General_CI_AS;
GO

USE AeroportDBa;
GO

-- ============================================================
-- TABLES
-- ============================================================

-- Aviones (Aircraft)
CREATE TABLE Avion (
    AvionID     INT IDENTITY(1,1) PRIMARY KEY,
    Model       NVARCHAR(100) NOT NULL,
    Capacitate  INT NOT NULL CHECK (Capacitate > 0),
    LaAeroport  BIT NOT NULL DEFAULT 1   -- 1 = se afla la aeroport
);
GO

-- Curse (Flights)
CREATE TABLE Cursa (
    CursaID         INT IDENTITY(1,1) PRIMARY KEY,
    Cod             NVARCHAR(20)  NOT NULL UNIQUE,
    Destinatie      NVARCHAR(100) NOT NULL,
    ZiSaptamana     TINYINT       NOT NULL CHECK (ZiSaptamana BETWEEN 1 AND 7),
                    -- 1=Luni 2=Marti 3=Miercuri 4=Joi 5=Vineri 6=Sambata 7=Duminica
    OraPlecare      TIME          NOT NULL,
    OraSosire       TIME          NOT NULL,
    AvionID         INT           NOT NULL REFERENCES Avion(AvionID),
    LocuriOcupate   INT           NOT NULL DEFAULT 0 CHECK (LocuriOcupate >= 0),
    Pret            DECIMAL(10,2) NOT NULL CHECK (Pret > 0),
    Status          NVARCHAR(20)  NOT NULL DEFAULT 'Activa'
                    CHECK (Status IN ('Activa','Anulata','Intarziata'))
);
GO

-- Curse Anulate (archive)
CREATE TABLE CursaAnulata (
    CursaAnulataID  INT IDENTITY(1,1) PRIMARY KEY,
    Cod             NVARCHAR(20)  NOT NULL,
    Destinatie      NVARCHAR(100) NOT NULL,
    ZiSaptamana     TINYINT       NOT NULL,
    OraPlecare      TIME          NOT NULL,
    OraSosire       TIME          NOT NULL,
    AvionModel      NVARCHAR(100) NOT NULL,
    LocuriOcupate   INT           NOT NULL,
    Pret            DECIMAL(10,2) NOT NULL,
    DataAnulare     DATETIME      NOT NULL DEFAULT GETDATE(),
    Motiv           NVARCHAR(255) NULL
);
GO

-- ============================================================
-- SAMPLE DATA
-- ============================================================

INSERT INTO Avion (Model, Capacitate, LaAeroport) VALUES
('Boeing 737',        180, 1),
('Airbus A320',       150, 1),
('Boeing 777',        300, 0),
('Airbus A380',       500, 0),
('Embraer E190',      100, 1),
('ATR 72',             70, 1),
('Boeing 757',        200, 1),
('Airbus A321',       220, 0);
GO

INSERT INTO Cursa (Cod, Destinatie, ZiSaptamana, OraPlecare, OraSosire, AvionID, LocuriOcupate, Pret) VALUES
('KL101',  'Amsterdam',  1, '06:00', '08:30',  1, 120, 250.00),
('RO201',  'Bucuresti',  1, '07:30', '08:15',  6,  40,  80.00),
('LH301',  'Frankfurt',  1, '09:00', '11:00',  2, 100, 180.00),
('FR401',  'Londra',     2, '10:00', '12:30',  7, 150, 320.00),
('TK501',  'Istanbul',   2, '11:30', '14:00',  3, 200, 210.00),
('AF601',  'Paris',      2, '13:00', '15:30',  2,  80, 290.00),
('SU701',  'Moscova',    3, '08:00', '11:30',  4, 400, 350.00),
('W61801', 'Varsovia',   3, '14:00', '15:45',  5,  60, 160.00),
('PS901',  'Kiev',       3, '16:00', '17:30',  6,  30, 110.00),
('AZ1001', 'Roma',       4, '07:00', '09:30',  1, 140, 275.00),
('IB1101', 'Madrid',     4, '09:30', '12:30',  2, 120, 340.00),
('TP1201', 'Lisabona',   4, '11:00', '14:30',  7, 180, 380.00),
('OS1301', 'Viena',      5, '06:30', '08:00',  5,  70, 140.00),
('LX1401', 'Zurich',     5, '08:30', '10:30',  1, 100, 260.00),
('KL1501', 'Amsterdam',  5, '12:00', '14:30',  2,  90, 245.00),
('RO1601', 'Bucuresti',  6, '09:00', '09:45',  6,  50,  85.00),
('FR1701', 'Londra',     6, '11:00', '13:30',  7, 160, 310.00),
('TK1801', 'Istanbul',   6, '15:00', '17:30',  3, 220, 205.00),
('LH1901', 'Frankfurt',  7, '10:00', '12:00',  2, 110, 175.00),
('AF2001', 'Paris',      7, '13:30', '16:00',  1, 130, 285.00);
GO

-- ============================================================
-- VIEWS
-- ============================================================

CREATE VIEW vw_CurseDetaliat AS
SELECT
    c.CursaID,
    c.Cod,
    c.Destinatie,
    c.ZiSaptamana,
    CASE c.ZiSaptamana
        WHEN 1 THEN 'Luni'
        WHEN 2 THEN 'Marti'
        WHEN 3 THEN 'Miercuri'
        WHEN 4 THEN 'Joi'
        WHEN 5 THEN 'Vineri'
        WHEN 6 THEN 'Sambata'
        WHEN 7 THEN 'Duminica'
    END AS NumeZi,
    c.OraPlecare,
    c.OraSosire,
    DATEDIFF(MINUTE,
        CAST(c.OraPlecare AS DATETIME),
        CASE WHEN c.OraSosire < c.OraPlecare
             THEN DATEADD(DAY,1,CAST(c.OraSosire AS DATETIME))
             ELSE CAST(c.OraSosire AS DATETIME)
        END) AS DurataMInute,
    a.Model AS AvionModel,
    a.Capacitate,
    c.LocuriOcupate,
    (a.Capacitate - c.LocuriOcupate) AS LocuriLibere,
    c.Pret,
    c.Status
FROM Cursa c
JOIN Avion a ON a.AvionID = c.AvionID;
GO

-- ============================================================
-- STORED PROCEDURES
-- ============================================================

-- SP: Adauga cursa noua
CREATE PROCEDURE sp_AdaugaCursa
    @Cod          NVARCHAR(20),
    @Destinatie   NVARCHAR(100),
    @ZiSaptamana  TINYINT,
    @OraPlecare   TIME,
    @OraSosire    TIME,
    @AvionID      INT,
    @LocuriOcupate INT = 0,
    @Pret         DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM Cursa WHERE Cod = @Cod)
    BEGIN
        RAISERROR('Codul cursei exista deja!',16,1);
        RETURN;
    END
    INSERT INTO Cursa (Cod,Destinatie,ZiSaptamana,OraPlecare,OraSosire,AvionID,LocuriOcupate,Pret)
    VALUES (@Cod,@Destinatie,@ZiSaptamana,@OraPlecare,@OraSosire,@AvionID,@LocuriOcupate,@Pret);
    SELECT SCOPE_IDENTITY() AS NewID;
END
GO

-- SP: Anuleaza cursa
CREATE PROCEDURE sp_AnuleazaCursa
    @Cod   NVARCHAR(20),
    @Motiv NVARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ID INT;
    SELECT @ID = CursaID FROM Cursa WHERE Cod = @Cod AND Status = 'Activa';
    IF @ID IS NULL
    BEGIN
        RAISERROR('Cursa nu a fost gasita sau este deja anulata!',16,1);
        RETURN;
    END
    INSERT INTO CursaAnulata (Cod,Destinatie,ZiSaptamana,OraPlecare,OraSosire,AvionModel,LocuriOcupate,Pret,Motiv)
    SELECT c.Cod,c.Destinatie,c.ZiSaptamana,c.OraPlecare,c.OraSosire,
           a.Model,c.LocuriOcupate,c.Pret,@Motiv
    FROM Cursa c JOIN Avion a ON a.AvionID=c.AvionID
    WHERE c.CursaID=@ID;

    DELETE FROM Cursa WHERE CursaID=@ID;
    SELECT @@ROWCOUNT AS Deleted;
END
GO

-- SP: Orar dupa destinatie
CREATE PROCEDURE sp_OrarDestinatie
    @Destinatie NVARCHAR(100)
AS
BEGIN
    SELECT * FROM vw_CurseDetaliat
    WHERE Destinatie LIKE '%' + @Destinatie + '%'
      AND Status = 'Activa'
    ORDER BY ZiSaptamana, OraPlecare;
END
GO

-- SP: Locuri libere dupa cod
CREATE PROCEDURE sp_LocuriLibere
    @Cod NVARCHAR(20)
AS
BEGIN
    SELECT Cod, Destinatie, NumeZi, LocuriLibere, Capacitate, LocuriOcupate
    FROM vw_CurseDetaliat
    WHERE Cod = @Cod;
END
GO

-- SP: Orar decolare dupa destinatie si interval orar
CREATE PROCEDURE sp_OrarDecolare
    @Destinatie NVARCHAR(100),
    @OraStart   TIME,
    @OraSfarsit TIME
AS
BEGIN
    SELECT * FROM vw_CurseDetaliat
    WHERE Destinatie LIKE '%' + @Destinatie + '%'
      AND OraPlecare BETWEEN @OraStart AND @OraSfarsit
      AND Status = 'Activa'
    ORDER BY ZiSaptamana, OraPlecare;
END
GO

-- SP: Cursa cu cea mai lunga durata
CREATE PROCEDURE sp_CursaCeaMaiLunga
AS
BEGIN
    SELECT TOP 1 * FROM vw_CurseDetaliat
    WHERE Status = 'Activa'
    ORDER BY DurataMInute DESC;
END
GO

-- SP: Pret mediu spre destinatie
CREATE PROCEDURE sp_PretMediu
    @Destinatie NVARCHAR(100)
AS
BEGIN
    SELECT Destinatie,
           AVG(Pret) AS PretMediu,
           COUNT(*)  AS NrCurse
    FROM Cursa
    WHERE Destinatie LIKE '%' + @Destinatie + '%'
      AND Status = 'Activa'
    GROUP BY Destinatie;
END
GO

-- SP: Curse Luni (for export)
CREATE PROCEDURE sp_CurseLuni
AS
BEGIN
    SELECT Cod, Destinatie, NumeZi, OraPlecare, OraSosire,
           AvionModel, Capacitate, LocuriLibere, Pret
    FROM vw_CurseDetaliat
    WHERE ZiSaptamana = 1 AND Status = 'Activa'
    ORDER BY OraPlecare;
END
GO

-- SP: Locuri disponibile toate cursele
CREATE PROCEDURE sp_LocuriDisponibile
AS
BEGIN
    SELECT Cod, Destinatie, NumeZi, AvionModel,
           Capacitate, LocuriOcupate, LocuriLibere
    FROM vw_CurseDetaliat
    WHERE Status = 'Activa'
    ORDER BY ZiSaptamana, OraPlecare;
END
GO

-- SP: Avioane la aeroport
CREATE PROCEDURE sp_AvioaneLaAeroport
AS
BEGIN
    SELECT COUNT(*) AS NrAvioane FROM Avion WHERE LaAeroport = 1;
    SELECT * FROM Avion WHERE LaAeroport = 1 ORDER BY Model;
END
GO

-- ============================================================
-- MAINTENANCE PLAN (Index rebuild + Statistics)
-- ============================================================

-- Run weekly:
ALTER INDEX ALL ON Cursa REBUILD;
ALTER INDEX ALL ON Avion REBUILD;
UPDATE STATISTICS Cursa;
UPDATE STATISTICS Avion;

-- Created: 2026
PRINT 'AeroportDBa created successfully! (2026)';
GO
