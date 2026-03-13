# Physical Data Model - Retail Demo (Databricks)

## 1. Introduction

This document defines the Databricks physical data model for the medallion architecture based on the logical model.

- Platform: Databricks (Delta Lake)
- Schema: retails_demo
- Layers: Bronze, Silver, Gold
- Source entities: customer, product, order_header, order_line
- Processing: daily batch ingestion and transformation

This model is optimized for:
- reliable batch ingestion in Bronze
- cleansing, deduplication, and SCD Type 2 history in Silver
- dimensional analytics in Gold

## 2. Physical Design Principles

- Storage format: Delta for all tables
- Naming convention: retails_demo.<layer>_<entity>
- Metadata columns: include ingestion and audit columns in Bronze/Silver
- SCD Type 2: implemented for customer and product in Silver
- DQ checks: persisted in silver_dq_results
- Performance:
  - Bronze/Silver partition by load_date
  - Gold fact partition by order_year, order_month
  - Z-ORDER on high-cardinality join/filter keys
- Constraints:
  - Use Delta CHECK constraints where applicable
  - PK/FK are informational in Databricks and enforced in ETL logic

## 3. Data Model by Layer

### 3.1 Bronze Layer (Raw Landing)

Purpose: store source schema as-is with ingestion metadata.

Tables:
- retails_demo.bronze_customer
- retails_demo.bronze_product
- retails_demo.bronze_order_header
- retails_demo.bronze_order_line

#### Table Specifications

##### retails_demo.bronze_customer
| Column | Databricks Type | Nullable | Notes |
|---|---|---|---|
| name | STRING | Y | Source as-is |
| surname | STRING | Y | Source as-is |
| phone | STRING | Y | Source as-is |
| email | STRING | Y | May contain invalid formats |
| address | STRING | Y | Source as-is |
| country | STRING | Y | May contain USA/US/U.S. variants |
| age | INT | Y | Source as-is |
| gender | STRING | Y | Source as-is |
| load_date | DATE | N | Ingestion date |
| source_file | STRING | N | Input file name |
| batch_id | STRING | N | Batch identifier |
| ingested_at | TIMESTAMP | N | Ingestion timestamp |

Partition: load_date

##### retails_demo.bronze_product
| Column | Databricks Type | Nullable | Notes |
|---|---|---|---|
| product_id | INT | Y | Source key |
| product_name | STRING | Y | Source as-is |
| product_category | STRING | Y | Source as-is |
| product_supplier | STRING | Y | Source as-is |
| selling_price | STRING | Y | May include non-numeric values |
| list_price | DECIMAL(12,2) | Y | Source as-is |
| load_date | DATE | N | Ingestion date |
| source_file | STRING | N | Input file name |
| batch_id | STRING | N | Batch identifier |
| ingested_at | TIMESTAMP | N | Ingestion timestamp |

Partition: load_date

##### retails_demo.bronze_order_header
| Column | Databricks Type | Nullable | Notes |
|---|---|---|---|
| order_id | BIGINT | Y | Source order key |
| customer_id | INT | Y | Source customer key |
| order_date | TIMESTAMP | Y | Source timestamp |
| selling_channel | STRING | Y | Source as-is |
| region | STRING | Y | Source as-is |
| load_date | DATE | N | Ingestion date |
| source_file | STRING | N | Input file name |
| batch_id | STRING | N | Batch identifier |
| ingested_at | TIMESTAMP | N | Ingestion timestamp |

Partition: load_date

##### retails_demo.bronze_order_line
| Column | Databricks Type | Nullable | Notes |
|---|---|---|---|
| order_id | BIGINT | Y | Source order key |
| order_line_id | BIGINT | Y | Source line key |
| product_id | INT | Y | Source product key |
| quantity | INT | Y | Source quantity |
| selling_price | DECIMAL(12,2) | Y | Source line selling price |
| load_date | DATE | N | Ingestion date |
| source_file | STRING | N | Input file name |
| batch_id | STRING | N | Batch identifier |
| ingested_at | TIMESTAMP | N | Ingestion timestamp |

Partition: load_date

#### Bronze ER Diagram

```mermaid
erDiagram
    bronze_customer {
        string name
        string surname
        string phone
        string email
        string address
        string country
        int age
        string gender
        date load_date
        string source_file
        string batch_id
        timestamp ingested_at
    }
    bronze_product {
        int product_id
        string product_name
        string product_category
        string product_supplier
        string selling_price
        decimal list_price
        date load_date
        string source_file
        string batch_id
        timestamp ingested_at
    }
    bronze_order_header {
        bigint order_id
        int customer_id
        timestamp order_date
        string selling_channel
        string region
        date load_date
        string source_file
        string batch_id
        timestamp ingested_at
    }
    bronze_order_line {
        bigint order_id
        bigint order_line_id
        int product_id
        int quantity
        decimal selling_price
        date load_date
        string source_file
        string batch_id
        timestamp ingested_at
    }

    bronze_order_header ||--o{ bronze_order_line : order_id
    bronze_order_header }o--|| bronze_customer : customer_id
    bronze_order_line }o--|| bronze_product : product_id
```

