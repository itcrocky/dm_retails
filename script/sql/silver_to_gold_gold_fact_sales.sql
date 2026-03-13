-- Build/merge gold_fact_sales from silver_order_header + silver_order_line and gold dimensions

MERGE INTO ${schema}.gold_fact_sales AS t
USING (
  SELECT
    xxhash64(l.order_line_id, l.order_id) AS sales_sk,
    h.order_id,
    l.order_line_id,
    h.customer_sk,
    l.product_sk,
    d.date_sk,
    ch.channel_sk,
    g.geography_sk,
    l.quantity,
    l.selling_price,
    p.list_price,
    CASE
      WHEN p.list_price IS NULL THEN CAST(NULL AS DECIMAL(12,2))
      ELSE CAST(p.list_price - l.selling_price AS DECIMAL(12,2))
    END AS discount_amount,
    CAST(l.quantity * l.selling_price AS DECIMAL(16,2)) AS line_total,
    year(h.order_date) AS order_year,
    month(h.order_date) AS order_month
  FROM ${schema}.silver_order_line l
  INNER JOIN ${schema}.silver_order_header h
    ON l.order_id = h.order_id
  LEFT JOIN ${schema}.gold_dim_product p
    ON l.product_sk = p.product_sk
  INNER JOIN ${schema}.gold_dim_date d
    ON d.date_sk = CAST(date_format(h.order_date, 'yyyyMMdd') AS INT)
  INNER JOIN ${schema}.gold_dim_channel ch
    ON ch.channel_name = h.selling_channel
  LEFT JOIN ${schema}.gold_dim_customer c
    ON h.customer_sk = c.customer_sk
  INNER JOIN ${schema}.gold_dim_geography g
    ON g.region = h.region
   AND g.country = coalesce(c.country, 'Unknown')
   AND g.continent = coalesce(c.continent, 'Other')
) AS s
ON t.sales_sk = s.sales_sk
WHEN MATCHED THEN UPDATE SET
  t.order_id = s.order_id,
  t.order_line_id = s.order_line_id,
  t.customer_sk = s.customer_sk,
  t.product_sk = s.product_sk,
  t.date_sk = s.date_sk,
  t.channel_sk = s.channel_sk,
  t.geography_sk = s.geography_sk,
  t.quantity = s.quantity,
  t.selling_price = s.selling_price,
  t.list_price = s.list_price,
  t.discount_amount = s.discount_amount,
  t.line_total = s.line_total,
  t.order_year = s.order_year,
  t.order_month = s.order_month
WHEN NOT MATCHED THEN INSERT (
  sales_sk,
  order_id,
  order_line_id,
  customer_sk,
  product_sk,
  date_sk,
  channel_sk,
  geography_sk,
  quantity,
  selling_price,
  list_price,
  discount_amount,
  line_total,
  order_year,
  order_month
) VALUES (
  s.sales_sk,
  s.order_id,
  s.order_line_id,
  s.customer_sk,
  s.product_sk,
  s.date_sk,
  s.channel_sk,
  s.geography_sk,
  s.quantity,
  s.selling_price,
  s.list_price,
  s.discount_amount,
  s.line_total,
  s.order_year,
  s.order_month
);
