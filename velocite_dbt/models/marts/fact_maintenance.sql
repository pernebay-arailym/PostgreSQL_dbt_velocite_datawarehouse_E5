SELECT
    row_number() OVER (ORDER BY m.intervention_id)::bigint AS intervention_sk,
    m.intervention_id,
    (EXTRACT(YEAR FROM m.date_intervention)::int * 10000
     + EXTRACT(MONTH FROM m.date_intervention)::int * 100
     + EXTRACT(DAY FROM m.date_intervention)::int) AS date_intervention_sk,
    dv.velo_sk,
    m.type_intervention,
    m.duree_immobilisation_h,
    m.cout_eur
FROM {{ ref('stg_maintenance') }} m
LEFT JOIN {{ ref('dim_velo') }} dv ON m.velo_id = dv.velo_id
