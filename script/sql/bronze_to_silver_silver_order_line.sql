-- Upsert load for silver_order_line

MERGE INTO ${schema}.silver_order_line AS t
USING (
  SELECT
    l.order_line_id,
    l.order_id,
    p.product_sk,
    l.quantity,
    l.selling_price,
    l.load_date
  FROM vw_bronze_order_line_cleaned l
  INNER JOIN ${schema}.silver_order_header h
    ON h.order_id = l.order_id
  INNER JOIN ${schema}.silver_product p
    ON p.product_nk = l.product_id
   AND p.is_current = true
) AS s
ON t.order_line_id = s.order_line_id
WHEN MATCHED THEN
  UPDATE SET
    t.order_id = s.order_id,
    t.product_sk = s.product_sk,
    t.quantity = s.quantity,
    t.selling_price = s.selling_price,
    t.load_date = s.load_date,
    t.updated_at = current_timestamp()
WHEN NOT MATCHED THEN
  INSERT (
    order_line_id,
    order_id,
    product_sk,
    quantity,
    selling_price,
    load_date,
    updated_at
  )
  VALUES (
    s.order_line_id,
    s.order_id,
    s.product_sk,
    s.quantity,
    s.selling_price,
    s.load_date,
    current_timestamp()
  );
