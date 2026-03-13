-- Persist data quality checks into silver_dq_results

INSERT INTO ${schema}.silver_dq_results (
  dq_id,
  table_name,
  column_name,
  check_type,
  check_status,
  failed_count,
  failed_pct,
  check_date,
  batch_id,
  created_at
)
WITH checks AS (
  SELECT
    'silver_customer' AS table_name,
    'email' AS column_name,
    'FORMAT_CHECK' AS check_type,
    SUM(CASE WHEN email IS NOT NULL AND NOT(email RLIKE '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$') THEN 1 ELSE 0 END) AS failed_count,
    COUNT(1) AS total_count
  FROM ${schema}.silver_customer
  WHERE is_current = true

  UNION ALL
  SELECT
    'silver_customer' AS table_name,
    'customer_nk' AS column_name,
    'UNIQUENESS_CHECK' AS check_type,
    (COUNT(1) - COUNT(DISTINCT customer_nk)) AS failed_count,
    COUNT(1) AS total_count
  FROM ${schema}.silver_customer
  WHERE is_current = true

  UNION ALL
  SELECT
    'silver_product' AS table_name,
    'product_nk' AS column_name,
    'UNIQUENESS_CHECK' AS check_type,
    (COUNT(1) - COUNT(DISTINCT product_nk)) AS failed_count,
    COUNT(1) AS total_count
  FROM ${schema}.silver_product
  WHERE is_current = true

  UNION ALL
  SELECT
    'silver_order_header' AS table_name,
    'customer_sk' AS column_name,
    'FK_CHECK' AS check_type,
    SUM(CASE WHEN c.customer_sk IS NULL THEN 1 ELSE 0 END) AS failed_count,
    COUNT(1) AS total_count
  FROM ${schema}.silver_order_header h
  LEFT JOIN ${schema}.silver_customer c
    ON h.customer_sk = c.customer_sk

  UNION ALL
  SELECT
    'silver_order_line' AS table_name,
    'order_id' AS column_name,
    'FK_CHECK' AS check_type,
    SUM(CASE WHEN h.order_id IS NULL THEN 1 ELSE 0 END) AS failed_count,
    COUNT(1) AS total_count
  FROM ${schema}.silver_order_line l
  LEFT JOIN ${schema}.silver_order_header h
    ON l.order_id = h.order_id

  UNION ALL
  SELECT
    'silver_order_line' AS table_name,
    'quantity' AS column_name,
    'RANGE_CHECK' AS check_type,
    SUM(CASE WHEN quantity <= 0 THEN 1 ELSE 0 END) AS failed_count,
    COUNT(1) AS total_count
  FROM ${schema}.silver_order_line
)
SELECT
  CAST(unix_timestamp(current_timestamp()) * 1000000 AS BIGINT) + ROW_NUMBER() OVER (ORDER BY table_name, column_name, check_type) AS dq_id,
  table_name,
  column_name,
  check_type,
  CASE WHEN failed_count > 0 THEN 'FAIL' ELSE 'PASS' END AS check_status,
  CAST(failed_count AS BIGINT) AS failed_count,
  CASE
    WHEN total_count = 0 THEN CAST(0 AS DECIMAL(8,4))
    ELSE CAST(failed_count * 100.0 / total_count AS DECIMAL(8,4))
  END AS failed_pct,
  current_date() AS check_date,
  date_format(current_timestamp(), 'yyyyMMddHHmmss') AS batch_id,
  current_timestamp() AS created_at
FROM checks;