### 3.2 Silver Layer (Cleansed + Conformed)

Purpose: deduplicate, standardize, enforce quality rules, and maintain SCD Type 2 history.

Tables:
- retails_demo.silver_customer
- retails_demo.silver_product
- retails_demo.silver_order_header
- retails_demo.silver_order_line
- retails_demo.silver_dq_results

#### Table Specifications

##### retails_demo.silver_customer (SCD Type 2)
| Column | Databricks Type | Nullable | Notes |
|---|---|---|---|
| customer_sk | BIGINT | N | Surrogate key |
| customer_nk | INT | N | Natural customer key |
| name | STRING | Y | Cleaned |
| surname | STRING | Y | Cleaned |
| phone | STRING | Y | Standardized |
| email | STRING | Y | Validated |
| address | STRING | Y | Cleaned |
| country | STRING | Y | Standardized |
| age | INT | Y | Validated |
| gender | STRING | Y | Standardized |
| effective_from | TIMESTAMP | N | SCD2 start |
| effective_to | TIMESTAMP | Y | SCD2 end (null=current) |
| is_current | BOOLEAN | N | Active flag |
| row_hash | STRING | N | Change detection hash |
| dq_flag | STRING | N | PASS/WARN/FAIL |
| load_date | DATE | N | Pipeline load date |
| updated_at | TIMESTAMP | N | Update timestamp |

Partition: load_date
ZORDER: customer_nk, is_current

##### retails_demo.silver_product (SCD Type 2)
| Column | Databricks Type | Nullable | Notes |
|---|---|---|---|
| product_sk | BIGINT | N | Surrogate key |
| product_nk | INT | N | Natural product key |
| product_name | STRING | Y | Standardized |
| product_category | STRING | Y | Standardized |
| product_supplier | STRING | Y | Standardized |
| selling_price | DECIMAL(12,2) | Y | Numeric cleaned |
| list_price | DECIMAL(12,2) | Y | Validated |
| effective_from | TIMESTAMP | N | SCD2 start |
| effective_to | TIMESTAMP | Y | SCD2 end (null=current) |
| is_current | BOOLEAN | N | Active flag |
| row_hash | STRING | N | Change detection hash |
| dq_flag | STRING | N | PASS/WARN/FAIL |
| load_date | DATE | N | Pipeline load date |
| updated_at | TIMESTAMP | N | Update timestamp |

Partition: load_date
ZORDER: product_nk, is_current, product_category

##### retails_demo.silver_order_header
| Column | Databricks Type | Nullable | Notes |
|---|---|---|---|
| order_id | BIGINT | N | Business order key |
| customer_sk | BIGINT | N | FK to silver_customer (current record at order date) |
| order_date | TIMESTAMP | N | Cleaned timestamp |
| selling_channel | STRING | Y | Standardized |
| region | STRING | Y | Standardized |
| load_date | DATE | N | Pipeline load date |
| updated_at | TIMESTAMP | N | Update timestamp |

Partition: load_date
ZORDER: order_id, customer_sk, order_date

##### retails_demo.silver_order_line
| Column | Databricks Type | Nullable | Notes |
|---|---|---|---|
| order_line_id | BIGINT | N | Business line key |
| order_id | BIGINT | N | FK to silver_order_header |
| product_sk | BIGINT | N | FK to silver_product |
| quantity | INT | N | Must be > 0 |
| selling_price | DECIMAL(12,2) | N | Must be >= 0 |
| load_date | DATE | N | Pipeline load date |
| updated_at | TIMESTAMP | N | Update timestamp |

Partition: load_date
ZORDER: order_id, product_sk

##### retails_demo.silver_dq_results
| Column | Databricks Type | Nullable | Notes |
|---|---|---|---|
| dq_id | BIGINT | N | Surrogate key |
| table_name | STRING | N | Checked table |
| column_name | STRING | Y | Checked column |
| check_type | STRING | N | NULL_CHECK, FK_CHECK, RANGE_CHECK, FORMAT_CHECK |
| check_status | STRING | N | PASS/FAIL |
| failed_count | BIGINT | N | Failed rows |
| failed_pct | DECIMAL(8,4) | N | Failed percentage |
| check_date | DATE | N | Check date |
| batch_id | STRING | N | Batch identifier |
| created_at | TIMESTAMP | N | Record timestamp |

