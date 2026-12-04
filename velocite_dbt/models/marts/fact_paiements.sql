SELECT
    row_number() OVER (ORDER BY p.paiement_id)::bigint AS paiement_sk,
    p.paiement_id,
    (EXTRACT(YEAR FROM p.date_paiement)::int * 10000
     + EXTRACT(MONTH FROM p.date_paiement)::int * 100
     + EXTRACT(DAY FROM p.date_paiement)::int) AS date_paiement_sk,
    da.abonne_sk,
    p.formule_payee,
    p.montant_eur
FROM {{ ref('stg_paiements') }} p
LEFT JOIN {{ ref('dim_abonne') }} da ON p.abonne_id = da.abonne_id
