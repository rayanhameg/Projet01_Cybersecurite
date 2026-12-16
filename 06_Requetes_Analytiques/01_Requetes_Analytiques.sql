-- Projet BI : Analyse des événements de cybersécurité
-- Vérification relationnelle des neuf analyses MDX
-- Exécuter dans le moteur de base de données SQL Server.
-- Les requêtes sont uniquement en lecture.

USE DW_Cybersecurite;
GO

-- Q1 : bilan global des événements, alertes et alertes rapprochées.
SELECT
    (SELECT COUNT(*) FROM dbo.Fact_Evenement) AS NbEvenements,
    COUNT(*) AS NbAlertes,
    COALESCE(SUM(CAST(EstRapprochee AS INT)), 0) AS NbAlertesRapprochees
FROM dbo.Fact_Alerte;
GO

-- Q2 : évolution mensuelle.
-- Agréger séparément les deux tables de faits pour éviter les multiplications.
WITH E AS (
    SELECT d.MoisKey, COUNT(*) AS NbEvenements
    FROM dbo.Fact_Evenement f
    JOIN dbo.Dim_Date d ON f.DateKey = d.DateKey
    GROUP BY d.MoisKey
), A AS (
    SELECT d.MoisKey, COUNT(*) AS NbAlertes,
           SUM(CAST(f.EstRapprochee AS INT)) AS NbAlertesRapprochees
    FROM dbo.Fact_Alerte f
    JOIN dbo.Dim_Date d ON f.DateKey = d.DateKey
    GROUP BY d.MoisKey
), M AS (
    SELECT DISTINCT MoisKey, Annee, NomMois
    FROM dbo.Dim_Date
)
SELECT m.Annee, m.NomMois,
       COALESCE(e.NbEvenements, 0) AS NbEvenements,
       COALESCE(a.NbAlertes, 0) AS NbAlertes,
       COALESCE(a.NbAlertesRapprochees, 0) AS NbAlertesRapprochees
FROM M m
LEFT JOIN E e ON m.MoisKey = e.MoisKey
LEFT JOIN A a ON m.MoisKey = a.MoisKey
WHERE e.MoisKey IS NOT NULL OR a.MoisKey IS NOT NULL
ORDER BY m.MoisKey;
GO

-- Q3 : répartition des événements et alertes par site.
-- Utiliser ActifKey : les faits restent associés à la version historique correcte.
WITH E AS (
    SELECT d.CodeSite, COUNT(*) AS NbEvenements
    FROM dbo.Fact_Evenement f
    JOIN dbo.Dim_Actif d ON f.ActifKey = d.ActifKey
    GROUP BY d.CodeSite
), A AS (
    SELECT d.CodeSite, COUNT(*) AS NbAlertes,
           SUM(CAST(f.EstRapprochee AS INT)) AS NbAlertesRapprochees
    FROM dbo.Fact_Alerte f
    JOIN dbo.Dim_Actif d ON f.ActifKey = d.ActifKey
    GROUP BY d.CodeSite
), S AS (
    SELECT DISTINCT CodeSite, NomSite FROM dbo.Dim_Actif
)
SELECT s.CodeSite, s.NomSite,
       COALESCE(e.NbEvenements, 0) AS NbEvenements,
       COALESCE(a.NbAlertes, 0) AS NbAlertes,
       COALESCE(a.NbAlertesRapprochees, 0) AS NbAlertesRapprochees
FROM S s
LEFT JOIN E e ON s.CodeSite = e.CodeSite
LEFT JOIN A a ON s.CodeSite = a.CodeSite
WHERE e.CodeSite IS NOT NULL OR a.CodeSite IS NOT NULL
ORDER BY s.CodeSite;
GO

-- Q4 : événements par catégorie et sévérité.
SELECT c.LibelleCategorie,
       SUM(CASE WHEN s.LibelleSeverite = N'Faible' THEN 1 ELSE 0 END) AS Faible,
       SUM(CASE WHEN s.LibelleSeverite = N'Moyenne' THEN 1 ELSE 0 END) AS Moyenne,
       SUM(CASE WHEN s.LibelleSeverite = N'Élevée' THEN 1 ELSE 0 END) AS Elevee,
       SUM(CASE WHEN s.LibelleSeverite = N'Critique' THEN 1 ELSE 0 END) AS Critique
FROM dbo.Fact_Evenement f
JOIN dbo.Dim_CategorieEvenement c ON f.CategorieEvenementKey = c.CategorieEvenementKey
JOIN dbo.Dim_Severite s ON f.SeveriteKey = s.SeveriteKey
GROUP BY c.LibelleCategorie
ORDER BY c.LibelleCategorie;
GO

