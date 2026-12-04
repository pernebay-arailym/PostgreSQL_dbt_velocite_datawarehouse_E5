WITH dates AS (
    SELECT generate_series('2019-01-01'::date, '2026-12-31'::date, '1 day'::interval)::date AS full_date
)
SELECT
    (EXTRACT(YEAR FROM full_date)::int * 10000
     + EXTRACT(MONTH FROM full_date)::int * 100
     + EXTRACT(DAY FROM full_date)::int) AS date_sk,
    full_date,
    EXTRACT(YEAR FROM full_date)::int AS year,
    EXTRACT(MONTH FROM full_date)::int AS month,
    EXTRACT(DAY FROM full_date)::int AS day,
    EXTRACT(ISODOW FROM full_date)::int AS day_of_week,
    (EXTRACT(ISODOW FROM full_date)::int IN (6, 7)) AS is_weekend
FROM dates
