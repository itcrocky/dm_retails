-- SCD Type 2 load for silver_customer

MERGE INTO ${schema}.silver_customer AS t
USING vw_bronze_customer_cleaned AS s
ON t.customer_nk = s.customer_nk AND t.is_current = true
WHEN MATCHED AND t.row_hash <> s.row_hash THEN
  UPDATE SET
    t.effective_to = current_timestamp(),
    t.is_current = false,
    t.updated_at = current_timestamp();

INSERT INTO ${schema}.silver_customer (
  customer_sk,
  customer_nk,
  name,
  surname,
  phone,
  email,
  address,
  country,
  age,
  gender,
  effective_from,
  effective_to,
  is_current,
  row_hash,
  dq_flag,
  load_date,
  updated_at
)
SELECT
  xxhash64(s.customer_nk, s.row_hash) AS customer_sk,
  s.customer_nk,
  s.name,
  s.surname,
  s.phone,
  s.email,
  s.address,
  s.country,
  s.age,
  s.gender,
  current_timestamp() AS effective_from,
  NULL AS effective_to,
  true AS is_current,
  s.row_hash,
  CASE
    WHEN s.email IS NULL OR s.country IS NULL THEN 'WARN'
    ELSE 'PASS'
  END AS dq_flag,
  s.load_date,
  current_timestamp() AS updated_at
FROM vw_bronze_customer_cleaned s
LEFT JOIN ${schema}.silver_customer t
  ON t.customer_nk = s.customer_nk
 AND t.is_current = true
WHERE t.customer_nk IS NULL OR t.row_hash <> s.row_hash;
