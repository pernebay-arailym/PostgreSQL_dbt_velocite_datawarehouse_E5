WITH cleaned AS (
    SELECT DISTINCT ON (trajet_id)
        trajet_id::int AS trajet_id,
        velo_id::int AS velo_id,
        abonne_id::int AS abonne_id,
        station_depart_id::int AS station_depart_id,
        station_arrivee_id::int AS station_arrivee_id,
        ts_depart::timestamp AS ts_depart,
        ts_arrivee::timestamp AS ts_arrivee,
        ROUND((EXTRACT(EPOCH FROM (ts_arrivee::timestamp - ts_depart::timestamp)) / 60.0)::numeric, 2) AS duree_minutes,
        CASE
            WHEN distance IS NULL THEN NULL
            WHEN distance::numeric > 200 THEN ROUND((distance::numeric / 1000.0)::numeric, 3)
            ELSE ROUND(distance::numeric, 3)
        END AS distance_km
    FROM raw.trajets
    WHERE trajet_id IS NOT NULL
      AND ts_depart IS NOT NULL
      AND ts_arrivee IS NOT NULL
    ORDER BY trajet_id
)
SELECT *
FROM cleaned
WHERE duree_minutes > 0
  AND duree_minutes <= 1440
  AND (distance_km IS NULL OR (distance_km >= 0 AND distance_km <= 100))
