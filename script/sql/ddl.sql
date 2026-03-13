-- Retail Demo Medallion DDL (Databricks Delta)
-- Schema: retails_demo
-- Generated: 2026-03-13

CREATE SCHEMA IF NOT EXISTS retails_demo;

-- =====================================================
-- BRONZE LAYER
-- =====================================================

CREATE TABLE IF NOT EXISTS retails_demo.bronze_customer (
  name STRING,
  surname STRING,
  phone STRING,
  email STRING,
  address STRING,
  country STRING,
  age INT,
  gender STRING,
  load_date DATE NOT NULL,
  source_file STRING NOT NULL,
  batch_id STRING NOT NULL,
  ingested_at TIMESTAMP NOT NULL
)
USING DELTA
PARTITIONED BY (load_date);

CREATE TABLE IF NOT EXISTS retails_demo.bronze_product (
  product_id INT,
  product_name STRING,
  product_category STRING,
  product_supplier STRING,
  selling_price STRING,
  list_price DECIMAL(12,2),
  load_date DATE NOT NULL,
  source_file STRING NOT NULL,
  batch_id STRING NOT NULL,
  ingested_at TIMESTAMP NOT NULL
)
USING DELTA
PARTITIONED BY (load_date);

CREATE TABLE IF NOT EXISTS retails_demo.bronze_order_header (
  order_id BIGINT,
  customer_id INT,
  order_date TIMESTAMP,
  selling_channel STRING,
  region STRING,
  load_date DATE NOT NULL,
  source_file STRING NOT NULL,
  batch_id STRING NOT NULL,
  ingested_at TIMESTAMP NOT NULL
)
USING DELTA
PARTITIONED BY (load_date);

CREATE TABLE IF NOT EXISTS retails_demo.bronze_order_line (
  order_id BIGINT,
  order_line_id BIGINT,
  product_id INT,
  quantity INT,
  selling_price DECIMAL(12,2),
  load_date DATE NOT NULL,
  source_file STRING NOT NULL,
  batch_id STRING NOT NULL,
  ingested_at TIMESTAMP NOT NULL
)
USING DELTA
PARTITIONED BY (load_date);

-- =====================================================
-- SILVER LAYER
-- =====================================================

CREATE TABLE IF NOT EXISTS retails_demo.silver_customer (
  customer_sk BIGINT NOT NULL,
  customer_nk INT NOT NULL,
  name STRING,
  surname STRING,
  phone STRING,
  email STRING,
  address STRING,
  country STRING,
  age INT,
  gender STRING,
  effective_from TIMESTAMP NOT NULL,
  effective_to TIMESTAMP,
  is_current BOOLEAN NOT NULL,
  row_hash STRING NOT NULL,
  dq_flag STRING NOT NULL,
  load_date DATE NOT NULL,
  updated_at TIMESTAMP NOT NULL
)
USING DELTA
PARTITIONED BY (load_date);

CREATE TABLE IF NOT EXISTS retails_demo.silver_product (
  product_sk BIGINT NOT NULL,
  product_nk INT NOT NULL,
  product_name STRING,
  product_category STRING,
  product_supplier STRING,
  selling_price DECIMAL(12,2),
  list_price DECIMAL(12,2),
  effective_from TIMESTAMP NOT NULL,
  effective_to TIMESTAMP,
  is_current BOOLEAN NOT NULL,
  row_hash STRING NOT NULL,
  dq_flag STRING NOT NULL,
  load_date DATE NOT NULL,
  updated_at TIMESTAMP NOT NULL
)
USING DELTA
PARTITIONED BY (load_date);

CREATE TABLE IF NOT EXISTS retails_demo.silver_order_header (
  order_id BIGINT NOT NULL,
  customer_sk BIGINT NOT NULL,
  order_date TIMESTAMP NOT NULL,
  selling_channel STRING,
  region STRING,
  load_date DATE NOT NULL,
  updated_at TIMESTAMP NOT NULL
)
USING DELTA
PARTITIONED BY (load_date);

