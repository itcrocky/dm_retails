-- Build/merge gold_dim_channel from silver_order_header selling_channel values

MERGE INTO ${schema}.gold_dim_channel AS t
USING (
  SELECT
    dense_rank() OVER (ORDER BY selling_channel) AS channel_sk,
    selling_channel AS channel_name,
    CASE
      WHEN lower(selling_channel) = 'online' THEN 'Digital'
      WHEN lower(selling_channel) = 'in-store' THEN 'Physical'
      ELSE 'Other'
    END AS channel_type
  FROM (
    SELECT DISTINCT selling_channel
    FROM ${schema}.silver_order_header
    WHERE selling_channel IS NOT NULL
  ) x
) AS s
ON t.channel_name = s.channel_name
WHEN MATCHED THEN UPDATE SET
  t.channel_sk = s.channel_sk,
  t.channel_type = s.channel_type
WHEN NOT MATCHED THEN INSERT (
  channel_sk,
  channel_name,
  channel_type
) VALUES (
  s.channel_sk,
  s.channel_name,
  s.channel_type
);
