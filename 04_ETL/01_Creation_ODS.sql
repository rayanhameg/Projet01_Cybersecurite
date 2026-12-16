-- Création de la base ODS
CREATE DATABASE ODS_Cybersecurite;
GO

USE ODS_Cybersecurite;
GO

-- Vérification de la base actuelle
SELECT DB_NAME() AS BaseActuelle;




-----------------------------------------------


USE ODS_Cybersecurite;
GO

-- 1. Création de la table des sites
CREATE TABLE ods_Site (
    IDSite INT PRIMARY KEY,
    codeSite VARCHAR(10) NOT NULL UNIQUE,
    nomSite NVARCHAR(100) NOT NULL,
    localisation NVARCHAR(100) NOT NULL
);
GO

-- 2. Création de la table des actifs
CREATE TABLE ods_Actif (
    IDActif INT PRIMARY KEY,
    codeActif VARCHAR(10) NOT NULL UNIQUE,
    nomActif NVARCHAR(100) NOT NULL,
    typeActif NVARCHAR(50) NOT NULL,
    IDSite INT NOT NULL,

    CONSTRAINT FK_ods_Actif_Site
        FOREIGN KEY (IDSite)
        REFERENCES ods_Site(IDSite)
);
GO

-- 3. Création de la table des catégories
CREATE TABLE ods_CategorieEvenement (
    IDCategorie INT PRIMARY KEY,
    libelleCategorie NVARCHAR(50) NOT NULL UNIQUE
);
GO

-- 4. Création de la table des niveaux de sévérité
CREATE TABLE ods_Severite (
    IDSeverite INT PRIMARY KEY,
    libelleSeverite NVARCHAR(20) NOT NULL UNIQUE
);
GO

-- 5. Création de la table des statuts
CREATE TABLE ods_StatutTraitement (
    IDStatut INT PRIMARY KEY,
    libelleStatut NVARCHAR(30) NOT NULL UNIQUE
);
GO

-- 6. Création de la table des événements
CREATE TABLE ods_EvenementSecurite (
    IDEvenement INT PRIMARY KEY,
    refEvenement VARCHAR(10) NOT NULL UNIQUE,
    dateHeureEvenement DATETIME2(0) NOT NULL,
    IDActif INT NOT NULL,
    IDCategorie INT NOT NULL,
    IDSeverite INT NOT NULL,
    IDStatut INT NOT NULL,

    CONSTRAINT FK_ods_Evenement_Actif
        FOREIGN KEY (IDActif)
        REFERENCES ods_Actif(IDActif),

    CONSTRAINT FK_ods_Evenement_Categorie
        FOREIGN KEY (IDCategorie)
        REFERENCES ods_CategorieEvenement(IDCategorie),

    CONSTRAINT FK_ods_Evenement_Severite
        FOREIGN KEY (IDSeverite)
        REFERENCES ods_Severite(IDSeverite),

    CONSTRAINT FK_ods_Evenement_Statut
        FOREIGN KEY (IDStatut)
        REFERENCES ods_StatutTraitement(IDStatut)
);
GO


-- Vérification des tables internes
SELECT name AS NomTable
FROM sys.tables
ORDER BY name;

-- Vérification des contraintes
SELECT
    CONSTRAINT_TYPE AS TypeContrainte,
    COUNT(*) AS Nombre
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
GROUP BY CONSTRAINT_TYPE;


-----------------------------------------------
USE ODS_Cybersecurite;
GO

-- Création de la zone de staging des alertes externes
CREATE TABLE stg_Alertes (
    IDStaging INT IDENTITY(1,1) PRIMARY KEY,

    -- Données brutes du fichier CSV
    Ref_Alerte NVARCHAR(100) NULL,
    Ref_Evenement NVARCHAR(100) NULL,
    Code_Actif NVARCHAR(100) NULL,
    Date_Alerte NVARCHAR(100) NULL,
    Outil NVARCHAR(100) NULL,
    Categorie_Alerte NVARCHAR(100) NULL,
    Score_Risque NVARCHAR(100) NULL,
    Duree_Analyse_Min NVARCHAR(100) NULL,
    Statut_Alerte NVARCHAR(100) NULL,

    -- Informations de traçabilité
    NomFichier NVARCHAR(255) NOT NULL,
    DateExtraction DATETIME2(0) NOT NULL
        CONSTRAINT DF_Staging_DateExtraction
        DEFAULT SYSDATETIME()
);
GO


-- Vérification de la structure du staging
EXEC sp_help 'dbo.stg_Alertes';

-- Vérification du nombre de colonnes
SELECT COUNT(*) AS NombreColonnes
FROM sys.columns
WHERE object_id = OBJECT_ID('dbo.stg_Alertes');

-- Vérification du nombre de lignes
SELECT COUNT(*) AS NombreLignes
FROM dbo.stg_Alertes;


--------------------------------------------

USE ODS_Cybersecurite;
GO