CREATE TABLE IF NOT EXISTS retails_demo.silver_order_line (
  order_line_id BIGINT NOT NULL,
  order_id BIGINT NOT NULL,
  product_sk BIGINT NOT NULL,
  quantity INT NOT NULL,
  selling_price DECIMAL(12,2) NOT NULL,
  load_date DATE NOT NULL,
  updated_at TIMESTAMP NOT NULL
)
USING DELTA
PARTITIONED BY (load_date);

CREATE TABLE IF NOT EXISTS retails_demo.silver_dq_results (
  dq_id BIGINT NOT NULL,
  table_name STRING NOT NULL,
  column_name STRING,
  check_type STRING NOT NULL,
  check_status STRING NOT NULL,
  failed_count BIGINT NOT NULL,
  failed_pct DECIMAL(8,4) NOT NULL,
  check_date DATE NOT NULL,
  batch_id STRING NOT NULL,
  created_at TIMESTAMP NOT NULL
)
USING DELTA
PARTITIONED BY (check_date);

-- Silver constraints
ALTER TABLE retails_demo.silver_order_line
  ADD CONSTRAINT chk_silver_order_line_quantity_positive CHECK (quantity > 0);

ALTER TABLE retails_demo.silver_order_line
  ADD CONSTRAINT chk_silver_order_line_selling_price_non_negative CHECK (selling_price >= 0);

ALTER TABLE retails_demo.silver_customer
  ADD CONSTRAINT chk_silver_customer_age_valid CHECK (age IS NULL OR (age >= 0 AND age <= 120));

ALTER TABLE retails_demo.silver_product
  ADD CONSTRAINT chk_silver_product_prices_non_negative CHECK (
    (selling_price IS NULL OR selling_price >= 0) AND (list_price IS NULL OR list_price >= 0)
  );

-- =====================================================
-- GOLD LAYER
-- =====================================================

CREATE TABLE IF NOT EXISTS retails_demo.gold_dim_customer (
  customer_sk BIGINT NOT NULL,
  customer_nk INT NOT NULL,
  full_name STRING,
  email STRING,
  phone STRING,
  address STRING,
  country STRING,
  region STRING,
  continent STRING,
  age INT,
  age_group STRING,
  gender STRING,
  is_current BOOLEAN NOT NULL
)
USING DELTA;

CREATE TABLE IF NOT EXISTS retails_demo.gold_dim_product (
  product_sk BIGINT NOT NULL,
  product_nk INT NOT NULL,
  product_name STRING,
  product_sub_category STRING,
  product_category STRING,
  product_supplier STRING,
  list_price DECIMAL(12,2),
  price_tier STRING,
  is_current BOOLEAN NOT NULL
)
USING DELTA;

CREATE TABLE IF NOT EXISTS retails_demo.gold_dim_date (
  date_sk INT NOT NULL,
  full_date DATE NOT NULL,
  day INT NOT NULL,
  day_name STRING NOT NULL,
  week INT NOT NULL,
  month INT NOT NULL,
  month_name STRING NOT NULL,
  quarter INT NOT NULL,
  year INT NOT NULL,
  is_weekend BOOLEAN NOT NULL
)
USING DELTA;

CREATE TABLE IF NOT EXISTS retails_demo.gold_dim_channel (
  channel_sk INT NOT NULL,
  channel_name STRING NOT NULL,
  channel_type STRING
)
USING DELTA;

CREATE TABLE IF NOT EXISTS retails_demo.gold_dim_geography (
  geography_sk INT NOT NULL,
  region STRING,
  country STRING,
  continent STRING
)
USING DELTA;

CREATE TABLE IF NOT EXISTS retails_demo.gold_fact_sales (
  sales_sk BIGINT NOT NULL,
  order_id BIGINT NOT NULL,
  order_line_id BIGINT NOT NULL,
  customer_sk BIGINT NOT NULL,
  product_sk BIGINT NOT NULL,
  date_sk INT NOT NULL,
  channel_sk INT NOT NULL,
  geography_sk INT NOT NULL,
  quantity INT NOT NULL,
  selling_price DECIMAL(12,2) NOT NULL,
  list_price DECIMAL(12,2),
  discount_amount DECIMAL(12,2),
  line_total DECIMAL(16,2) NOT NULL,
  order_year INT NOT NULL,
  order_month INT NOT NULL
)
USING DELTA
PARTITIONED BY (order_year, order_month);

