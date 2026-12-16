-- Création de la base de données décisionnelle
CREATE DATABASE DW_Cybersecurite;
GO

-- Sélection de la base de données
USE DW_Cybersecurite;
GO

-- Vérification de la base sélectionnée
SELECT DB_NAME() AS BaseActuelle;




USE DW_Cybersecurite;
GO

-- Création de la dimension Date
CREATE TABLE Dim_Date (
    DateKey INT PRIMARY KEY,
    DateComplete DATE NOT NULL UNIQUE,
    Jour TINYINT NOT NULL,
    NumMois TINYINT NOT NULL,
    NomMois NVARCHAR(15) NOT NULL,
    Trimestre TINYINT NOT NULL,
    Annee SMALLINT NOT NULL,
    MoisKey INT NOT NULL,
    TrimestreKey INT NOT NULL,

    -- Contraintes de validité
    CHECK (Jour BETWEEN 1 AND 31),
    CHECK (NumMois BETWEEN 1 AND 12),
    CHECK (Trimestre BETWEEN 1 AND 4)
);
GO




-- Vérification de la structure de Dim_Date
EXEC sp_help 'Dim_Date';


---------------------------------------------------

USE DW_Cybersecurite;
GO

-- Création de la dimension Actif
CREATE TABLE Dim_Actif (
    ActifKey INT IDENTITY(1,1) PRIMARY KEY,
    CodeActif VARCHAR(10) NOT NULL,
    NomActif NVARCHAR(100) NOT NULL,
    TypeActif NVARCHAR(50) NOT NULL,
    CodeSite VARCHAR(10) NOT NULL,
    NomSite NVARCHAR(100) NOT NULL,
    Localisation NVARCHAR(100) NOT NULL,

    -- Attributs d'historisation SCD type 2
    DateDebutValidite DATE NOT NULL,
    DateFinValidite DATE NULL,
    EstCourant BIT NOT NULL,

    -- Unicité de chaque version
    CONSTRAINT UQ_Actif_Version
        UNIQUE (CodeActif, DateDebutValidite),

    -- Validité de la période
    CONSTRAINT CK_Actif_Periode
        CHECK (DateFinValidite IS NULL
            OR DateFinValidite > DateDebutValidite),

    -- Cohérence de la version courante
    CONSTRAINT CK_Actif_EstCourant
        CHECK (
            (EstCourant = 1 AND DateFinValidite IS NULL)
            OR
            (EstCourant = 0 AND DateFinValidite IS NOT NULL)
        )
);
GO

-- Au maximum une version courante par actif
CREATE UNIQUE INDEX UX_Actif_Courant
ON Dim_Actif (CodeActif)
WHERE EstCourant = 1;
GO

-- Vérification de la structure
EXEC sp_help 'Dim_Actif';




USE DW_Cybersecurite;
GO

-- Dimension Catégorie des événements
CREATE TABLE Dim_CategorieEvenement (
    CategorieEvenementKey INT IDENTITY(1,1) PRIMARY KEY,
    LibelleCategorie NVARCHAR(50) NOT NULL UNIQUE
);
GO

-- Dimension Sévérité
CREATE TABLE Dim_Severite (
    SeveriteKey INT IDENTITY(1,1) PRIMARY KEY,
    LibelleSeverite NVARCHAR(20) NOT NULL UNIQUE
);
GO

-- Dimension Statut de traitement
CREATE TABLE Dim_StatutTraitement (
    StatutTraitementKey INT IDENTITY(1,1) PRIMARY KEY,
    LibelleStatut NVARCHAR(30) NOT NULL UNIQUE
);
GO




-- Dimension Outil de détection
CREATE TABLE Dim_Outil (
    OutilKey INT IDENTITY(1,1) PRIMARY KEY,
    NomOutil NVARCHAR(50) NOT NULL UNIQUE
);
GO

-- Dimension Catégorie des alertes
CREATE TABLE Dim_CategorieAlerte (
    CategorieAlerteKey INT IDENTITY(1,1) PRIMARY KEY,
    LibelleCategorieAlerte NVARCHAR(50) NOT NULL UNIQUE
);
GO

-- Dimension Statut des alertes
CREATE TABLE Dim_StatutAlerte (
    StatutAlerteKey INT IDENTITY(1,1) PRIMARY KEY,
    LibelleStatutAlerte NVARCHAR(30) NOT NULL UNIQUE
);
GO


-- Affichage des tables créées dans le DW
SELECT name AS NomTable
FROM sys.tables
ORDER BY name;


----------------------------------------------

USE DW_Cybersecurite;
GO

