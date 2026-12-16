# Analyse des événements de cybersécurité

**Module :** Business Intelligence — Projet 1  
**Établissement :** Université Mouloud Mammeri de Tizi-Ouzou (UMMTO)  
**Formation :** 5e année ingénieur en informatique, spécialité Réseaux informatiques  
**Année universitaire :** 2026–2027  
**Réalisé par :** CHERFI Wissem et HAMEG Rayan

## 1. Présentation

Ce projet met en place une chaîne décisionnelle permettant d'analyser les événements de sécurité issus d'un système opérationnel et les alertes externes fournies dans un fichier CSV. Il vise à suivre les événements par période, site, catégorie et sévérité, à mesurer le rapprochement des alertes avec les événements internes et à évaluer le traitement des incidents.

La solution repose sur SQL Server, SSIS, SSAS multidimensionnel et Power BI.

## 2. Architecture

```text
OLTP_Cybersecurite ───────────┐
                             ├─ SSIS ─ ODS_Cybersecurite
CSV des alertes externes ────┘              │
                                           ▼
                                   DW_Cybersecurite
                                           │
                                           ▼
                                  Cube_Cybersecurite
                                     (SSAS / MDX)
                                           │
                                           ▼
                                        Power BI
```

Le DW contient huit dimensions et deux tables de faits : `Fact_Evenement` et `Fact_Alerte`. La dimension Actif utilise l'historisation SCD type 2 pour les changements géographiques, afin de conserver la localisation des faits à leur date.

Le fichier CSV original est conservé sans modification. Les corrections, normalisations et contrôles de qualité sont effectués dans le processus ETL.

## 3. Organisation du dépôt

| Dossier | Contenu |
|---|---|
| `01_Donnees/` | Fichier CSV original des alertes externes. |
| `02_OLTP/` | Scripts de création, d'alimentation et de vérification de la base opérationnelle. |
| `03_DataWarehouse/` | Création du DW, vérifications et scénario de test SCD2. |
| `04_ETL/` | Script de création de l'ODS et projet SSIS comprenant les quatre packages ETL. |
| `05_Cube_SSAS/` | Projet SSAS multidimensionnel et script d'autorisation de lecture du DW. |
| `06_Requetes_Analytiques/` | Neuf analyses SQL, neuf analyses MDX et vérifications des mesures et KPI. |
| `07_PowerBI/` | Tableau de bord Power BI au format PBIX. |
| `08_Rapport/` | Rapport final présentant les modèles, les traitements, les contrôles et les résultats. |

## 4. Prérequis

- SQL Server (moteur de base de données) et SQL Server Management Studio (SSMS).
- Visual Studio avec les extensions SQL Server Integration Services et Microsoft Analysis Services Projects.
- Une instance SQL Server Analysis Services en mode **multidimensionnel**.
- Power BI Desktop.
- Les droits nécessaires à la création des bases, au déploiement et au traitement du cube.

Les noms d'instances, comptes de service et chemins locaux doivent être adaptés à l'environnement d'exécution.

## 5. Instructions de reproduction

### 5.1. Création des bases

Dans SSMS, se connecter au moteur de base de données SQL Server, puis exécuter les scripts suivants dans cet ordre, sur un environnement de travail dédié :

1. `02_OLTP/01_Creation_OLTP.sql`
2. `02_OLTP/02_Alimentation_OLTP.sql`
3. `02_OLTP/03_Verification_OLTP.sql`
4. `04_ETL/01_Creation_ODS.sql`
5. `03_DataWarehouse/01_Creation_DW.sql`

### 5.2. Configuration et chargement initial SSIS

Ouvrir le projet SSIS contenu dans `04_ETL/`.

- Adapter les gestionnaires de connexions aux bases `OLTP_Cybersecurite`, `ODS_Cybersecurite` et `DW_Cybersecurite`.
- Adapter la connexion de fichier plat au chemin du CSV dans `01_Donnees/`.
- Exécuter les packages dans l'ordre suivant :

| Ordre | Package | Rôle |
|---|---|---|
| 1 | `01_Extraction_OLTP.dtsx` | Extraire les données internes vers l'ODS. |
| 2 | `02_Integration_CSV.dtsx` | Intégrer, nettoyer et rapprocher les alertes externes, gérer les anomalies et journaliser les traitements. |
| 3 | `03_Alimentation_DW.dtsx` | Effectuer le chargement initial des dimensions et des faits. |

Exécuter ensuite `03_DataWarehouse/02_Verification_DW.sql` dans SSMS. Le chargement initial doit aboutir à 60 événements et 97 alertes, dont 56 rapprochées.

### 5.3. Chargement incrémental et test de l'historisation

