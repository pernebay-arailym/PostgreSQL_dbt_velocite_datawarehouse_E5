WITH parsed AS (
    SELECT DISTINCT ON (date_releve)
        CASE
            WHEN trim(date_releve) ~ '^\d{4}-\d{2}-\d{2}$' THEN trim(date_releve)::date
            WHEN trim(date_releve) ~ '^\d{2}/\d{2}/\d{4}$' THEN to_date(trim(date_releve), 'DD/MM/YYYY')
            ELSE NULL
        END AS date_releve,
        CASE
            WHEN NULLIF(replace(trim(temperature_moy), ',', '.'), '')::numeric > 45
                THEN ROUND(((NULLIF(replace(trim(temperature_moy), ',', '.'), '')::numeric - 32.0) * 5.0 / 9.0)::numeric, 2)
            ELSE ROUND(NULLIF(replace(trim(temperature_moy), ',', '.'), '')::numeric, 2)
        END AS temperature_c,
        ROUND(COALESCE(NULLIF(replace(trim(precipitations), ',', '.'), '')::numeric, 0), 2) AS precipitations_mm,
        ROUND(COALESCE(NULLIF(replace(trim(vent_kmh), ',', '.'), '')::numeric, 0), 2) AS vent_kmh,
        CASE
            WHEN condition IS NULL OR trim(condition) = '' THEN 'Non renseigne'
            WHEN lower(trim(condition)) = 'soleil' THEN 'Soleil'
            WHEN lower(trim(condition)) = 'pluie' THEN 'Pluie'
            WHEN lower(trim(condition)) = 'nuageux' THEN 'Nuageux'
            WHEN lower(trim(condition)) = 'brouillard' THEN 'Brouillard'
            ELSE initcap(trim(condition))
        END AS condition_meteo
    FROM raw.meteo_quotidienne
    ORDER BY date_releve
)
SELECT *
FROM parsed
WHERE date_releve IS NOT NULL
