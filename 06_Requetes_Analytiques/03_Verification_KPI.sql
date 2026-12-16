-- Projet BI : Analyse des événements de cybersécurité
-- Vérification SQL des cinq mesures calculées utilisées dans le cube.
-- Quatre de ces mesures constituent les KPI du projet.
-- Exécuter dans SQL Server après le chargement du DW.

USE DW_Cybersecurite;
GO

-- Mesures issues des alertes.
-- Les moyennes portent uniquement sur les scores et durées renseignés.
SELECT
    CAST(100.0 * SUM(CAST(EstRapprochee AS INT)) /
         NULLIF(COUNT(*), 0) AS DECIMAL(5,2)) AS TauxRapprochement,
    CAST(AVG(ScoreRisque) AS DECIMAL(10,2)) AS ScoreRisqueMoyen,
    CAST(AVG(CAST(DureeAnalyseMin AS DECIMAL(10,2)))
         AS DECIMAL(10,2)) AS DureeMoyenneAnalyse
FROM dbo.Fact_Alerte;
GO

-- Mesures issues des événements.
SELECT
    CAST(100.0 * SUM(CASE WHEN s.LibelleStatut = N'Traité'
         THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0)
         AS DECIMAL(5,2)) AS TauxTraitement,
    CAST(100.0 * SUM(CASE WHEN v.LibelleSeverite = N'Critique'
         THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0)
         AS DECIMAL(5,2)) AS TauxEvenementsCritiques
FROM dbo.Fact_Evenement f
JOIN dbo.Dim_StatutTraitement s ON f.StatutTraitementKey = s.StatutTraitementKey
JOIN dbo.Dim_Severite v ON f.SeveriteKey = v.SeveriteKey;
GO

-- Valeurs observées après le test de chargement incrémental et de SCD2 :
-- Taux de rapprochement : 58,16 %
-- Score de risque moyen : 56,61
-- Durée moyenne analyse : 53,75 min
-- Taux de traitement : 70,49 %
-- Taux événements critiques : 11,48 %
--
-- Objectifs des quatre KPI définis dans SSAS :
-- Rapprochement >= 80 % ; traitement >= 90 % ;
-- durée moyenne <= 45 min ; événements critiques <= 10 %.
-- Le score de risque moyen est une mesure calculée, pas un cinquième KPI.
-- Les valeurs évoluent avec les données chargées.
