WITH dedup AS (
    SELECT DISTINCT ON (abonne_id)
        abonne_id::int AS abonne_id,
        encode(digest(abonne_id::text || ':velocite_salt_e5', 'sha256'), 'hex') AS abonne_id_hash,
        date_naissance::date AS date_naissance,
        CASE
            WHEN lower(trim(formule)) = 'mensuel' THEN 'Mensuel'
            WHEN lower(trim(formule)) = 'annuel' THEN 'Annuel'
            WHEN lower(trim(formule)) = 'pass jour' THEN 'Pass jour'
            ELSE initcap(trim(formule))
        END AS formule_courante,
        CASE
            WHEN date_inscription ~ '^\d{4}-\d{2}-\d{2}$' THEN date_inscription::date
            WHEN date_inscription ~ '^\d{2}/\d{2}/\d{4}$' THEN to_date(date_inscription, 'DD/MM/YYYY')
            ELSE NULL
        END AS date_inscription
    FROM raw.abonnes
    WHERE abonne_id IS NOT NULL
    ORDER BY abonne_id
)
SELECT
    abonne_id,
    abonne_id_hash,
    formule_courante,
    date_inscription,
    CASE
        WHEN date_naissance IS NULL THEN 'Inconnu'
        WHEN EXTRACT(YEAR FROM age(CURRENT_DATE, date_naissance)) < 25 THEN '18-24'
        WHEN EXTRACT(YEAR FROM age(CURRENT_DATE, date_naissance)) < 35 THEN '25-34'
        WHEN EXTRACT(YEAR FROM age(CURRENT_DATE, date_naissance)) < 45 THEN '35-44'
        WHEN EXTRACT(YEAR FROM age(CURRENT_DATE, date_naissance)) < 60 THEN '45-59'
        ELSE '60+'
    END AS tranche_age,
    CASE
        WHEN date_inscription IS NULL THEN 'Inconnu'
        WHEN (CURRENT_DATE - date_inscription) < 180 THEN '< 6 mois'
        WHEN (CURRENT_DATE - date_inscription) < 365 THEN '6-12 mois'
        WHEN (CURRENT_DATE - date_inscription) < 730 THEN '1-2 ans'
        ELSE '2+ ans'
    END AS tranche_anciennete
FROM dedup
