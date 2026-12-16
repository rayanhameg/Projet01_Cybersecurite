-- Projet BI 01 : Analyse des événements de cybersécurité
-- Script d'alimentation de la base de données opérationnelle

-- Sélection de la base de données OLTP
USE OLTP_Cybersecurite;
GO

-- 1. Alimentation de la table Site
-- Insertion des cinq sites supervisés de l'organisation

INSERT INTO Site (codeSite, nomSite, localisation)
VALUES
    ('SIT-001', N'Site Alger', N'Alger'),
    ('SIT-002', N'Site Tizi-Ouzou', N'Tizi-Ouzou'),
    ('SIT-003', N'Site Oran', N'Oran'),
    ('SIT-004', N'Site Constantine', N'Constantine'),
    ('SIT-005', N'Site Béjaïa', N'Béjaïa');
GO

-- Vérification des sites insérés
SELECT * FROM Site;



-- 2. Alimentation de la table Actif
-- Insertion des 25 actifs répartis sur les cinq sites
-- Les codes des actifs permettent le rapprochement avec le CSV

INSERT INTO Actif (codeActif, nomActif, typeActif, IDSite)
VALUES
    -- Site Alger
    ('AST-001', N'Serveur Web Alger', N'Serveur', 1),
    ('AST-002', N'Serveur BD Alger', N'Serveur', 1),
    ('AST-003', N'Poste Alger 01', N'Poste de travail', 1),
    ('AST-004', N'Poste Alger 02', N'Poste de travail', 1),
    ('AST-005', N'Pare-feu Alger', N'Équipement de sécurité', 1),

    -- Site Tizi-Ouzou
    ('AST-006', N'Serveur Web Tizi-Ouzou', N'Serveur', 2),
    ('AST-007', N'Serveur DNS Tizi-Ouzou', N'Serveur', 2),
    ('AST-008', N'Poste Tizi-Ouzou 01', N'Poste de travail', 2),
    ('AST-009', N'Poste Tizi-Ouzou 02', N'Poste de travail', 2),
    ('AST-010', N'Pare-feu Tizi-Ouzou', N'Équipement de sécurité', 2),

    -- Site Oran
    ('AST-011', N'Serveur Web Oran', N'Serveur', 3),
    ('AST-012', N'Serveur BD Oran', N'Serveur', 3),
    ('AST-013', N'Poste Oran 01', N'Poste de travail', 3),
    ('AST-014', N'Poste Oran 02', N'Poste de travail', 3),
    ('AST-015', N'IDS Oran', N'Équipement de sécurité', 3),

    -- Site Constantine
    ('AST-016', N'Serveur Web Constantine', N'Serveur', 4),
    ('AST-017', N'Serveur DNS Constantine', N'Serveur', 4),
    ('AST-018', N'Poste Constantine 01', N'Poste de travail', 4),
    ('AST-019', N'Poste Constantine 02', N'Poste de travail', 4),
    ('AST-020', N'Pare-feu Constantine', N'Équipement de sécurité', 4),

    -- Site Béjaïa
    ('AST-021', N'Serveur Web Béjaïa', N'Serveur', 5),
    ('AST-022', N'Serveur BD Béjaïa', N'Serveur', 5),
    ('AST-023', N'Poste Béjaïa 01', N'Poste de travail', 5),
    ('AST-024', N'Poste Béjaïa 02', N'Poste de travail', 5),
    ('AST-025', N'IDS Béjaïa', N'Équipement de sécurité', 5);
GO

-- Vérification des actifs insérés
SELECT * FROM Actif;




-- 3. Alimentation de la table CategorieEvenement
-- Insertion des six catégories d'événements de sécurité

INSERT INTO CategorieEvenement (libelleCategorie)
VALUES
    (N'Malware'),
    (N'Accès suspect'),
    (N'Scan réseau'),
    (N'Déni de service'),
    (N'Force brute'),
    (N'Violation de politique de sécurité');
GO

-- Vérification des catégories insérées
SELECT * FROM CategorieEvenement;



-- 4. Alimentation de la table Severite
-- Insertion des quatre niveaux de gravité des événements

INSERT INTO Severite (libelleSeverite)
VALUES
    (N'Faible'),
    (N'Moyenne'),
    (N'Élevée'),
    (N'Critique');
GO

-- Vérification des niveaux de sévérité insérés
SELECT * FROM Severite;




-- 5. Alimentation de la table StatutTraitement
-- Insertion des trois statuts de traitement des événements

INSERT INTO StatutTraitement (libelleStatut)
VALUES
    (N'Non traité'),
    (N'En cours'),
    (N'Traité');
GO

-- Vérification des statuts insérés
SELECT * FROM StatutTraitement;







-- 6. Alimentation de la table EvenementSecurite
-- Jeu de simulation : janvier a juin 2026
-- Les dates sont choisies le jour meme ou la veille avant la premiere alerte compatible.
-- EVT-009 et EVT-043 : dates simulees sans alerte compatible.
USE OLTP_Cybersecurite;
GO
INSERT INTO EvenementSecurite
    (refEvenement, dateHeureEvenement, IDActif, IDCategorie, IDSeverite, IDStatut)
