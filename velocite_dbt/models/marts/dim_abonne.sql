SELECT
    row_number() OVER (ORDER BY abonne_id)::int AS abonne_sk,
    abonne_id,
    abonne_id_hash,
    formule_courante,
    date_inscription,
    tranche_age,
    tranche_anciennete
FROM {{ ref('stg_abonnes') }}
