-- Projet BI 01 : Analyse des événements de cybersécurité
-- Script de vérification de la structure de la base OLTP

-- Sélection de la base de données opérationnelle
USE OLTP_Cybersecurite;
GO

-- 1. Vérification des tables créées
-- Afficher les noms des six tables de la base OLTP
SELECT name AS NomTable
FROM sys.tables
ORDER BY name;


-- 2. Vérification des contraintes d'intégrité
-- Afficher le nom et le type des contraintes de chaque table
SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
ORDER BY TABLE_NAME, CONSTRAINT_TYPE;


-- 3. Vérification du nombre de contraintes par type
-- Compter les clés primaires, les clés étrangères,
-- les contraintes UNIQUE et les contraintes CHECK
SELECT
    CONSTRAINT_TYPE,
    COUNT(*) AS Nombre
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
GROUP BY CONSTRAINT_TYPE;




USE OLTP_Cybersecurite;
GO

--  Vérification du nombre d'enregistrements par table

SELECT 'Site' AS NomTable, COUNT(*) AS Nombre
FROM Site
UNION ALL
SELECT 'Actif', COUNT(*) FROM Actif
UNION ALL
SELECT 'CategorieEvenement', COUNT(*) FROM CategorieEvenement
UNION ALL
SELECT 'Severite', COUNT(*) FROM Severite
UNION ALL
SELECT 'StatutTraitement', COUNT(*) FROM StatutTraitement
UNION ALL
SELECT 'EvenementSecurite', COUNT(*) FROM EvenementSecurite;






-- 2. Vérification de l'intégrité référentielle

-- Vérifier que chaque actif appartient à un site existant
SELECT 'Actifs sans site' AS Controle, COUNT(*) AS Anomalies
FROM Actif a
LEFT JOIN Site s ON a.IDSite = s.IDSite
WHERE s.IDSite IS NULL

-- Regrouper les résultats des différents contrôles
UNION ALL

-- Vérifier que chaque événement est associé à un actif existant
SELECT 'Evenements sans actif', COUNT(*)
FROM EvenementSecurite e
LEFT JOIN Actif a ON e.IDActif = a.IDActif
WHERE a.IDActif IS NULL

UNION ALL

-- Vérifier que chaque événement possède une catégorie valide
SELECT 'Evenements sans categorie', COUNT(*)
FROM EvenementSecurite e
LEFT JOIN CategorieEvenement c ON e.IDCategorie = c.IDCategorie
WHERE c.IDCategorie IS NULL

UNION ALL

-- Vérifier que chaque événement possède une sévérité valide
SELECT 'Evenements sans severite', COUNT(*)
FROM EvenementSecurite e
LEFT JOIN Severite s ON e.IDSeverite = s.IDSeverite
WHERE s.IDSeverite IS NULL

UNION ALL

-- Vérifier que chaque événement possède un statut valide
SELECT 'Evenements sans statut', COUNT(*)
FROM EvenementSecurite e
LEFT JOIN StatutTraitement s ON e.IDStatut = s.IDStatut
WHERE s.IDStatut IS NULL;



-- 3. Vérification de la règle de gestion RG2
-- Chaque site doit posséder au moins un actif

-- Afficher le nombre d'actifs associés à chaque site
SELECT s.codeSite, s.nomSite,
       COUNT(a.IDActif) AS NombreActifs
FROM Site s

-- Conserver tous les sites, même ceux sans actif
LEFT JOIN Actif a ON s.IDSite = a.IDSite

-- Regrouper les actifs par site
GROUP BY s.codeSite, s.nomSite
ORDER BY s.codeSite;







-- 4. Vérification des références et des dates des événements

-- Vérifier que les références appartiennent à l'intervalle prévu
SELECT 'References hors intervalle' AS Controle,
       COUNT(*) AS Anomalies
FROM EvenementSecurite
WHERE refEvenement NOT BETWEEN 'EVT-001' AND 'EVT-060'

UNION ALL

-- Vérifier que les événements appartiennent au premier semestre 2026
SELECT 'Dates hors periode', COUNT(*)
FROM EvenementSecurite
WHERE dateHeureEvenement < '2026-01-01'
   OR dateHeureEvenement >= '2026-07-01'

UNION ALL

-- Vérifier l'absence de références dupliquées
SELECT 'References dupliquees',
       COUNT(*) - COUNT(DISTINCT refEvenement)
FROM EvenementSecurite;






-- 5. Vérification de la diversité des données simulées

-- Répartition des événements par mois
SELECT MONTH(dateHeureEvenement) AS Mois,
       COUNT(*) AS NombreEvenements
FROM EvenementSecurite
GROUP BY MONTH(dateHeureEvenement)
ORDER BY Mois;

-- Répartition des événements par site
SELECT s.nomSite, COUNT(*) AS NombreEvenements
FROM EvenementSecurite e
JOIN Actif a ON e.IDActif = a.IDActif
JOIN Site s ON a.IDSite = s.IDSite
GROUP BY s.nomSite;

-- Répartition des événements par catégorie
SELECT c.libelleCategorie, COUNT(*) AS NombreEvenements
FROM EvenementSecurite e
JOIN CategorieEvenement c ON e.IDCategorie = c.IDCategorie
GROUP BY c.libelleCategorie;

-- Répartition des événements par sévérité
SELECT s.libelleSeverite, COUNT(*) AS NombreEvenements
FROM EvenementSecurite e
JOIN Severite s ON e.IDSeverite = s.IDSeverite
GROUP BY s.libelleSeverite;

-- Répartition des événements par statut de traitement
SELECT s.libelleStatut, COUNT(*) AS NombreEvenements
FROM EvenementSecurite e
JOIN StatutTraitement s ON e.IDStatut = s.IDStatut
GROUP BY s.libelleStatut;