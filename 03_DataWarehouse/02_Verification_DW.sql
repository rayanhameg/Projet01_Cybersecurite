-- Projet BI : Analyse des événements de cybersécurité.
-- Vérifications de l'entrepôt après les chargements SSIS.
-- Toutes les requêtes sont en lecture ; elles ne modifient pas les données.
USE DW_Cybersecurite;
GO

-- 1. Comptage des dimensions et des faits.
SELECT 'Dim_Date' AS TableDW, COUNT(*) AS NbLignes FROM dbo.Dim_Date
UNION ALL SELECT 'Dim_Actif', COUNT(*) FROM dbo.Dim_Actif
UNION ALL SELECT 'Dim_CategorieEvenement', COUNT(*) FROM dbo.Dim_CategorieEvenement
UNION ALL SELECT 'Dim_Severite', COUNT(*) FROM dbo.Dim_Severite
UNION ALL SELECT 'Dim_StatutTraitement', COUNT(*) FROM dbo.Dim_StatutTraitement
UNION ALL SELECT 'Dim_Outil', COUNT(*) FROM dbo.Dim_Outil
UNION ALL SELECT 'Dim_CategorieAlerte', COUNT(*) FROM dbo.Dim_CategorieAlerte
UNION ALL SELECT 'Dim_StatutAlerte', COUNT(*) FROM dbo.Dim_StatutAlerte
UNION ALL SELECT 'Fact_Evenement', COUNT(*) FROM dbo.Fact_Evenement
UNION ALL SELECT 'Fact_Alerte', COUNT(*) FROM dbo.Fact_Alerte;
GO

-- 2. Bilan des alertes rapprochées et non rapprochées.
SELECT COUNT(*) AS NbAlertes,
       SUM(CAST(EstRapprochee AS INT)) AS NbAlertesRapprochees,
       COUNT(*) - SUM(CAST(EstRapprochee AS INT)) AS NbAlertesNonRapprochees
FROM dbo.Fact_Alerte;
GO

-- 3. Unicité des références métiers des faits (aucune ligne attendue).
SELECT RefEvenement, COUNT(*) AS NbOccurrences
FROM dbo.Fact_Evenement GROUP BY RefEvenement HAVING COUNT(*) > 1;
SELECT RefAlerte, COUNT(*) AS NbOccurrences
FROM dbo.Fact_Alerte GROUP BY RefAlerte HAVING COUNT(*) > 1;
GO

-- 4. Vérification des contraintes référentielles du DW.
DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;
GO

-- 5. Bilan des versions d'actifs (SCD2).
SELECT COUNT(*) AS NbVersions,
       COUNT(DISTINCT CodeActif) AS NbActifsDistincts,
       SUM(CASE WHEN EstCourant = 1 THEN 1 ELSE 0 END) AS NbVersionsCourantes,
       SUM(CASE WHEN EstCourant = 0 THEN 1 ELSE 0 END) AS NbVersionsHistoriques
FROM dbo.Dim_Actif;

-- 6. Au maximum une version courante par actif (aucune ligne attendue).
SELECT CodeActif, COUNT(*) AS NbVersionsCourantes
FROM dbo.Dim_Actif WHERE EstCourant = 1
GROUP BY CodeActif HAVING COUNT(*) > 1;
GO

-- 7. Vérification des associations temporelles des faits (aucune ligne attendue).
SELECT f.RefEvenement, d.DateComplete, a.CodeActif, a.DateDebutValidite, a.DateFinValidite
FROM dbo.Fact_Evenement f
JOIN dbo.Dim_Date d ON f.DateKey = d.DateKey
JOIN dbo.Dim_Actif a ON f.ActifKey = a.ActifKey
WHERE d.DateComplete < a.DateDebutValidite
   OR (a.DateFinValidite IS NOT NULL AND d.DateComplete >= a.DateFinValidite);

SELECT f.RefAlerte, d.DateComplete, a.CodeActif, a.DateDebutValidite, a.DateFinValidite
FROM dbo.Fact_Alerte f
JOIN dbo.Dim_Date d ON f.DateKey = d.DateKey
JOIN dbo.Dim_Actif a ON f.ActifKey = a.ActifKey
WHERE d.DateComplete < a.DateDebutValidite
   OR (a.DateFinValidite IS NOT NULL AND d.DateComplete >= a.DateFinValidite);
GO

-- 8. Contrôle de la validité des mesures des alertes.
SELECT RefAlerte, ScoreRisque, DureeAnalyseMin
FROM dbo.Fact_Alerte
WHERE ScoreRisque < 0 OR ScoreRisque > 100 OR DureeAnalyseMin < 0;
GO

-- Chargement initial : 60 événements, 97 alertes, 56 rapprochées,
-- 25 versions d'actifs et 25 actifs distincts.
-- Après les tests SCD2 et incrémental : 61 événements, 98 alertes,
-- 57 rapprochées, 26 versions d'actifs et 25 actifs distincts.
