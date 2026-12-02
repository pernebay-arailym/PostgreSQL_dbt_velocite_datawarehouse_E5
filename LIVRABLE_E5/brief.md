# Description

Vous êtes data engineer junior au sein de DataFlow Conseil, une ESN spécialisée dans les solutions data pour les services de mobilité urbaine. Votre client, la société VéloCité, exploite depuis 2019 un service de vélos en libre-service dans une métropole française : 150 stations, 1 500 vélos (dont une partie à assistance électrique) et plus de 20 000 abonnés.

Jusqu'à présent, l'équipe d'exploitation de VéloCité travaille directement sur la base de production (PostgreSQL) qui alimente l'application mobile, et sur des exports CSV ponctuels. Les requêtes analytiques lourdes ralentissent l'application aux heures de pointe, les indicateurs diffèrent d'un reporting à l'autre, et l'historique des stations et des abonnements n'est pas conservé de façon fiable.

VéloCité vous confie la mission de **concevoir, créer et alimenter son premier entrepôt de données (data warehouse)**, de la modélisation jusqu'à son usage fonctionnel (réponse au besoin d'analyse). L'objectif est d'aider la direction à dimensionner la flotte, à rééquilibrer les stations et à piloter la maintenance.

## Contexte du projet

### 2\. Contexte et stack technique imposée

L'entrepôt de données est à construire de zéro, dans un environnement de développement/test. La stack suivante est imposée :

- Base de données : PostgreSQL 16  
- Transformation : dbt (Data Build Tool) 1.11  
- Chargement des sources : scripts Python et/ou SQL (`COPY`, `psql`, `psycopg`)  
- Modélisation : schéma en étoile / constellation (Kimball)  
- Environnement : Linux / WSL2

Les ressources mises à votre disposition :

- 1 base opérationnelle source `velocite_prod` (PostgreSQL), en lecture seule, qui contient les tables transactionnelles du service  
- 1 export CSV de données météo ouvertes (`meteo_quotidienne.csv`), à rapprocher de l'activité du service  
- 1 expression de besoin de l'équipe d'exploitation (section 4\)

Les jeux de données vous sont fournis dans le dossier `data/` (avec son dictionnaire de données et un script de chargement de la base source). L'ordre de grandeur attendu est d'environ 150 stations, 1 500 vélos, 20 000 abonnés, 800 000 trajets sur 4 ans, 140 000 paiements d'abonnements, 6 000 interventions de maintenance et 1 460 jours de données météo.

Les sources contiennent volontairement des anomalies (doublons, formats de dates hétérogènes, valeurs nulles, trajets de durée négative ou aberrante, distances saisies en mètres ou en kilomètres, températures dans des unités différentes, libellés non normalisés). Elles font partie de l'exercice : vous devez les détecter, les traiter et les documenter.

Les données des abonnés sont des données personnelles : la conception de l'entrepôt et des accès doit en tenir compte.

Le projet est évalué en environnement de test, et la solution livrée doit pouvoir évoluer : changement d'attributs dans les dimensions (un abonné change de formule, une station change de capacité), nouvelles sources, nouveaux datamarts.

## Modalités pédagogiques

### 3\. Tâches à réaliser

Votre rapport couvre les tâches 3.1 à 3.9 : pour chacune, la méthodologie, les commandes, les résultats obtenus et les difficultés rencontrées.

#### 3.1 Inventaire des données nécessaires aux analyses (C13)

- Traduire les besoins de la section 4 en indicateurs et axes d'analyse  
- Lister toutes les données nécessaires (source, colonne, type, volume, fréquence de mise à jour, sensibilité RGPD) et relier chaque besoin à ses données (matrice de traçabilité)  
- Justifier les données non importées

#### 3.2 Modélisation de l'entrepôt (C13)

- Justifier l'approche (top-down ou bottom-up) et le choix étoile, flocon ou constellation  
- Produire la bus matrix, le grain de chaque table de faits, et les modèles conceptuel, logique et physique (types, clés, index, contraintes), lisibles et sans ambiguïté  
- Identifier et justifier les datamarts

#### 3.3 Création et configuration de l'entrepôt (C14)

- Installer PostgreSQL 16 et justifier les paramètres principaux (`shared_buffers`, `work_mem`…)  
- Créer les zones (`raw`, `staging`, `marts`), les tables, index et contraintes, un partitionnement éventuel, et les datamarts  
- Initialiser le projet dbt, puis vérifier que l'entrepôt répond aux requêtes de la section 4

#### 3.4 Configuration des accès (C14)

