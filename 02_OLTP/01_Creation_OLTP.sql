-- Projet BI 01 : Analyse des événements de cybersécurité
-- Script de création de la base de données opérationnelle

-- Création de la base de données
CREATE DATABASE OLTP_Cybersecurite;
GO

-- Sélection de la base de données
USE OLTP_Cybersecurite;
GO

-- Vérification de la base de données active
SELECT DB_NAME() AS BaseActuelle;




---- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --  Création de la table Site
CREATE TABLE Site (
    IDSite INT IDENTITY(1,1) PRIMARY KEY
        CHECK (IDSite > 0),

    codeSite VARCHAR(10) UNIQUE NOT NULL
        CHECK (codeSite LIKE 'SIT-[0-9][0-9][0-9]'
               AND DATALENGTH(codeSite) = 7),

    nomSite NVARCHAR(100) NOT NULL
        CHECK (LEN(LTRIM(RTRIM(nomSite))) > 0),

    localisation NVARCHAR(100) NOT NULL
        CHECK (LEN(LTRIM(RTRIM(localisation))) > 0)
);
GO




-- -- -- -- -- -- -- -- -- -- -- -- -- -- Création de la table Actif
CREATE TABLE Actif (
    IDActif INT IDENTITY(1,1) PRIMARY KEY
        CHECK (IDActif > 0),

    codeActif VARCHAR(10) UNIQUE NOT NULL
        CHECK (codeActif LIKE 'AST-[0-9][0-9][0-9]'
               AND DATALENGTH(codeActif) = 7),

    nomActif NVARCHAR(100) NOT NULL
        CHECK (LEN(LTRIM(RTRIM(nomActif))) > 0),

    typeActif NVARCHAR(50) NOT NULL
        CHECK (typeActif IN (
            N'Serveur',
            N'Poste de travail',
            N'Équipement de sécurité'
        )),

    IDSite INT NOT NULL,

    CONSTRAINT FK_Actif_Site
        FOREIGN KEY (IDSite) REFERENCES Site(IDSite)
);
GO




-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- Création de la table CategorieEvenement
CREATE TABLE CategorieEvenement (
    IDCategorie INT IDENTITY(1,1) PRIMARY KEY
        CHECK (IDCategorie > 0),

    libelleCategorie NVARCHAR(50) UNIQUE NOT NULL
        CHECK (LEN(LTRIM(RTRIM(libelleCategorie))) > 0)
);
GO




---------------------------------------------- Création de la table Severite
CREATE TABLE Severite (
    IDSeverite INT IDENTITY(1,1) PRIMARY KEY
        CHECK (IDSeverite > 0),

    libelleSeverite NVARCHAR(20) UNIQUE NOT NULL
        CHECK (libelleSeverite IN (
            N'Faible',
            N'Moyenne',
            N'Élevée',
            N'Critique'
        ))
);
GO



-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- Création de la table StatutTraitement
CREATE TABLE StatutTraitement (
    IDStatut INT IDENTITY(1,1) PRIMARY KEY
        CHECK (IDStatut > 0),

    libelleStatut NVARCHAR(30) UNIQUE NOT NULL
        CHECK (libelleStatut IN (
            N'Non traité',
            N'En cours',
            N'Traité'
        ))
);
GO




-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- Création de la table EvenementSecurite
CREATE TABLE EvenementSecurite (
    IDEvenement INT IDENTITY(1,1) PRIMARY KEY
        CHECK (IDEvenement > 0),

    refEvenement VARCHAR(10) UNIQUE NOT NULL
        CHECK (refEvenement LIKE 'EVT-[0-9][0-9][0-9]'
               AND DATALENGTH(refEvenement) = 7),

    dateHeureEvenement DATETIME2(0) NOT NULL,

    IDActif INT NOT NULL,
    IDCategorie INT NOT NULL,
    IDSeverite INT NOT NULL,
    IDStatut INT NOT NULL,

    CONSTRAINT FK_Evenement_Actif
        FOREIGN KEY (IDActif) REFERENCES Actif(IDActif),

    CONSTRAINT FK_Evenement_Categorie
        FOREIGN KEY (IDCategorie)
        REFERENCES CategorieEvenement(IDCategorie),

    CONSTRAINT FK_Evenement_Severite
        FOREIGN KEY (IDSeverite)
        REFERENCES Severite(IDSeverite),

    CONSTRAINT FK_Evenement_Statut
        FOREIGN KEY (IDStatut)
        REFERENCES StatutTraitement(IDStatut)
);
GO




