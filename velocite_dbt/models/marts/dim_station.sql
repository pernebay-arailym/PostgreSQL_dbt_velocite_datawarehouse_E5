SELECT
    row_number() OVER (ORDER BY station_id)::int AS station_sk,
    station_id,
    nom,
    quartier,
    latitude,
    longitude,
    capacite_bornes,
    date_mise_en_service
FROM {{ ref('stg_stations') }}
