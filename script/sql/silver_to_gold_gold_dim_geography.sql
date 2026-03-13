-- Build/merge gold_dim_geography from silver_order_header and gold_dim_customer

MERGE INTO ${schema}.gold_dim_geography AS t
USING (
  SELECT
    dense_rank() OVER (ORDER BY region, country, continent) AS geography_sk,
    region,
    country,
    continent
  FROM (
    SELECT DISTINCT
      h.region,
      coalesce(c.country, 'Unknown') AS country,
      coalesce(c.continent, 'Other') AS continent
    FROM ${schema}.silver_order_header h
    LEFT JOIN ${schema}.gold_dim_customer c
      ON h.customer_sk = c.customer_sk
  ) x
) AS s
ON t.region = s.region AND t.country = s.country AND t.continent = s.continent
WHEN MATCHED THEN UPDATE SET
  t.geography_sk = s.geography_sk
WHEN NOT MATCHED THEN INSERT (
  geography_sk,
  region,
  country,
  continent
) VALUES (
  s.geography_sk,
  s.region,
  s.country,
  s.continent
);
