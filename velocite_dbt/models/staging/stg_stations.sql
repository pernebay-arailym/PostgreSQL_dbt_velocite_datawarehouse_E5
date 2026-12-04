SELECT DISTINCT
    station_id::int AS station_id,
    trim(nom) AS nom,
    COALESCE(NULLIF(trim(quartier), ''), 'Non renseigne') AS quartier,
    latitude::numeric(9,6) AS latitude,
    longitude::numeric(9,6) AS longitude,
    capacite_bornes::int AS capacite_bornes,
    date_mise_en_service::date AS date_mise_en_service
FROM raw.stations
WHERE station_id IS NOT NULL
