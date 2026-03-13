-- Build/merge gold_dim_date from silver_order_header order_date values

MERGE INTO ${schema}.gold_dim_date AS t
USING (
  SELECT DISTINCT
    CAST(date_format(order_date, 'yyyyMMdd') AS INT) AS date_sk,
    CAST(order_date AS DATE) AS full_date,
    day(order_date) AS day,
    date_format(order_date, 'EEEE') AS day_name,
    weekofyear(order_date) AS week,
    month(order_date) AS month,
    date_format(order_date, 'MMMM') AS month_name,
    quarter(order_date) AS quarter,
    year(order_date) AS year,
    CASE WHEN dayofweek(order_date) IN (1, 7) THEN true ELSE false END AS is_weekend
  FROM ${schema}.silver_order_header
  WHERE order_date IS NOT NULL
) AS s
ON t.date_sk = s.date_sk
WHEN MATCHED THEN UPDATE SET
  t.full_date = s.full_date,
  t.day = s.day,
  t.day_name = s.day_name,
  t.week = s.week,
  t.month = s.month,
  t.month_name = s.month_name,
  t.quarter = s.quarter,
  t.year = s.year,
  t.is_weekend = s.is_weekend
WHEN NOT MATCHED THEN INSERT (
  date_sk,
  full_date,
  day,
  day_name,
  week,
  month,
  month_name,
  quarter,
  year,
  is_weekend
) VALUES (
  s.date_sk,
  s.full_date,
  s.day,
  s.day_name,
  s.week,
  s.month,
  s.month_name,
  s.quarter,
  s.year,
  s.is_weekend
);
