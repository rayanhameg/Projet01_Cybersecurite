-- Projet BI : Analyse des événements de cybersécurité.
-- Scénario de démonstration SCD2 et chargement incrémental.
-- IMPORTANT : exécuter chaque bloc séparément dans l'ordre indiqué,
-- en réalisant les exécutions SSIS intermédiaires. Ne pas exécuter d'un coup.
-- À utiliser sur les bases du projet après le chargement initial (package 03).
-- Ce test modifie des données de simulation et ne modifie pas le CSV original.

-- BLOC 1 : consulter l'état initial de AST-001.
USE DW_Cybersecurite;
GO
SELECT ActifKey, CodeActif, NomActif, CodeSite, NomSite,
       DateDebutValidite, DateFinValidite, EstCourant
FROM dbo.Dim_Actif
WHERE CodeActif = 'AST-001'
ORDER BY DateDebutValidite;
GO

-- BLOC 2 : simuler dans l'OLTP le transfert de AST-001 d'Alger à Oran.
USE OLTP_Cybersecurite;
GO
UPDATE dbo.Actif
SET IDSite = (
    SELECT IDSite FROM dbo.Site WHERE codeSite = 'SIT-003'
)
WHERE codeActif = 'AST-001';
GO

-- PAUSE : dans SSIS régler DateEffetChangement = 2026-07-01.
-- Exécuter 01_Extraction_OLTP, puis 02_Integration_CSV,
-- puis 04_Chargement_Incremental.
-- Ne pas réexécuter 03_Alimentation_DW.

-- BLOC 3 : vérifier les versions de l'actif.
USE DW_Cybersecurite;
GO
SELECT ActifKey, CodeActif, NomActif, CodeSite, NomSite,
       DateDebutValidite, DateFinValidite, EstCourant
FROM dbo.Dim_Actif
WHERE CodeActif = 'AST-001'
ORDER BY DateDebutValidite;

-- Vérifier que les anciens faits restent associés à Alger.
SELECT f.RefEvenement, d.DateComplete, f.ActifKey, a.CodeActif,
       a.NomSite, a.EstCourant
FROM dbo.Fact_Evenement f
JOIN dbo.Dim_Actif a ON f.ActifKey = a.ActifKey
JOIN dbo.Dim_Date d ON f.DateKey = d.DateKey
WHERE a.CodeActif = 'AST-001'
ORDER BY d.DateComplete;

SELECT f.RefAlerte, d.DateComplete, f.ActifKey, a.CodeActif,
       a.NomSite, a.EstCourant
FROM dbo.Fact_Alerte f
JOIN dbo.Dim_Actif a ON f.ActifKey = a.ActifKey
JOIN dbo.Dim_Date d ON f.DateKey = d.DateKey
WHERE a.CodeActif = 'AST-001'
ORDER BY d.DateComplete;
GO

-- BLOC 4 : simuler un nouvel événement après la date du transfert.
USE OLTP_Cybersecurite;
GO
INSERT INTO dbo.EvenementSecurite (
    refEvenement, dateHeureEvenement,
    IDActif, IDCategorie, IDSeverite, IDStatut
)
SELECT TOP (1)
    'EVT-061', '2026-07-15T10:00:00',
    e.IDActif, e.IDCategorie, e.IDSeverite, e.IDStatut
FROM dbo.EvenementSecurite e
JOIN dbo.Actif a ON e.IDActif = a.IDActif
WHERE a.codeActif = 'AST-001'
  AND NOT EXISTS (
      SELECT 1 FROM dbo.EvenementSecurite
      WHERE refEvenement = 'EVT-061'
  )
ORDER BY e.IDEvenement;
GO

-- PAUSE : exécuter 01_Extraction_OLTP puis 02_Integration_CSV.

-- BLOC 5 : simuler une nouvelle alerte directement dans l'ODS.
-- Exécuter après le package 02 afin de conserver le CSV original intact.
USE ODS_Cybersecurite;
GO
INSERT INTO dbo.ods_Alerte (
    RefAlerte, RefEvenement, CodeActif, DateAlerte,
    Outil, CategorieAlerte, ScoreRisque, DureeAnalyseMin,
    StatutAlerte, EstRapprochee
)
SELECT TOP (1)
    'ALT-101', 'EVT-061', 'AST-001', '2026-07-15',
    Outil, CategorieAlerte, 80, 30, StatutAlerte, 1
FROM dbo.ods_Alerte
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.ods_Alerte WHERE RefAlerte = 'ALT-101'
)
AND EXISTS (
    SELECT 1 FROM dbo.ods_EvenementSecurite e
    JOIN dbo.ods_Actif a ON e.IDActif = a.IDActif
    WHERE e.refEvenement = 'EVT-061' AND a.codeActif = 'AST-001'
)
ORDER BY RefAlerte;
GO

-- PAUSE : exécuter uniquement 04_Chargement_Incremental.

-- BLOC 6 : vérifier l'association des nouveaux faits à la version d'Oran.
USE DW_Cybersecurite;
GO
SELECT f.RefEvenement, d.DateComplete, a.CodeActif, a.NomSite, a.EstCourant
FROM dbo.Fact_Evenement f
JOIN dbo.Dim_Date d ON f.DateKey = d.DateKey
JOIN dbo.Dim_Actif a ON f.ActifKey = a.ActifKey
WHERE f.RefEvenement = 'EVT-061';

SELECT f.RefAlerte, d.DateComplete, a.CodeActif, a.NomSite, a.EstCourant
FROM dbo.Fact_Alerte f
JOIN dbo.Dim_Date d ON f.DateKey = d.DateKey
JOIN dbo.Dim_Actif a ON f.ActifKey = a.ActifKey
WHERE f.RefAlerte = 'ALT-101';
GO

-- Résultat attendu : les deux nouveaux faits sont associés à Oran.
-- AST-001 : version historique Alger (01/01/2026 au 01/07/2026),
-- puis version courante Oran (à partir du 01/07/2026).
-- Enfin, exécuter 02_Verification_DW.sql : 61 événements et 98 alertes.