Après le chargement initial, utiliser le package `04_Chargement_Incremental.dtsx` pour actualiser le DW sans supprimer son historique. Pour intégrer une modification des sources, exécuter les packages 01, 02, puis 04.

**Ne pas réexécuter le package 03 après l'historisation**, car il reconstruit le DW.

Pour reproduire le scénario documenté dans le rapport, exécuter les blocs du script `03_Test_Historisation_SCD2.sql` (dossier `03_DataWarehouse/`) aux étapes appropriées :

1. Modifier le site de l'actif AST-001 d'Alger vers Oran dans l'OLTP.
2. Régler la variable SSIS `DateEffetChangement` à `2026-07-01`, puis exécuter les packages 01, 02 et 04. Vérifier les deux versions de l'actif dans le DW.
3. Insérer l'événement simulé EVT-061 daté du 15 juillet 2026 dans l'OLTP. Réexécuter les packages 01 et 02.
4. Insérer l'alerte de simulation ALT-101 directement dans l'ODS après le package 02, comme indiqué dans le rapport, puis exécuter le package 04.
5. Vérifier que les anciens faits restent associés à Alger et les nouveaux faits à Oran.

Ce dernier test s'effectue dans l'ODS pour ne pas modifier le CSV original. Pour le reproduire, respecter l'ordre des étapes : le package 02 reconstruit les alertes de l'ODS et ne contient pas ALT-101 dans le CSV d'origine.

Les résultats attendus après ce scénario sont 61 événements, 98 alertes (dont 57 rapprochées) et 26 versions d'actifs pour 25 actifs distincts.

### 5.4. Déploiement du cube SSAS

1. Ouvrir le projet SSAS contenu dans `05_Cube_SSAS/`.
2. Dans la source de données, adapter la connexion à la base `DW_Cybersecurite` et les informations d'emprunt d'identité.
3. Vérifier le compte utilisé par SSAS pour accéder au DW. Adapter `05_Cube_SSAS/Permissions_SSAS.sql` au compte de service réel, puis l'exécuter dans le moteur SQL Server avec les droits nécessaires si ce compte ne dispose pas déjà d'un accès en lecture.
4. Dans les propriétés du projet SSAS, renseigner l'instance Analysis Services cible et conserver le nom de base `Cube_Cybersecurite`.
5. Générer, déployer puis traiter le cube.

### 5.5. Vérifications analytiques et KPI

Dans `06_Requetes_Analytiques/` :

- Exécuter les scripts SQL 01 et 03 dans le moteur SQL Server, sur le DW.
- Exécuter les requêtes MDX des fichiers 02 et 04 **une par une**, dans SSMS connecté à Analysis Services, avec le catalogue `Cube_Cybersecurite`.

Les neuf analyses portent sur le bilan global, l'évolution mensuelle, les sites, les catégories et sévérités, les statuts de traitement, les outils de détection, les cinq actifs les plus concernés, les mesures relatives aux alertes par site et l'historisation de AST-001.

### 5.6. Visualisation Power BI

Ouvrir `07_PowerBI/Tableau_de_bord_Cybersecurite.pbix` dans Power BI Desktop. Adapter si nécessaire la connexion au serveur Analysis Services et au cube déployé. Le rapport Power BI utilise une connexion active au cube SSAS ; il faut donc disposer du cube traité pour consulter les données.

Les trois pages permettent de consulter :

- la vue globale ;
- l'analyse des événements ;
- l'analyse des alertes.

## 6. Bilan des contrôles de qualité

Le fichier CSV fourni contient 100 lignes. Le chargement initial a intégré 97 alertes : une ligne identique a été rejetée et deux lignes contradictoires ont été mises en quarantaine. Les corrections de formats et valeurs sont effectuées durant l'ETL. Les durées inconnues sont conservées à NULL et ne sont pas comptées dans la moyenne.

## 7. Indicateurs de performance

Les valeurs ci-dessous correspondent à l'état du DW après le test de chargement incrémental et l'historisation.

| Indicateur | Valeur | Objectif |
|---|---:|---:|
| Taux de rapprochement des alertes | 58,16 % | ≥ 80 % |
| Taux de traitement des événements | 70,49 % | ≥ 90 % |
| Durée moyenne d'analyse | 53,75 min | ≤ 45 min |
| Taux d'événements critiques | 11,48 % | ≤ 10 % |

Le score de risque moyen (56,61) constitue une mesure calculée supplémentaire, mais ne fait pas partie des quatre KPI.

Les résultats peuvent évoluer après l'intégration de nouvelles données. Le détail des choix méthodologiques, des règles de gestion et des analyses figure dans le rapport final : [Rapport PDF](08_Rapport/Rapport_Final.pdf).