Partition: check_date

#### Silver ER Diagram

```mermaid
erDiagram
    silver_customer {
        bigint customer_sk
        int customer_nk
        string name
        string surname
        string phone
        string email
        string address
        string country
        int age
        string gender
        timestamp effective_from
        timestamp effective_to
        boolean is_current
        string row_hash
        string dq_flag
        date load_date
        timestamp updated_at
    }
    silver_product {
        bigint product_sk
        int product_nk
        string product_name
        string product_category
        string product_supplier
        decimal selling_price
        decimal list_price
        timestamp effective_from
        timestamp effective_to
        boolean is_current
        string row_hash
        string dq_flag
        date load_date
        timestamp updated_at
    }
    silver_order_header {
        bigint order_id
        bigint customer_sk
        timestamp order_date
        string selling_channel
        string region
        date load_date
        timestamp updated_at
    }
    silver_order_line {
        bigint order_line_id
        bigint order_id
        bigint product_sk
        int quantity
        decimal selling_price
        date load_date
        timestamp updated_at
    }
    silver_dq_results {
        bigint dq_id
        string table_name
        string column_name
        string check_type
        string check_status
        bigint failed_count
        decimal failed_pct
        date check_date
        string batch_id
        timestamp created_at
    }

    silver_customer ||--o{ silver_order_header : customer_sk
    silver_order_header ||--o{ silver_order_line : order_id
    silver_product ||--o{ silver_order_line : product_sk
```

### 3.3 Gold Layer (Dimensional Model)

Purpose: business-ready star schema for BI and analytics focused on transaction count, sell volume, and revenue.

Tables:
- retails_demo.gold_fact_sales
- retails_demo.gold_dim_customer
- retails_demo.gold_dim_product
- retails_demo.gold_dim_date
- retails_demo.gold_dim_channel
- retails_demo.gold_dim_geography

#### Table Specifications

##### retails_demo.gold_fact_sales
| Column | Databricks Type | Nullable | Notes |
|---|---|---|---|
| sales_sk | BIGINT | N | Surrogate key |
| order_id | BIGINT | N | Degenerate dimension |
| order_line_id | BIGINT | N | Degenerate dimension |
| customer_sk | BIGINT | N | FK to gold_dim_customer |
| product_sk | BIGINT | N | FK to gold_dim_product |
| date_sk | INT | N | FK to gold_dim_date |
| channel_sk | INT | N | FK to gold_dim_channel |
| geography_sk | INT | N | FK to gold_dim_geography |
| quantity | INT | N | Sell volume |
| selling_price | DECIMAL(12,2) | N | Transaction price |
| list_price | DECIMAL(12,2) | Y | List price |
| discount_amount | DECIMAL(12,2) | Y | list_price - selling_price |
| line_total | DECIMAL(16,2) | N | quantity * selling_price |
| order_year | INT | N | Partition key |
| order_month | INT | N | Partition key |

Partition: order_year, order_month
ZORDER: date_sk, product_sk, customer_sk

##### retails_demo.gold_dim_customer
| Column | Databricks Type | Nullable | Notes |
|---|---|---|---|
| customer_sk | BIGINT | N | Surrogate key |
| customer_nk | INT | N | Natural key |
| full_name | STRING | Y | Name + surname |
| email | STRING | Y | PII |
| phone | STRING | Y | PII |
| address | STRING | Y | PII |
| country | STRING | Y | Geography hierarchy |
| region | STRING | Y | Geography hierarchy |
| continent | STRING | Y | Geography hierarchy |
| age | INT | Y | Attribute |
| age_group | STRING | Y | Derived grouping |
| gender | STRING | Y | Attribute |
| is_current | BOOLEAN | N | Latest dimension snapshot |

##### retails_demo.gold_dim_product
| Column | Databricks Type | Nullable | Notes |
|---|---|---|---|
| product_sk | BIGINT | N | Surrogate key |
| product_nk | INT | N | Natural key |
| product_name | STRING | Y | Product name |
| product_sub_category | STRING | Y | Product hierarchy |
| product_category | STRING | Y | Product hierarchy |
| product_supplier | STRING | Y | Supplier |
| list_price | DECIMAL(12,2) | Y | Current list price |
| price_tier | STRING | Y | Budget/Mid/Premium |
| is_current | BOOLEAN | N | Latest dimension snapshot |

##### retails_demo.gold_dim_date
| Column | Databricks Type | Nullable | Notes |
|---|---|---|---|
| date_sk | INT | N | Surrogate date key (YYYYMMDD) |
| full_date | DATE | N | Calendar date |
| day | INT | N | Day of month |
| day_name | STRING | N | Day label |
| week | INT | N | Week of year |
| month | INT | N | Month number |
| month_name | STRING | N | Month label |
| quarter | INT | N | Quarter number |
| year | INT | N | Calendar year |
| is_weekend | BOOLEAN | N | Weekend flag |

