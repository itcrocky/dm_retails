-- Build gold_dim_product from current silver_product records

MERGE INTO ${schema}.gold_dim_product AS t
USING (
  SELECT
    product_sk,
    product_nk,
    product_name,
    'General' AS product_sub_category,
    product_category,
    product_supplier,
    list_price,
    CASE
      WHEN list_price < 200 THEN 'Budget'
      WHEN list_price < 1000 THEN 'Mid'
      ELSE 'Premium'
    END AS price_tier,
    is_current
  FROM ${schema}.silver_product
  WHERE is_current = true
) AS s
ON t.product_sk = s.product_sk
WHEN MATCHED THEN UPDATE SET
  t.product_nk = s.product_nk,
  t.product_name = s.product_name,
  t.product_sub_category = s.product_sub_category,
  t.product_category = s.product_category,
  t.product_supplier = s.product_supplier,
  t.list_price = s.list_price,
  t.price_tier = s.price_tier,
  t.is_current = s.is_current
WHEN NOT MATCHED THEN INSERT (
  product_sk,
  product_nk,
  product_name,
  product_sub_category,
  product_category,
  product_supplier,
  list_price,
  price_tier,
  is_current
) VALUES (
  s.product_sk,
  s.product_nk,
  s.product_name,
  s.product_sub_category,
  s.product_category,
  s.product_supplier,
  s.list_price,
  s.price_tier,
  s.is_current
);