VALUES
    ('EVT-001', '2026-01-10T18:07:00', 1, 1, 1, 2),
    ('EVT-002', '2026-01-16T11:08:00', 2, 5, 3, 3),
    ('EVT-003', '2026-01-20T16:05:00', 3, 1, 3, 1),
    ('EVT-004', '2026-01-25T09:13:00', 4, 2, 2, 3),
    ('EVT-005', '2026-01-31T16:12:00', 5, 4, 3, 3),
    ('EVT-006', '2026-02-04T14:14:00', 6, 2, 2, 2),
    ('EVT-007', '2026-02-09T08:48:00', 7, 3, 4, 3),
    ('EVT-008', '2026-02-15T13:17:00', 8, 6, 2, 3),
    ('EVT-009', '2026-02-18T13:06:00', 9, 1, 1, 1),
    ('EVT-010', '2026-02-24T13:38:00', 10, 4, 2, 1),
    ('EVT-011', '2026-03-02T15:34:00', 11, 3, 1, 3),
    ('EVT-012', '2026-03-06T09:35:00', 12, 5, 2, 3),
    ('EVT-013', '2026-03-11T13:36:00', 13, 1, 2, 1),
    ('EVT-014', '2026-03-17T18:14:00', 14, 2, 3, 3),
    ('EVT-015', '2026-03-21T11:55:00', 15, 4, 1, 2),
    ('EVT-016', '2026-03-26T18:53:00', 16, 5, 2, 2),
    ('EVT-017', '2026-04-01T11:42:00', 17, 3, 2, 3),
    ('EVT-018', '2026-04-05T18:04:00', 18, 6, 3, 2),
    ('EVT-019', '2026-04-10T11:10:00', 19, 2, 2, 2),
    ('EVT-020', '2026-04-16T18:44:00', 20, 4, 3, 3),
    ('EVT-021', '2026-04-20T08:14:00', 21, 5, 4, 3),
    ('EVT-022', '2026-04-02T14:17:00', 22, 1, 1, 3),
    ('EVT-023', '2026-05-01T17:56:00', 23, 1, 3, 2),
    ('EVT-024', '2026-05-05T15:25:00', 24, 6, 4, 3),
    ('EVT-025', '2026-05-10T10:16:00', 25, 3, 1, 3),
    ('EVT-026', '2026-05-16T16:16:00', 1, 5, 3, 3),
    ('EVT-027', '2026-05-20T17:25:00', 2, 3, 2, 3),
    ('EVT-028', '2026-05-25T10:32:00', 3, 1, 2, 3),
    ('EVT-029', '2026-05-31T09:09:00', 4, 2, 3, 3),
    ('EVT-030', '2026-06-04T14:38:00', 5, 4, 1, 2),
    ('EVT-031', '2026-06-09T15:33:00', 6, 5, 2, 3),
    ('EVT-032', '2026-06-15T08:43:00', 7, 3, 3, 3),
    ('EVT-033', '2026-06-19T16:48:00', 8, 6, 2, 3),
    ('EVT-034', '2026-01-05T09:18:00', 9, 1, 2, 3),
    ('EVT-035', '2026-01-11T12:32:00', 10, 4, 3, 3),
    ('EVT-036', '2026-01-15T09:55:00', 11, 5, 3, 3),
    ('EVT-037', '2026-01-20T16:38:00', 12, 2, 2, 2),
    ('EVT-038', '2026-01-26T10:34:00', 13, 6, 4, 3),
    ('EVT-039', '2026-01-30T08:38:00', 14, 3, 2, 1),
    ('EVT-040', '2026-02-04T13:56:00', 15, 4, 4, 3),
    ('EVT-041', '2026-02-10T11:03:00', 16, 1, 2, 3),
    ('EVT-042', '2026-02-14T09:05:00', 17, 3, 3, 3),
    ('EVT-043', '2026-02-18T16:49:00', 18, 6, 1, 3),
    ('EVT-044', '2026-02-25T16:10:00', 19, 3, 2, 3),
    ('EVT-045', '2026-03-01T14:13:00', 20, 4, 4, 3),
    ('EVT-046', '2026-03-06T11:45:00', 21, 3, 2, 3),
    ('EVT-047', '2026-03-12T18:23:00', 22, 5, 2, 3),
    ('EVT-048', '2026-03-16T09:15:00', 23, 6, 2, 2),
    ('EVT-049', '2026-03-21T17:35:00', 24, 1, 2, 2),
    ('EVT-050', '2026-03-27T09:45:00', 25, 2, 3, 2),
    ('EVT-051', '2026-03-31T08:55:00', 1, 1, 2, 3),
    ('EVT-052', '2026-04-05T12:42:00', 2, 5, 2, 3),
    ('EVT-053', '2026-04-11T17:36:00', 3, 3, 2, 3),
    ('EVT-054', '2026-04-15T14:12:00', 4, 2, 1, 3),
    ('EVT-055', '2026-04-20T13:27:00', 5, 4, 2, 3),
    ('EVT-056', '2026-04-26T08:43:00', 6, 5, 3, 3),
    ('EVT-057', '2026-04-30T08:25:00', 7, 1, 3, 3),
    ('EVT-058', '2026-05-05T09:15:00', 8, 2, 2, 3),
    ('EVT-059', '2026-05-11T10:27:00', 9, 3, 2, 3),
    ('EVT-060', '2026-05-15T09:28:00', 10, 4, 4, 3);
GO
SELECT * FROM EvenementSecurite ORDER BY refEvenement;
SELECT COUNT(*) AS NombreEvenements FROM EvenementSecurite;
