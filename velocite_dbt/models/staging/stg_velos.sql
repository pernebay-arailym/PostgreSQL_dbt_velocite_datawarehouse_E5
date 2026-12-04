SELECT DISTINCT
    velo_id::int AS velo_id,
    CASE
        WHEN lower(trim(type_velo)) IN ('électrique', 'electrique') THEN 'Électrique'
        WHEN lower(trim(type_velo)) IN ('mécanique', 'mecanique') THEN 'Mécanique'
        ELSE initcap(trim(type_velo))
    END AS type_velo,
    date_acquisition::date AS date_acquisition,
    lower(trim(etat)) AS etat_courant
FROM raw.velos
WHERE velo_id IS NOT NULL