-- Création de la table de faits des événements
CREATE TABLE Fact_Evenement (
    RefEvenement VARCHAR(10) PRIMARY KEY,
    DateKey INT NOT NULL,
    ActifKey INT NOT NULL,
    CategorieEvenementKey INT NOT NULL,
    SeveriteKey INT NOT NULL,
    StatutTraitementKey INT NOT NULL,

    -- Clés étrangères
    CONSTRAINT FK_Evenement_Date
        FOREIGN KEY (DateKey)
        REFERENCES Dim_Date(DateKey),

    CONSTRAINT FK_Evenement_Actif
        FOREIGN KEY (ActifKey)
        REFERENCES Dim_Actif(ActifKey),

    CONSTRAINT FK_Evenement_Categorie
        FOREIGN KEY (CategorieEvenementKey)
        REFERENCES Dim_CategorieEvenement(CategorieEvenementKey),

    CONSTRAINT FK_Evenement_Severite
        FOREIGN KEY (SeveriteKey)
        REFERENCES Dim_Severite(SeveriteKey),

    CONSTRAINT FK_Evenement_Statut
        FOREIGN KEY (StatutTraitementKey)
        REFERENCES Dim_StatutTraitement(StatutTraitementKey)
);
GO








-- Création de la table de faits des alertes
CREATE TABLE Fact_Alerte (
    RefAlerte VARCHAR(10) PRIMARY KEY,
    DateKey INT NOT NULL,
    ActifKey INT NOT NULL,
    OutilKey INT NOT NULL,
    CategorieAlerteKey INT NOT NULL,
    StatutAlerteKey INT NOT NULL,
    RefEvenement VARCHAR(50) NULL,
    ScoreRisque DECIMAL(5,2) NULL,
    DureeAnalyseMin INT NULL,
    EstRapprochee BIT NOT NULL,

    -- Clés étrangères
    CONSTRAINT FK_Alerte_Date
        FOREIGN KEY (DateKey)
        REFERENCES Dim_Date(DateKey),

    CONSTRAINT FK_Alerte_Actif
        FOREIGN KEY (ActifKey)
        REFERENCES Dim_Actif(ActifKey),

    CONSTRAINT FK_Alerte_Outil
        FOREIGN KEY (OutilKey)
        REFERENCES Dim_Outil(OutilKey),

    CONSTRAINT FK_Alerte_Categorie
        FOREIGN KEY (CategorieAlerteKey)
        REFERENCES Dim_CategorieAlerte(CategorieAlerteKey),

    CONSTRAINT FK_Alerte_Statut
        FOREIGN KEY (StatutAlerteKey)
        REFERENCES Dim_StatutAlerte(StatutAlerteKey),

    -- Contraintes de validité des mesures
    CONSTRAINT CK_Alerte_Score
        CHECK (ScoreRisque BETWEEN 0 AND 100),

    CONSTRAINT CK_Alerte_Duree
        CHECK (DureeAnalyseMin >= 0)
);
GO





-- Affichage des tables du Data Warehouse
SELECT name AS NomTable
FROM sys.tables
ORDER BY name;


----------------------------------------------
USE DW_Cybersecurite;
GO

-- Vérification du nombre de tables
SELECT COUNT(*) AS NombreTables
FROM sys.tables;



-- Comptage des contraintes par type
SELECT
    CONSTRAINT_TYPE AS TypeContrainte,
    COUNT(*) AS Nombre
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
GROUP BY CONSTRAINT_TYPE
ORDER BY CONSTRAINT_TYPE;







-- Vérification des relations entre les faits et les dimensions
SELECT
    fk.name AS NomContrainte,
    OBJECT_NAME(fk.parent_object_id) AS TableFait,
    OBJECT_NAME(fk.referenced_object_id) AS TableDimension
FROM sys.foreign_keys fk
ORDER BY TableFait, TableDimension;



-- Vérification de la structure des tables
SELECT
    TABLE_NAME AS NomTable,
    COUNT(*) AS NombreColonnes
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
GROUP BY TABLE_NAME
ORDER BY TABLE_NAME;


SELECT
    @@SERVERNAME AS NomServeur,
    DB_NAME() AS BaseActuelle;


SELECT name
FROM sys.databases
ORDER BY name;


SELECT
    SERVERPROPERTY('ServerName') AS NomServeur,
    DB_NAME() AS BaseActuelle,
    DB_ID('DW_Cybersecurite') AS ID_Base;


-- Vérification du nombre total de colonnes métier
SELECT COUNT(*) AS NombreColonnes
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND (TABLE_NAME LIKE 'Dim[_]%' OR TABLE_NAME LIKE 'Fact[_]%');

-- Vérification de l'index unique filtré (hors contraintes UNIQUE)
SELECT name AS NomIndex, is_unique, has_filter, filter_definition
FROM sys.indexes
WHERE object_id = OBJECT_ID('dbo.Dim_Actif')
  AND name = 'UX_Actif_Courant';

-- Vérification des contraintes de Dim_Actif
EXEC sp_helpconstraint 'dbo.Dim_Actif';
GO
