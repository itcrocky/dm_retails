-- Build cleaned temporary views from Bronze layer

CREATE OR REPLACE TEMP VIEW vw_bronze_customer_cleaned AS
WITH base AS (
  SELECT
    ROW_NUMBER() OVER (
      ORDER BY COALESCE(name, ''), COALESCE(surname, ''), COALESCE(email, ''), COALESCE(phone, ''), COALESCE(address, '')
    ) AS customer_nk,
    TRIM(name) AS name,
    TRIM(surname) AS surname,
    REGEXP_REPLACE(TRIM(phone), '[^0-9+]', '') AS phone,
    LOWER(TRIM(email)) AS email,
    TRIM(address) AS address,
    CASE
      WHEN UPPER(TRIM(country)) IN ('US', 'USA', 'U.S.', 'U.S.A.', 'UNITED STATES OF AMERICA') THEN 'United States'
      ELSE INITCAP(TRIM(country))
    END AS country,
    CAST(age AS INT) AS age,
    INITCAP(TRIM(gender)) AS gender,
    load_date
  FROM ${schema}.bronze_customer
), dedup AS (
  SELECT *
  FROM (
    SELECT
      *,
      ROW_NUMBER() OVER (
        PARTITION BY customer_nk
        ORDER BY load_date DESC
      ) AS rn
    FROM base
  ) x
  WHERE rn = 1
)
SELECT
  customer_nk,
  name,
  surname,
  phone,
  CASE
    WHEN email RLIKE '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$' THEN email
    ELSE NULL
  END AS email,
  address,
  country,
  CASE WHEN age BETWEEN 0 AND 120 THEN age ELSE NULL END AS age,
  CASE WHEN gender IN ('Male', 'Female', 'Other') THEN gender ELSE 'Other' END AS gender,
  load_date,
  sha2(concat_ws('||',
    CAST(customer_nk AS STRING),
    COALESCE(name, ''), COALESCE(surname, ''), COALESCE(phone, ''), COALESCE(email, ''),
    COALESCE(address, ''), COALESCE(country, ''), COALESCE(CAST(age AS STRING), ''), COALESCE(gender, '')
  ), 256) AS row_hash
FROM dedup;

CREATE OR REPLACE TEMP VIEW vw_bronze_product_cleaned AS
WITH base AS (
  SELECT
    CAST(product_id AS INT) AS product_nk,
    INITCAP(TRIM(product_name)) AS product_name,
    INITCAP(TRIM(product_category)) AS product_category,
    INITCAP(TRIM(product_supplier)) AS product_supplier,
    CASE
      WHEN LOWER(TRIM(selling_price)) = 'n/a' THEN NULL
      ELSE CAST(selling_price AS DECIMAL(12,2))
    END AS selling_price,
    CAST(list_price AS DECIMAL(12,2)) AS list_price,
    load_date
  FROM ${schema}.bronze_product
), dedup AS (
  SELECT *
  FROM (
    SELECT
      *,
      ROW_NUMBER() OVER (
        PARTITION BY product_nk
        ORDER BY load_date DESC
      ) AS rn
    FROM base
  ) x
  WHERE rn = 1
)
SELECT
  product_nk,
  product_name,
  product_category,
  product_supplier,
  CASE WHEN selling_price >= 0 THEN selling_price ELSE NULL END AS selling_price,
  CASE WHEN list_price >= 0 THEN list_price ELSE NULL END AS list_price,
  load_date,
  sha2(concat_ws('||',
    CAST(product_nk AS STRING), COALESCE(product_name, ''), COALESCE(product_category, ''),
    COALESCE(product_supplier, ''), COALESCE(CAST(selling_price AS STRING), ''), COALESCE(CAST(list_price AS STRING), '')
  ), 256) AS row_hash
FROM dedup;

CREATE OR REPLACE TEMP VIEW vw_bronze_order_header_cleaned AS
WITH dedup AS (
  SELECT *
  FROM (
    SELECT
      CAST(order_id AS BIGINT) AS order_id,
      CAST(customer_id AS INT) AS customer_id,
      CAST(order_date AS TIMESTAMP) AS order_date,
      CASE
        WHEN LOWER(TRIM(selling_channel)) IN ('in-store', 'instore') THEN 'In-Store'
        WHEN LOWER(TRIM(selling_channel)) = 'online' THEN 'Online'
        ELSE INITCAP(TRIM(selling_channel))
      END AS selling_channel,
      INITCAP(TRIM(region)) AS region,
      load_date,
      ROW_NUMBER() OVER (
        PARTITION BY CAST(order_id AS BIGINT)
        ORDER BY load_date DESC
      ) AS rn
    FROM ${schema}.bronze_order_header
  ) x
  WHERE rn = 1
)
SELECT
  order_id,
  customer_id,
  order_date,
  selling_channel,
  region,
  load_date
FROM dedup
WHERE order_id IS NOT NULL
  AND customer_id IS NOT NULL
  AND order_date IS NOT NULL;

CREATE OR REPLACE TEMP VIEW vw_bronze_order_line_cleaned AS
WITH dedup AS (
  SELECT *
  FROM (
    SELECT
      CAST(order_line_id AS BIGINT) AS order_line_id,
      CAST(order_id AS BIGINT) AS order_id,
      CAST(product_id AS INT) AS product_id,
      CAST(quantity AS INT) AS quantity,
      CAST(selling_price AS DECIMAL(12,2)) AS selling_price,
      load_date,
      ROW_NUMBER() OVER (
        PARTITION BY CAST(order_line_id AS BIGINT)
        ORDER BY load_date DESC
      ) AS rn
    FROM ${schema}.bronze_order_line
  ) x
  WHERE rn = 1
)
SELECT
  order_line_id,
  order_id,
  product_id,
  quantity,
  selling_price,
  load_date
FROM dedup
WHERE order_line_id IS NOT NULL
  AND order_id IS NOT NULL
  AND product_id IS NOT NULL
  AND quantity > 0
  AND selling_price >= 0;