##### retails_demo.gold_dim_channel
| Column | Databricks Type | Nullable | Notes |
|---|---|---|---|
| channel_sk | INT | N | Surrogate key |
| channel_name | STRING | N | Online/In-Store |
| channel_type | STRING | Y | Digital/Physical |

##### retails_demo.gold_dim_geography
| Column | Databricks Type | Nullable | Notes |
|---|---|---|---|
| geography_sk | INT | N | Surrogate key |
| region | STRING | Y | Region |
| country | STRING | Y | Country |
| continent | STRING | Y | Continent |

#### Gold ER Diagram

```mermaid
erDiagram
    gold_fact_sales {
        bigint sales_sk
        bigint order_id
        bigint order_line_id
        bigint customer_sk
        bigint product_sk
        int date_sk
        int channel_sk
        int geography_sk
        int quantity
        decimal selling_price
        decimal list_price
        decimal discount_amount
        decimal line_total
        int order_year
        int order_month
    }
    gold_dim_customer {
        bigint customer_sk
        int customer_nk
        string full_name
        string email
        string phone
        string address
        string country
        string region
        string continent
        int age
        string age_group
        string gender
        boolean is_current
    }
    gold_dim_product {
        bigint product_sk
        int product_nk
        string product_name
        string product_sub_category
        string product_category
        string product_supplier
        decimal list_price
        string price_tier
        boolean is_current
    }
    gold_dim_date {
        int date_sk
        date full_date
        int day
        string day_name
        int week
        int month
        string month_name
        int quarter
        int year
        boolean is_weekend
    }
    gold_dim_channel {
        int channel_sk
        string channel_name
        string channel_type
    }
    gold_dim_geography {
        int geography_sk
        string region
        string country
        string continent
    }

    gold_fact_sales }o--|| gold_dim_customer : customer_sk
    gold_fact_sales }o--|| gold_dim_product : product_sk
    gold_fact_sales }o--|| gold_dim_date : date_sk
    gold_fact_sales }o--|| gold_dim_channel : channel_sk
    gold_fact_sales }o--|| gold_dim_geography : geography_sk
```

## 4. Databricks DDL Skeleton

```sql
CREATE SCHEMA IF NOT EXISTS retails_demo;

-- Example Bronze table
CREATE TABLE IF NOT EXISTS retails_demo.bronze_customer (
  name STRING,
  surname STRING,
  phone STRING,
  email STRING,
  address STRING,
  country STRING,
  age INT,
  gender STRING,
  load_date DATE,
  source_file STRING,
  batch_id STRING,
  ingested_at TIMESTAMP
)
USING DELTA
PARTITIONED BY (load_date);

-- Example Silver SCD2 table
CREATE TABLE IF NOT EXISTS retails_demo.silver_customer (
  customer_sk BIGINT,
  customer_nk INT,
  name STRING,
  surname STRING,
  phone STRING,
  email STRING,
  address STRING,
  country STRING,
  age INT,
  gender STRING,
  effective_from TIMESTAMP,
  effective_to TIMESTAMP,
  is_current BOOLEAN,
  row_hash STRING,
  dq_flag STRING,
  load_date DATE,
  updated_at TIMESTAMP
)
USING DELTA
PARTITIONED BY (load_date);

ALTER TABLE retails_demo.silver_order_line
ADD CONSTRAINT chk_quantity_positive CHECK (quantity > 0);

ALTER TABLE retails_demo.silver_order_line
ADD CONSTRAINT chk_selling_price_non_negative CHECK (selling_price >= 0);

-- Example Gold fact table
CREATE TABLE IF NOT EXISTS retails_demo.gold_fact_sales (
  sales_sk BIGINT,
  order_id BIGINT,
  order_line_id BIGINT,
  customer_sk BIGINT,
  product_sk BIGINT,
  date_sk INT,
  channel_sk INT,
  geography_sk INT,
  quantity INT,
  selling_price DECIMAL(12,2),
  list_price DECIMAL(12,2),
  discount_amount DECIMAL(12,2),
  line_total DECIMAL(16,2),
  order_year INT,
  order_month INT
)
USING DELTA
PARTITIONED BY (order_year, order_month);
```

## 5. Operational Notes

- Daily ingestion: write to Bronze, then archive source files by processing date.
- Silver SCD2 loads: use MERGE INTO with hash-based change detection.
- Gold refresh: incremental upsert by order_date/load_date window.
- PII handling: apply Unity Catalog permissions, column masking, and restricted access for customer PII columns.

Generated on 2026-03-13
