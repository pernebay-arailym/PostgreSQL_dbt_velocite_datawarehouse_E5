-- Base opérationnelle source VéloCité (épreuve E5)
-- Schéma tel qu'il existe en production : types et clés, sans contrôle de qualité métier.
-- Chargement : voir charger_velocite_prod.sh

DROP TABLE IF EXISTS interventions_maintenance, paiements, trajets, abonnes, velos, stations CASCADE;

CREATE TABLE stations (
    station_id            integer PRIMARY KEY,
    nom                   text NOT NULL,
    quartier              text,
    latitude              numeric(9,6),
    longitude             numeric(9,6),
    capacite_bornes       integer,
    date_mise_en_service  date
);

CREATE TABLE velos (
    velo_id           integer PRIMARY KEY,
    numero_serie      text NOT NULL,
    type_velo         text,
    date_acquisition  date,
    etat              text
);

CREATE TABLE abonnes (
    abonne_id         integer PRIMARY KEY,
    nom               text,
    prenom            text,
    email             text,
    date_naissance    date,
    ville             text,
    formule           text,
    date_inscription  text      -- champ texte hérité d'une ancienne migration
);

CREATE TABLE trajets (
    trajet_id            integer PRIMARY KEY,
    velo_id              integer REFERENCES velos (velo_id),
    abonne_id            integer REFERENCES abonnes (abonne_id),
    station_depart_id    integer REFERENCES stations (station_id),
    ts_depart            timestamp NOT NULL,
    station_arrivee_id   integer REFERENCES stations (station_id),
    ts_arrivee           timestamp,
    distance             numeric(10,3)   -- kilomètres
);

CREATE TABLE paiements (
    paiement_id    integer PRIMARY KEY,
    abonne_id      integer REFERENCES abonnes (abonne_id),
    date_paiement  date NOT NULL,
    montant        numeric(8,2) NOT NULL,
    formule        text
);

CREATE TABLE interventions_maintenance (
    intervention_id         integer PRIMARY KEY,
    velo_id                 integer REFERENCES velos (velo_id),
    date_intervention       date NOT NULL,
    type_intervention       text,
    duree_immobilisation_h  numeric(6,1),
    cout_eur                numeric(8,2)
);
