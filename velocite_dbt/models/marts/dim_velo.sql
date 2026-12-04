SELECT
    row_number() OVER (ORDER BY velo_id)::int AS velo_sk,
    velo_id,
    type_velo,
    date_acquisition,
    etat_courant
FROM {{ ref('stg_velos') }}
