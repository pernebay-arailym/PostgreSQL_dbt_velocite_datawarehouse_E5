erDiagram
    dim_date ||--o{ fact_trajets : "date_depart_sk"
    dim_date ||--o{ fact_paiements : "date_paiement_sk"
    dim_date ||--o{ fact_maintenance : "date_intervention_sk"
    dim_date ||--|| fact_meteo_quotidienne : "date_sk"

    dim_station ||--o{ fact_trajets : "station_depart_sk"
    dim_station ||--o{ fact_trajets : "station_arrivee_sk"

    dim_velo ||--o{ fact_trajets : "velo_sk"
    dim_velo ||--o{ fact_maintenance : "velo_sk"

    dim_abonne ||--o{ fact_trajets : "abonne_sk"
    dim_abonne ||--o{ fact_paiements : "abonne_sk"

    dim_date {
        int date_sk PK
        date full_date
        int year
        int month
        int day
        int day_of_week
        boolean is_weekend
    }

    dim_station {
        int station_sk PK
        int station_id
        string nom
        string quartier
        numeric latitude
        numeric longitude
        int capacite_bornes
        date date_mise_en_service
    }

    dim_velo {
        int velo_sk PK
        int velo_id
        string type_velo
        date date_acquisition
        string etat_courant
    }

    dim_abonne {
        int abonne_sk PK
        string abonne_id_hash
        string formule_courante
        date date_inscription
        string tranche_age
        string tranche_anciennete
    }

    fact_trajets {
        bigint trajet_sk PK
        int trajet_id
        int date_depart_sk FK
        int heure_depart
        int station_depart_sk FK
        int station_arrivee_sk FK
        int velo_sk FK
        int abonne_sk FK
        numeric duree_minutes
        numeric distance_km
    }

    fact_paiements {
        bigint paiement_sk PK
        int paiement_id
        int date_paiement_sk FK
        int abonne_sk FK
        string formule_payee
        numeric montant_eur
    }

    fact_maintenance {
        bigint intervention_sk PK
        int intervention_id
        int date_intervention_sk FK
        int velo_sk FK
        string type_intervention
        numeric duree_immobilisation_h
        numeric cout_eur
    }

    fact_meteo_quotidienne {
        int date_sk PK
        numeric temperature_c
        numeric precipitations_mm
        numeric vent_kmh
        string condition_meteo
    }