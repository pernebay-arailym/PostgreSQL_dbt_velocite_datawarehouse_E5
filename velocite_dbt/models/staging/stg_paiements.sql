SELECT DISTINCT ON (paiement_id)
    paiement_id::int AS paiement_id,
    abonne_id::int AS abonne_id,
    date_paiement::date AS date_paiement,
    CASE
        WHEN lower(trim(formule)) = 'mensuel' THEN 'Mensuel'
        WHEN lower(trim(formule)) = 'annuel' THEN 'Annuel'
        WHEN lower(trim(formule)) = 'pass jour' THEN 'Pass jour'
        ELSE initcap(trim(formule))
    END AS formule_payee,
    montant::numeric(8,2) AS montant_eur
FROM raw.paiements
WHERE paiement_id IS NOT NULL
  AND montant::numeric >= 0
ORDER BY paiement_id
