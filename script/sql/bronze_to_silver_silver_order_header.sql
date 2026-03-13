-- Upsert load for silver_order_header

MERGE INTO ${schema}.silver_order_header AS t
USING (
  SELECT
    h.order_id,
    c.customer_sk,
    h.order_date,
    h.selling_channel,
    h.region,
    h.load_date
  FROM vw_bronze_order_header_cleaned h
  INNER JOIN ${schema}.silver_customer c
    ON c.customer_nk = h.customer_id
   AND c.is_current = true
) AS s
ON t.order_id = s.order_id
WHEN MATCHED THEN
  UPDATE SET
    t.customer_sk = s.customer_sk,
    t.order_date = s.order_date,
    t.selling_channel = s.selling_channel,
    t.region = s.region,
    t.load_date = s.load_date,
    t.updated_at = current_timestamp()
WHEN NOT MATCHED THEN
  INSERT (
    order_id,
    customer_sk,
    order_date,
    selling_channel,
    region,
    load_date,
    updated_at
  )
  VALUES (
    s.order_id,
    s.customer_sk,
    s.order_date,
    s.selling_channel,
    s.region,
    s.load_date,
    current_timestamp()
  );
