SELECT DISTINCT ON (intervention_id)
    intervention_id::int AS intervention_id,
    velo_id::int AS velo_id,
    date_intervention::date AS date_intervention,
    CASE
        WHEN lower(trim(type_intervention)) IN ('crevaison') THEN 'Crevaison'
        WHEN lower(trim(type_intervention)) IN ('freins') THEN 'Freins'
        WHEN lower(trim(type_intervention)) IN ('chaîne', 'chaine') THEN 'Chaîne'
        WHEN lower(trim(type_intervention)) IN ('vandalisme') THEN 'Vandalisme'
        WHEN lower(trim(type_intervention)) IN ('révision', 'revision') THEN 'Révision'
        WHEN lower(trim(type_intervention)) IN ('éclairage', 'eclairage') THEN 'Éclairage'
        WHEN lower(trim(type_intervention)) IN ('batterie') THEN 'Batterie'
        ELSE initcap(trim(type_intervention))
    END AS type_intervention,
    duree_immobilisation_h::numeric(6,1) AS duree_immobilisation_h,
    COALESCE(cout_eur::numeric(8,2), 0.00) AS cout_eur
FROM raw.interventions_maintenance
WHERE intervention_id IS NOT NULL
  AND duree_immobilisation_h::numeric > 0
ORDER BY intervention_id
