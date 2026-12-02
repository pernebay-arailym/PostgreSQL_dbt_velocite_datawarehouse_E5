# Dictionnaire de données — VéloCité (épreuve E5)

Ce dictionnaire décrit les données **telles que documentées par l'équipe de VéloCité**. Il peut être incomplet ou inexact : c'est à vous de le vérifier et de le compléter lors de l'inventaire (tâche 3.1).

## Mise en place de la base source

```bash
./charger_velocite_prod.sh velocite_prod -h localhost -p 5432 -U postgres
```

Le script crée la base `velocite_prod` (schéma dans `velocite_prod.sql`) et charge les six fichiers CSV de tables. Le fichier `meteo_quotidienne.csv` est une source indépendante, qui n'est pas dans la base.

## Base `velocite_prod`

### stations — 150 lignes
| Colonne | Type | Description |
|---|---|---|
| station_id | integer (PK) | Identifiant de la station |
| nom | text | Nom de la station |
| quartier | text | Quartier |
| latitude, longitude | numeric(9,6) | Coordonnées GPS |
| capacite_bornes | integer | Nombre de bornes d'accroche |
| date_mise_en_service | date | Date d'ouverture de la station |

### velos — 1 500 lignes
| Colonne | Type | Description |
|---|---|---|
| velo_id | integer (PK) | Identifiant du vélo |
| numero_serie | text | Numéro de série constructeur |
| type_velo | text | Mécanique ou électrique |
| date_acquisition | date | Date d'entrée dans la flotte |
| etat | text | État courant : en service, en maintenance, hors service |

### abonnes — environ 20 000 lignes
| Colonne | Type | Description |
|---|---|---|
| abonne_id | integer (PK) | Identifiant de l'abonné |
| nom, prenom, email | text | Identité et contact (données personnelles) |
| date_naissance | date | Date de naissance (donnée personnelle) |
| ville | text | Ville de résidence |
| formule | text | Formule d'abonnement **courante** (Mensuel, Annuel, Pass jour) |
| date_inscription | text | Date d'inscription |

### trajets — environ 800 000 lignes (2022-01-01 à 2025-12-30)
| Colonne | Type | Description |
|---|---|---|
| trajet_id | integer (PK) | Identifiant du trajet |
| velo_id | integer (FK velos) | Vélo utilisé |
| abonne_id | integer (FK abonnes) | Abonné |
| station_depart_id | integer (FK stations) | Station de départ |
| ts_depart | timestamp | Horodatage de départ |
| station_arrivee_id | integer (FK stations) | Station d'arrivée |
| ts_arrivee | timestamp | Horodatage d'arrivée |
| distance | numeric(10,3) | Distance parcourue en kilomètres |

### paiements — environ 140 000 lignes
| Colonne | Type | Description |
|---|---|---|
| paiement_id | integer (PK) | Identifiant du paiement |
| abonne_id | integer (FK abonnes) | Abonné payeur |
| date_paiement | date | Date du paiement |
| montant | numeric(8,2) | Montant en euros |
| formule | text | Formule réglée à la date du paiement |

### interventions_maintenance — 6 000 lignes
| Colonne | Type | Description |
|---|---|---|
| intervention_id | integer (PK) | Identifiant de l'intervention |
| velo_id | integer (FK velos) | Vélo concerné |
| date_intervention | date | Date de l'intervention |
| type_intervention | text | Nature de l'intervention |
| duree_immobilisation_h | numeric(6,1) | Durée d'immobilisation du vélo, en heures |
| cout_eur | numeric(8,2) | Coût de l'intervention, en euros |

## Fichier `meteo_quotidienne.csv`

Encodage UTF-8, séparateur `;`, une ligne par jour (environ 1 460 jours, de 2022 à 2025).

| Colonne | Description |
|---|---|
| date_releve | Date du relevé |
| temperature_moy | Température moyenne (unité à vérifier) |
| precipitations | Hauteur de précipitations en mm |
| vent_kmh | Vitesse moyenne du vent en km/h |
| condition | Condition générale (soleil, pluie, nuageux, brouillard) |

## Données personnelles

Les colonnes `nom`, `prenom`, `email`, `date_naissance` et `ville` de la table `abonnes` sont des données personnelles.