-- Création de la table des alertes préparées
CREATE TABLE ods_Alerte (
    RefAlerte VARCHAR(10) PRIMARY KEY,
    RefEvenement VARCHAR(50) NULL,
    CodeActif VARCHAR(10) NOT NULL,
    DateAlerte DATE NOT NULL,
    Outil NVARCHAR(50) NOT NULL,
    CategorieAlerte NVARCHAR(50) NOT NULL,
    ScoreRisque DECIMAL(5,2) NULL,
    DureeAnalyseMin INT NULL,
    StatutAlerte NVARCHAR(30) NOT NULL,
    EstRapprochee BIT NOT NULL,

    -- Vérification de l'existence de l'actif
    CONSTRAINT FK_ods_Alerte_Actif
        FOREIGN KEY (CodeActif)
        REFERENCES ods_Actif(codeActif),

    -- Vérification du score de risque
    CONSTRAINT CK_ods_Alerte_Score
        CHECK (ScoreRisque BETWEEN 0 AND 100),

    -- Vérification de la durée d'analyse
    CONSTRAINT CK_ods_Alerte_Duree
        CHECK (DureeAnalyseMin >= 0),

    -- Cohérence du rapprochement
    CONSTRAINT CK_ods_Alerte_Rapprochement
        CHECK (EstRapprochee = 0 OR RefEvenement IS NOT NULL)
);
GO



-- Vérification de la structure
EXEC sp_help 'dbo.ods_Alerte';

-- Vérification des contraintes
EXEC sp_helpconstraint 'dbo.ods_Alerte';

-- Vérification du nombre de colonnes
SELECT COUNT(*) AS NombreColonnes
FROM sys.columns
WHERE object_id = OBJECT_ID('dbo.ods_Alerte');




------------------------------------------------------

USE ODS_Cybersecurite;
GO

-- Création du journal des traitements ETL
CREATE TABLE etl_Journal (

    -- Identification du traitement
    IDExecution INT IDENTITY(1,1) PRIMARY KEY,
    NomPackage NVARCHAR(100) NOT NULL,
    NomTraitement NVARCHAR(100) NOT NULL,
    DateDebut DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    DateFin DATETIME2(0) NULL,
    StatutExecution NVARCHAR(20) NOT NULL DEFAULT N'En cours',

    -- Suivi des volumes traités
    NbExtraits INT NOT NULL DEFAULT 0,
    NbCharges INT NOT NULL DEFAULT 0,
    NbInseres INT NOT NULL DEFAULT 0,
    NbMisAJour INT NOT NULL DEFAULT 0,
    NbInchanges INT NOT NULL DEFAULT 0,

    -- Suivi de la qualité des données
    NbCorriges INT NOT NULL DEFAULT 0,
    NbRejetes INT NOT NULL DEFAULT 0,
    NbQuarantaine INT NOT NULL DEFAULT 0,
    NbErreurs INT NOT NULL DEFAULT 0,

    -- Suivi de l'historisation SCD type 2
    NbVersionsCreees INT NOT NULL DEFAULT 0,
    NbVersionsCloturees INT NOT NULL DEFAULT 0,
    DateEffetChangement DATE NULL,

    -- Informations complémentaires
    Message NVARCHAR(2000) NULL,

    -- Contrôle du statut d'exécution
    CONSTRAINT CK_Journal_Statut
        CHECK (StatutExecution IN
        (N'En cours', N'Succès', N'Échec')),

    -- Contrôle de la période d'exécution
    CONSTRAINT CK_Journal_Dates
        CHECK (DateFin IS NULL OR DateFin >= DateDebut),

    -- Contrôle des compteurs
    CONSTRAINT CK_Journal_Compteurs
        CHECK (
            NbExtraits >= 0
            AND NbCharges >= 0
            AND NbInseres >= 0
            AND NbMisAJour >= 0
            AND NbInchanges >= 0
            AND NbCorriges >= 0
            AND NbRejetes >= 0
            AND NbQuarantaine >= 0
            AND NbErreurs >= 0
            AND NbVersionsCreees >= 0
            AND NbVersionsCloturees >= 0
        )
);
GO




-- Vérification de la structure
EXEC sp_help 'dbo.etl_Journal';

-- Vérification des contraintes
EXEC sp_helpconstraint 'dbo.etl_Journal';

-- Vérification du nombre de colonnes
SELECT COUNT(*) AS NombreColonnes
FROM sys.columns
WHERE object_id = OBJECT_ID('dbo.etl_Journal');







--------------------------------------------------


USE ODS_Cybersecurite;
GO

