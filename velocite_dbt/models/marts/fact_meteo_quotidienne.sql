SELECT
    (EXTRACT(YEAR FROM date_releve)::int * 10000
     + EXTRACT(MONTH FROM date_releve)::int * 100
     + EXTRACT(DAY FROM date_releve)::int) AS date_sk,
    temperature_c,
    precipitations_mm,
    vent_kmh,
    condition_meteo
FROM {{ ref('stg_meteo') }}
