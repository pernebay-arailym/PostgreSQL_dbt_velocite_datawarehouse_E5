SELECT
    row_number() OVER (ORDER BY t.trajet_id)::bigint AS trajet_sk,
    t.trajet_id,
    (EXTRACT(YEAR FROM t.ts_depart)::int * 10000
     + EXTRACT(MONTH FROM t.ts_depart)::int * 100
     + EXTRACT(DAY FROM t.ts_depart)::int) AS date_depart_sk,
    EXTRACT(HOUR FROM t.ts_depart)::smallint AS heure_depart,
    ds_dep.station_sk AS station_depart_sk,
    ds_arr.station_sk AS station_arrivee_sk,
    dv.velo_sk,
    da.abonne_sk,
    t.duree_minutes,
    t.distance_km
FROM {{ ref('stg_trajets') }} t
LEFT JOIN {{ ref('dim_station') }} ds_dep ON t.station_depart_id = ds_dep.station_id
LEFT JOIN {{ ref('dim_station') }} ds_arr ON t.station_arrivee_id = ds_arr.station_id
LEFT JOIN {{ ref('dim_velo') }} dv ON t.velo_id = dv.velo_id
LEFT JOIN {{ ref('dim_abonne') }} da ON t.abonne_id = da.abonne_id