-- Création de la table des rejets
CREATE TABLE ods_Rejet (

    -- Identification du rejet
    IDRejet INT IDENTITY(1,1) PRIMARY KEY,
    IDExecution INT NOT NULL,
    IDStaging INT NOT NULL,

    -- Conservation des données brutes
    Ref_Alerte NVARCHAR(100) NULL,
    Ref_Evenement NVARCHAR(100) NULL,
    Code_Actif NVARCHAR(100) NULL,
    Date_Alerte NVARCHAR(100) NULL,
    Outil NVARCHAR(100) NULL,
    Categorie_Alerte NVARCHAR(100) NULL,
    Score_Risque NVARCHAR(100) NULL,
    Duree_Analyse_Min NVARCHAR(100) NULL,
    Statut_Alerte NVARCHAR(100) NULL,

    -- Informations de traçabilité
    NomFichier NVARCHAR(255) NOT NULL,
    DateExtraction DATETIME2(0) NOT NULL,
    MotifRejet NVARCHAR(500) NOT NULL,
    DateRejet DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),

    -- Association avec le journal ETL
    CONSTRAINT FK_Rejet_Journal
        FOREIGN KEY (IDExecution)
        REFERENCES etl_Journal(IDExecution)
);
GO




-- Vérification de la structure
EXEC sp_help 'dbo.ods_Rejet';

-- Vérification des contraintes
EXEC sp_helpconstraint 'dbo.ods_Rejet';

-- Vérification du nombre de colonnes
SELECT COUNT(*) AS NombreColonnes
FROM sys.columns
WHERE object_id = OBJECT_ID('dbo.ods_Rejet');



------------------------------------------------------
USE ODS_Cybersecurite;
GO

-- Création de la table de mise en quarantaine
CREATE TABLE ods_Quarantaine (

    -- Identification de la mise en quarantaine
    IDQuarantaine INT IDENTITY(1,1) PRIMARY KEY,
    IDExecution INT NOT NULL,
    IDStaging INT NOT NULL,

    -- Conservation des données brutes
    Ref_Alerte NVARCHAR(100) NULL,
    Ref_Evenement NVARCHAR(100) NULL,
    Code_Actif NVARCHAR(100) NULL,
    Date_Alerte NVARCHAR(100) NULL,
    Outil NVARCHAR(100) NULL,
    Categorie_Alerte NVARCHAR(100) NULL,
    Score_Risque NVARCHAR(100) NULL,
    Duree_Analyse_Min NVARCHAR(100) NULL,
    Statut_Alerte NVARCHAR(100) NULL,

    -- Informations de traçabilité
    NomFichier NVARCHAR(255) NOT NULL,
    DateExtraction DATETIME2(0) NOT NULL,
    MotifQuarantaine NVARCHAR(500) NOT NULL,
    DateQuarantaine DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),

    -- Suivi de la résolution
    StatutResolution NVARCHAR(20) NOT NULL DEFAULT N'En attente',
    DateResolution DATETIME2(0) NULL,
    CommentaireResolution NVARCHAR(500) NULL,

    -- Association avec le journal ETL
    CONSTRAINT FK_Quarantaine_Journal
        FOREIGN KEY (IDExecution)
        REFERENCES etl_Journal(IDExecution),

    -- Contrôle du statut de résolution
    CONSTRAINT CK_Quarantaine_Statut
        CHECK (StatutResolution IN
        (N'En attente', N'Validée', N'Rejetée')),

    -- Cohérence de la résolution
    CONSTRAINT CK_Quarantaine_Resolution
        CHECK (
            (StatutResolution = N'En attente'
             AND DateResolution IS NULL)
            OR
            (StatutResolution IN (N'Validée', N'Rejetée')
             AND DateResolution IS NOT NULL
             AND DateResolution >= DateQuarantaine)
        )
);
GO



-- Vérification de la structure
EXEC sp_help 'dbo.ods_Quarantaine';

-- Vérification des contraintes
EXEC sp_helpconstraint 'dbo.ods_Quarantaine';

-- Vérification du nombre de colonnes
SELECT COUNT(*) AS NombreColonnes
FROM sys.columns
WHERE object_id = OBJECT_ID('dbo.ods_Quarantaine');





---------------------------------------------



USE ODS_Cybersecurite;
GO

-- Vérification des tables et de leurs colonnes
SELECT
    t.name AS NomTable,
    COUNT(c.column_id) AS NombreColonnes
FROM sys.tables t
JOIN sys.columns c
    ON t.object_id = c.object_id
WHERE t.name <> 'sysdiagrams'
GROUP BY t.name
ORDER BY t.name;



-- Nombre total de tables
SELECT COUNT(*) AS NombreTables
FROM sys.tables
WHERE name <> 'sysdiagrams';

-- Nombre total de colonnes
SELECT COUNT(*) AS NombreColonnes
FROM sys.columns c
JOIN sys.tables t
    ON c.object_id = t.object_id
WHERE t.name <> 'sysdiagrams';

-- Nombre de contraintes par type
SELECT
    CONSTRAINT_TYPE AS TypeContrainte,
    COUNT(*) AS Nombre
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE TABLE_NAME <> 'sysdiagrams'
GROUP BY CONSTRAINT_TYPE;

-- Nombre de contraintes DEFAULT
SELECT COUNT(*) AS NombreDefault
FROM sys.default_constraints;