-- Q5 : événements par statut de traitement et pourcentage du total.
SELECT s.LibelleStatut,
       COUNT(*) AS NbEvenements,
       CAST(100.0 * COUNT(*) /
            NULLIF((SELECT COUNT(*) FROM dbo.Fact_Evenement), 0)
            AS DECIMAL(5,2)) AS PourcentageEvenements
FROM dbo.Fact_Evenement f
JOIN dbo.Dim_StatutTraitement s ON f.StatutTraitementKey = s.StatutTraitementKey
GROUP BY s.LibelleStatut
ORDER BY s.LibelleStatut;
GO

-- Q6 : alertes et taux de rapprochement par outil.
SELECT o.NomOutil,
       COUNT(*) AS NbAlertes,
       SUM(CAST(f.EstRapprochee AS INT)) AS NbAlertesRapprochees,
       CAST(100.0 * SUM(CAST(f.EstRapprochee AS INT)) /
            NULLIF(COUNT(*), 0) AS DECIMAL(5,2)) AS TauxRapprochement
FROM dbo.Fact_Alerte f
JOIN dbo.Dim_Outil o ON f.OutilKey = o.OutilKey
GROUP BY o.NomOutil
ORDER BY o.NomOutil;
GO

-- Q7 : cinq actifs ayant le plus d'événements.
-- CodeActif regroupe les versions SCD2. En cas d'égalité, l'ordre SQL est
-- déterminé par CodeActif ; TOPCOUNT en MDX peut départager autrement.
WITH E AS (
    SELECT d.CodeActif, COUNT(*) AS NbEvenements
    FROM dbo.Fact_Evenement f
    JOIN dbo.Dim_Actif d ON f.ActifKey = d.ActifKey
    GROUP BY d.CodeActif
), A AS (
    SELECT d.CodeActif, COUNT(*) AS NbAlertes,
           SUM(CAST(f.EstRapprochee AS INT)) AS NbAlertesRapprochees
    FROM dbo.Fact_Alerte f
    JOIN dbo.Dim_Actif d ON f.ActifKey = d.ActifKey
    GROUP BY d.CodeActif
)
SELECT TOP (5) e.CodeActif, e.NbEvenements,
       COALESCE(a.NbAlertes, 0) AS NbAlertes,
       COALESCE(a.NbAlertesRapprochees, 0) AS NbAlertesRapprochees
FROM E e
LEFT JOIN A a ON e.CodeActif = a.CodeActif
ORDER BY e.NbEvenements DESC, e.CodeActif;
GO

-- Q8 : analyse des alertes par site (moyennes et rapprochement).
-- AVG ignore les NULL ; aucune durée manquante n'est remplacée par zéro.
SELECT d.CodeSite, d.NomSite, COUNT(*) AS NbAlertes,
       CAST(AVG(f.ScoreRisque) AS DECIMAL(10,2)) AS ScoreRisqueMoyen,
       CAST(AVG(CAST(f.DureeAnalyseMin AS DECIMAL(10,2)))
            AS DECIMAL(10,2)) AS DureeMoyenneAnalyse,
       CAST(100.0 * SUM(CAST(f.EstRapprochee AS INT)) /
            NULLIF(COUNT(*), 0) AS DECIMAL(5,2)) AS TauxRapprochement
FROM dbo.Fact_Alerte f
JOIN dbo.Dim_Actif d ON f.ActifKey = d.ActifKey
GROUP BY d.CodeSite, d.NomSite
ORDER BY d.CodeSite;
GO

-- Q9 : vérification de l'historisation de l'actif AST-001 par site.
-- Les comptages portent sur les clés de chaque version, pas seulement sur
-- la version courante, afin de conserver l'ancienne localisation des faits.
SELECT d.CodeActif, d.CodeSite, d.NomSite, d.Localisation,
       d.DateDebutValidite, d.DateFinValidite, d.EstCourant,
       (SELECT COUNT(*) FROM dbo.Fact_Evenement e
        WHERE e.ActifKey = d.ActifKey) AS NbEvenements,
       (SELECT COUNT(*) FROM dbo.Fact_Alerte a
        WHERE a.ActifKey = d.ActifKey) AS NbAlertes,
       (SELECT COUNT(*) FROM dbo.Fact_Alerte a
        WHERE a.ActifKey = d.ActifKey AND a.EstRapprochee = 1) AS NbAlertesRapprochees
FROM dbo.Dim_Actif d
WHERE d.CodeActif = 'AST-001'
ORDER BY d.DateDebutValidite;
GO