- Configurer l'accès à la source (utilisateur en lecture seule sur `velocite_prod`) et à l'entrepôt (équipe d'exploitation en lecture seule sur `marts`, sans accès à `raw`), ainsi que l'utilisateur technique de dbt et des scripts  
- Documenter la matrice des accès et tester les cas autorisés et refusés  
- Protéger les données personnelles des abonnés (pseudonymisation ou exclusion) dans les zones accessibles aux analystes

#### 3.5 ETL en entrée (C15)

- Documenter les formats et volumes des sources (types, encodage, séparateur, taille)  
- Développer les scripts de chargement vers `raw`, rejouables, avec un chargement incrémental des trajets et une trace de chaque exécution (date, source, lignes lues et chargées)  
- Vérifier que les données identifiées en 3.1 sont chargées

#### 3.6 ETL de transformation et sorties (C15)

- Concevoir les modèles dbt de `staging` : typage, renommage, normalisation des formats et des unités  
- Nettoyer : doublons, valeurs nulles et aberrantes (durées négatives ou \> 24 h), formats de dates, unités (mètres/kilomètres, °C/°F), libellés  
- Construire les dimensions et les faits de `marts` conformément au modèle physique, expliciter les formats de sortie et vérifier qu'ils sont respectés  
- Documenter les règles de chaque ETL (entrées, règles, sorties, ordre d'exécution, lineage)

#### 3.7 Phase de test (C14, C15)

- Présenter une procédure de test qui couvre le technique et le fonctionnel : structure, qualité des données (tests dbt), réconciliation source/entrepôt, accès, requêtes de la section 4 et performance (`EXPLAIN ANALYZE`)  
- Fournir le plan de test et ses résultats (cas, attendu, obtenu, statut)

#### 3.8 Documentation technique (C14)

- Rédiger la documentation : architecture (zones et flux), installation, configuration, modèles, règles des ETL, exécution, avec une structure qui permet de retrouver vite une information  
- Respecter l'accessibilité (titres hiérarchisés, textes alternatifs sur les schémas, contrastes, langage clair)  
- Compléter la documentation dbt (`schema.yml`) et générer `dbt docs`

#### 3.9 Retour d'expérience (C14)

- Faire le bilan de la pile technique (PostgreSQL, dbt, scripts Python) au regard des besoins et du volume : cohérence avec les contraintes, avantages, difficultés, limites, alternatives

#### 3.10 Question métier en SQL (compétence C9 — hors évaluation E5)

> **Cette tâche ne fait pas partie du livrable E5.** Elle travaille la compétence C9 (« développer des requêtes de type SQL d'extraction des données depuis un système de gestion de base de données \[…\] »), qui relève du bloc 2 et est évaluée en E4. Elle n'est pas évaluée ici et n'a pas à figurer dans le rapport. Seule la partie « base de données » de C9 est concernée, pas la partie « big data ».

- Répondre à la question de l'équipe d'exploitation : **« Quelles sont les 5 stations de départ les plus utilisées en 2025 ? »**  
- Écrire pour cela une requête SQL directement sur `velocite_prod` (lecture seule) : nom de la station et nombre de trajets, du plus au moins utilisé

### 4\. Besoin d'analyse de l'équipe d'exploitation

L'entrepôt doit répondre de façon fiable et rapide aux besoins suivants :

| N° | Question métier | Axes d'analyse |
| :---- | :---- | :---- |
| B1 | Combien de trajets, et comment évolue la fréquentation ? | Jour, heure, mois, station de départ, type de vélo |
| B2 | Quelles sont la durée et la distance moyennes d'un trajet ? | Période, type d'abonnement, type de vélo |
| B3 | Quelles stations sont les plus utilisées au départ et à l'arrivée ? | Station, quartier, tranche horaire |
| B4 | Quels flux relient les stations (paires départ → arrivée) ? | Station de départ, station d'arrivée, période |
| B5 | Comment la météo influence-t-elle la fréquentation ? | Température, précipitations, jour de la semaine |
| B6 | Quel est le profil des abonnés et quelles recettes génèrent-ils ? | Formule, ancienneté, tranche d'âge |
| B7 | Quel est le taux d'immobilisation des vélos et le coût de la maintenance ? | Type d'intervention, type de vélo, période |

**Sources.** Base opérationnelle `velocite_prod` (PostgreSQL, lecture seule) : `stations`, `velos`, `abonnes`, `trajets`, `paiements`, `interventions_maintenance`. Export CSV `meteo_quotidienne.csv` : date, température moyenne (unité à vérifier), précipitations, vent, condition. Le dictionnaire de données (dossier `data/`) décrit les colonnes ; l'inventaire de la tâche 3.1 doit le compléter et le vérifier.

# Modalités d'évaluation

Le rapport sera évalué sur :

- La complétude et la pertinence technique des réponses  
- La qualité de la modélisation et la justification des choix de conception  
- La qualité et la fiabilité des ETL et des données en sortie  
- La qualité de la documentation produite (structure, accessibilité)  
- La capacité à justifier les choix techniques et à en faire un bilan critique  
- La soutenance orale de 10 minutes avec démonstration

La tâche 3.10 (compétence C9) n'est pas évaluée dans cette épreuve.

# Livrables

Vous devrez remettre un rapport professionnel de 5 à 10 pages maximum couvrant les tâches 3.1 à 3.9. Ce rapport devra inclure :

- Une introduction présentant le contexte, le besoin d'analyse et la stack technique  
- L'inventaire des données et la matrice besoin → donnée  
- Les modèles conceptuel, logique et physique de l'entrepôt et des datamarts, avec la justification de l'approche retenue  
- Pour chaque tâche : la méthodologie, les commandes clés, les captures d'écran ou extraits de code pertinents, et les résultats obtenus  
- La configuration des accès (matrice des droits) et les preuves de test  
- Le plan de test et ses résultats  
- Les extraits essentiels de la documentation technique (architecture, installation, configuration, procédure d'exécution)  
- Une conclusion avec un retour d'expérience sur les outils utilisés

La tâche 3.10 (compétence C9) ne fait pas partie du livrable : elle n'a pas à figurer dans le rapport.

Seul le rapport est transmis au jury : il doit donc contenir tous les éléments utiles à l'évaluation (extraits de scripts, captures d'écran, schémas, résultats).

Une soutenance orale individuelle de 10 minutes présente le rapport, avec une démonstration des ETL et des requêtes analytiques.

# Critères de performance

## C13 : Modéliser la structure des données d'un entrepôt de données en s'appuyant sur les dimensions et les faits afin d'optimiser l'organisation des données pour les requêtes analytiques

- Les données nécessaires aux analyses sont listées.  
- La liste des données nécessaires aux analyses est exhaustive.  
- Les modélisations logiques et les modélisations physiques sont explicités sans erreur d'interprétation.  
- Les modélisations appliquent les pratiques de modélisation d'entrepôt de données : en flocon, en étoile, en constellation.  
- L'approche (top-down ou bottom-up) de création et de modélisation de l'entrepôt de données est justifiée en fonction des caractéristiques du projet, par exemple : volume de données, fréquences des mises à jour, nature(s) des analyses.

## C14 : Créer un entrepôt de données à partir des paramètres du projet, des contraintes techniques et matérielles et de la modélisation de la structure des données afin de soutenir l'analyse de l'activité et l'aide à la décision stratégique de l'organisation

- L'entrepôt de données remplit les fonctionnalités attendues.  
- Les configurations principales appliquées sont explicitées.  
- Les accès aux données opérationnelles sources sont correctement configurés.  
- Les accès à l'entrepôt de données et/ou datamarts pour les équipes analytiques sont correctement configurés.  
- La procédure de test est présentée.  
- La procédure de test couvre l'ensemble du spectre technique et fonctionnel de l'entrepôt de données.  
- La documentation technique détaille l'architecture technique et couvre la procédure d'installation et de configuration de l'entrepôt de données.  
- La documentation respecte une structure permettant d'y rechercher rapidement une information spécifique.  
- La documentation respecte les règles d'accessibilité.  
- Un retour d'expérience est fait concernant la pile technique utilisée au regard des besoins d'analyse et du volume de données géré.

## C15 : Intégrer les ETL nécessaires en entrée et en sortie d'un entrepôt de données afin de garantir la qualité et le bon formatage des données en respectant les modélisations logiques et physiques préalablement établies

- Les formats et le volume des données sont connus et expliqués.  
- Les ETL sont alimentés avec les données identifiées.  
- Les formats des zones de sortie sont connus et expliqués.  
- Les données en sortie respectent le format attendu.  
- Les ETL appliquent les traitements nécessaires pour la mise en conformité avec les schémas physiques de données des zones de sortie.  
- Les ETL appliquent les traitements de nettoyage des données utiles et nécessaires à la qualité des jeux de données en sortie : unicité des formats et des unités, détection des doublons, etc.  
- Le fonctionnement général et les règles de traitement de chacun des ETL sont clairement explicités, sans ambiguïté.

## Compétence travaillée mais non évaluée dans E5

**C9 : Développer des requêtes de type SQL d'extraction des données depuis un système de gestion de base de données et un système big data en appliquant le langage de requête propre au système afin de préparer la collecte des données nécessaires au projet**

Cette compétence est travaillée par la tâche 3.10 mais **elle n'est pas évaluée dans l'épreuve E5** : elle relève du bloc 2 (épreuve E4).