-- Gold constraints
ALTER TABLE retails_demo.gold_fact_sales
  ADD CONSTRAINT chk_gold_fact_sales_quantity_positive CHECK (quantity > 0);

ALTER TABLE retails_demo.gold_fact_sales
  ADD CONSTRAINT chk_gold_fact_sales_selling_price_non_negative CHECK (selling_price >= 0);

ALTER TABLE retails_demo.gold_fact_sales
  ADD CONSTRAINT chk_gold_fact_sales_line_total_non_negative CHECK (line_total >= 0);

ALTER TABLE retails_demo.gold_fact_sales
  ADD CONSTRAINT chk_gold_fact_sales_order_month CHECK (order_month BETWEEN 1 AND 12);

ALTER TABLE retails_demo.gold_dim_date
  ADD CONSTRAINT chk_gold_dim_date_month CHECK (month BETWEEN 1 AND 12);

ALTER TABLE retails_demo.gold_dim_date
  ADD CONSTRAINT chk_gold_dim_date_quarter CHECK (quarter BETWEEN 1 AND 4);

ALTER TABLE retails_demo.gold_dim_date
  ADD CONSTRAINT chk_gold_dim_date_day CHECK (day BETWEEN 1 AND 31);

-- =====================================================
-- RECOMMENDED POST-DEPLOY OPTIMIZATIONS
-- Run after data load cycles.
-- =====================================================

-- OPTIMIZE retails_demo.silver_customer ZORDER BY (customer_nk, is_current);
-- OPTIMIZE retails_demo.silver_product ZORDER BY (product_nk, is_current, product_category);
-- OPTIMIZE retails_demo.silver_order_header ZORDER BY (order_id, customer_sk, order_date);
-- OPTIMIZE retails_demo.silver_order_line ZORDER BY (order_id, product_sk);
-- OPTIMIZE retails_demo.gold_fact_sales ZORDER BY (date_sk, product_sk, customer_sk);

-- =====================================================
-- OPTIONAL: INFORMATIVE KEYS (for documentation/governance)
-- Some Databricks runtimes treat PK/FK as informational only.
-- =====================================================

-- ALTER TABLE retails_demo.gold_dim_customer ADD CONSTRAINT pk_gold_dim_customer PRIMARY KEY (customer_sk);
-- ALTER TABLE retails_demo.gold_dim_product ADD CONSTRAINT pk_gold_dim_product PRIMARY KEY (product_sk);
-- ALTER TABLE retails_demo.gold_dim_date ADD CONSTRAINT pk_gold_dim_date PRIMARY KEY (date_sk);
-- ALTER TABLE retails_demo.gold_dim_channel ADD CONSTRAINT pk_gold_dim_channel PRIMARY KEY (channel_sk);
-- ALTER TABLE retails_demo.gold_dim_geography ADD CONSTRAINT pk_gold_dim_geography PRIMARY KEY (geography_sk);
-- ALTER TABLE retails_demo.gold_fact_sales ADD CONSTRAINT pk_gold_fact_sales PRIMARY KEY (sales_sk);
-- ALTER TABLE retails_demo.gold_fact_sales ADD CONSTRAINT fk_gold_fact_sales_customer FOREIGN KEY (customer_sk) REFERENCES retails_demo.gold_dim_customer(customer_sk);
-- ALTER TABLE retails_demo.gold_fact_sales ADD CONSTRAINT fk_gold_fact_sales_product FOREIGN KEY (product_sk) REFERENCES retails_demo.gold_dim_product(product_sk);
-- ALTER TABLE retails_demo.gold_fact_sales ADD CONSTRAINT fk_gold_fact_sales_date FOREIGN KEY (date_sk) REFERENCES retails_demo.gold_dim_date(date_sk);
-- ALTER TABLE retails_demo.gold_fact_sales ADD CONSTRAINT fk_gold_fact_sales_channel FOREIGN KEY (channel_sk) REFERENCES retails_demo.gold_dim_channel(channel_sk);
-- ALTER TABLE retails_demo.gold_fact_sales ADD CONSTRAINT fk_gold_fact_sales_geography FOREIGN KEY (geography_sk) REFERENCES retails_demo.gold_dim_geography(geography_sk);
