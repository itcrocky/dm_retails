-- SCD Type 2 load for silver_product

MERGE INTO ${schema}.silver_product AS t
USING vw_bronze_product_cleaned AS s
ON t.product_nk = s.product_nk AND t.is_current = true
WHEN MATCHED AND t.row_hash <> s.row_hash THEN
  UPDATE SET
    t.effective_to = current_timestamp(),
    t.is_current = false,
    t.updated_at = current_timestamp();

INSERT INTO ${schema}.silver_product (
  product_sk,
  product_nk,
  product_name,
  product_category,
  product_supplier,
  selling_price,
  list_price,
  effective_from,
  effective_to,
  is_current,
  row_hash,
  dq_flag,
  load_date,
  updated_at
)
SELECT
  xxhash64(s.product_nk, s.row_hash) AS product_sk,
  s.product_nk,
  s.product_name,
  s.product_category,
  s.product_supplier,
  s.selling_price,
  s.list_price,
  current_timestamp() AS effective_from,
  NULL AS effective_to,
  true AS is_current,
  s.row_hash,
  CASE
    WHEN s.selling_price IS NULL OR s.list_price IS NULL THEN 'WARN'
    ELSE 'PASS'
  END AS dq_flag,
  s.load_date,
  current_timestamp() AS updated_at
FROM vw_bronze_product_cleaned s
LEFT JOIN ${schema}.silver_product t
  ON t.product_nk = s.product_nk
 AND t.is_current = true
WHERE t.product_nk IS NULL OR t.row_hash <> s.row_hash;
