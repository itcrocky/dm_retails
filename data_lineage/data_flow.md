# Data Flow and Lineage (Databricks)

## 1. Scope

This document shows end-to-end data flow from source CSV files to Bronze, Silver, and Gold layers.
It includes lineage down to temporary view level and identifies the Python program and SQL file used between each step.

- Schema: retails_demo
- Runtime: Databricks (Spark SQL + Python)

## 2. Pipeline Assets

### 2.1 Python Programs

#### Bronze to Silver
- script/data_pipline/05_data_cleaning_pipeline.py
- script/data_pipline/10_silver_customer.py
- script/data_pipline/20_silver_product.py
- script/data_pipline/30_silver_order_header.py
- script/data_pipline/40_silver_order_line.py
- script/data_pipline/90_data_quality_check.py

#### Silver to Gold
- script/data_pipline/50_gold_dim_customer.py
- script/data_pipline/60_gold_dim_product.py
- script/data_pipline/70_gold_dim_date.py
- script/data_pipline/80_gold_dim_channel.py
- script/data_pipline/85_gold_dim_geography.py
- script/data_pipline/95_gold_fact_sales.py

### 2.2 SQL Files

#### Bronze to Silver
- script/sql/bronze_to_silver_cleaning.sql
- script/sql/bronze_to_silver_silver_customer.sql
- script/sql/bronze_to_silver_silver_product.sql
- script/sql/bronze_to_silver_silver_order_header.sql
- script/sql/bronze_to_silver_silver_order_line.sql
- script/sql/bronze_to_silver_data_quality.sql

#### Silver to Gold
- script/sql/silver_to_gold_gold_dim_customer.sql
- script/sql/silver_to_gold_gold_dim_product.sql
- script/sql/silver_to_gold_gold_dim_date.sql
- script/sql/silver_to_gold_gold_dim_channel.sql
- script/sql/silver_to_gold_gold_dim_geography.sql
- script/sql/silver_to_gold_gold_fact_sales.sql

## 3. Data Flow Diagram (Tables and Views)

```mermaid
flowchart LR
  %% Sources
  subgraph SRC[Source Files]
    S1[data/customer.csv]
    S2[data/product.csv]
    S3[data/order_header.csv]
    S4[data/order_line.csv]
  end

  %% Bronze
  subgraph BRZ[Bronze Tables]
    B1[retails_demo.bronze_customer]
    B2[retails_demo.bronze_product]
    B3[retails_demo.bronze_order_header]
    B4[retails_demo.bronze_order_line]
  end

  %% Cleaning Views
  subgraph VW[Cleaning Temp Views]
    V1[vw_bronze_customer_cleaned]
    V2[vw_bronze_product_cleaned]
    V3[vw_bronze_order_header_cleaned]
    V4[vw_bronze_order_line_cleaned]
  end

  %% Silver
  subgraph SLV[Silver Tables]
    C1[retails_demo.silver_customer]
    C2[retails_demo.silver_product]
    C3[retails_demo.silver_order_header]
    C4[retails_demo.silver_order_line]
    C5[retails_demo.silver_dq_results]
  end

  %% Gold Dimensions
  subgraph GLDDIM[Gold Dimension Tables]
    G1[retails_demo.gold_dim_customer]
    G2[retails_demo.gold_dim_product]
    G3[retails_demo.gold_dim_date]
    G4[retails_demo.gold_dim_channel]
    G5[retails_demo.gold_dim_geography]
  end

  %% Gold Fact
  subgraph GLDFCT[Gold Fact]
    F1[retails_demo.gold_fact_sales]
  end

  %% Source -> Bronze
  S1 -->|ingest| B1
  S2 -->|ingest| B2
  S3 -->|ingest| B3
  S4 -->|ingest| B4

  %% Bronze -> Views
  B1 -->|05_data_cleaning_pipeline.py + bronze_to_silver_cleaning.sql| V1
  B2 -->|05_data_cleaning_pipeline.py + bronze_to_silver_cleaning.sql| V2
  B3 -->|05_data_cleaning_pipeline.py + bronze_to_silver_cleaning.sql| V3
  B4 -->|05_data_cleaning_pipeline.py + bronze_to_silver_cleaning.sql| V4

  %% Views -> Silver
  V1 -->|10_silver_customer.py + bronze_to_silver_silver_customer.sql| C1
  V2 -->|20_silver_product.py + bronze_to_silver_silver_product.sql| C2
  V3 -->|30_silver_order_header.py + bronze_to_silver_silver_order_header.sql| C3
  V4 -->|40_silver_order_line.py + bronze_to_silver_silver_order_line.sql| C4

  %% DQ
  C1 -->|90_data_quality_check.py + bronze_to_silver_data_quality.sql| C5
  C2 -->|90_data_quality_check.py + bronze_to_silver_data_quality.sql| C5
  C3 -->|90_data_quality_check.py + bronze_to_silver_data_quality.sql| C5
  C4 -->|90_data_quality_check.py + bronze_to_silver_data_quality.sql| C5

  %% Silver -> Gold Dims
  C1 -->|50_gold_dim_customer.py + silver_to_gold_gold_dim_customer.sql| G1
  C2 -->|60_gold_dim_product.py + silver_to_gold_gold_dim_product.sql| G2
  C3 -->|70_gold_dim_date.py + silver_to_gold_gold_dim_date.sql| G3
  C3 -->|80_gold_dim_channel.py + silver_to_gold_gold_dim_channel.sql| G4
  C3 -->|85_gold_dim_geography.py + silver_to_gold_gold_dim_geography.sql| G5
  G1 -->|85_gold_dim_geography.py + silver_to_gold_gold_dim_geography.sql| G5

  %% Gold Fact
  C3 -->|95_gold_fact_sales.py + silver_to_gold_gold_fact_sales.sql| F1
  C4 -->|95_gold_fact_sales.py + silver_to_gold_gold_fact_sales.sql| F1
  G1 -->|95_gold_fact_sales.py + silver_to_gold_gold_fact_sales.sql| F1
  G2 -->|95_gold_fact_sales.py + silver_to_gold_gold_fact_sales.sql| F1
  G3 -->|95_gold_fact_sales.py + silver_to_gold_gold_fact_sales.sql| F1
  G4 -->|95_gold_fact_sales.py + silver_to_gold_gold_fact_sales.sql| F1
  G5 -->|95_gold_fact_sales.py + silver_to_gold_gold_fact_sales.sql| F1
```

## 4. Step-by-Step Lineage Mapping

### 4.1 Bronze to Silver Cleaning Layer

1. Program: script/data_pipline/05_data_cleaning_pipeline.py
2. SQL: script/sql/bronze_to_silver_cleaning.sql
3. Reads:
   - retails_demo.bronze_customer
   - retails_demo.bronze_product
   - retails_demo.bronze_order_header
   - retails_demo.bronze_order_line
4. Creates temp views:
   - vw_bronze_customer_cleaned
   - vw_bronze_product_cleaned
   - vw_bronze_order_header_cleaned
   - vw_bronze_order_line_cleaned

### 4.2 Bronze to Silver Target Loads

1. silver_customer
   - Program: script/data_pipline/10_silver_customer.py
   - SQL: script/sql/bronze_to_silver_silver_customer.sql
   - Read object: vw_bronze_customer_cleaned
   - Write object: retails_demo.silver_customer

2. silver_product
   - Program: script/data_pipline/20_silver_product.py
   - SQL: script/sql/bronze_to_silver_silver_product.sql
   - Read object: vw_bronze_product_cleaned
   - Write object: retails_demo.silver_product

3. silver_order_header
   - Program: script/data_pipline/30_silver_order_header.py
   - SQL: script/sql/bronze_to_silver_silver_order_header.sql
   - Read objects: vw_bronze_order_header_cleaned, retails_demo.silver_customer
   - Write object: retails_demo.silver_order_header

4. silver_order_line
   - Program: script/data_pipline/40_silver_order_line.py
   - SQL: script/sql/bronze_to_silver_silver_order_line.sql
   - Read objects: vw_bronze_order_line_cleaned, retails_demo.silver_order_header, retails_demo.silver_product
   - Write object: retails_demo.silver_order_line

5. silver_dq_results
   - Program: script/data_pipline/90_data_quality_check.py
   - SQL: script/sql/bronze_to_silver_data_quality.sql
   - Read objects: retails_demo.silver_customer, retails_demo.silver_product, retails_demo.silver_order_header, retails_demo.silver_order_line
   - Write object: retails_demo.silver_dq_results

### 4.3 Silver to Gold Loads

1. gold_dim_customer
   - Program: script/data_pipline/50_gold_dim_customer.py
   - SQL: script/sql/silver_to_gold_gold_dim_customer.sql
   - Read object: retails_demo.silver_customer
   - Write object: retails_demo.gold_dim_customer

2. gold_dim_product
   - Program: script/data_pipline/60_gold_dim_product.py
   - SQL: script/sql/silver_to_gold_gold_dim_product.sql
   - Read object: retails_demo.silver_product
   - Write object: retails_demo.gold_dim_product

3. gold_dim_date
   - Program: script/data_pipline/70_gold_dim_date.py
   - SQL: script/sql/silver_to_gold_gold_dim_date.sql
   - Read object: retails_demo.silver_order_header
   - Write object: retails_demo.gold_dim_date

4. gold_dim_channel
   - Program: script/data_pipline/80_gold_dim_channel.py
   - SQL: script/sql/silver_to_gold_gold_dim_channel.sql
   - Read object: retails_demo.silver_order_header
   - Write object: retails_demo.gold_dim_channel

5. gold_dim_geography
   - Program: script/data_pipline/85_gold_dim_geography.py
   - SQL: script/sql/silver_to_gold_gold_dim_geography.sql
   - Read objects: retails_demo.silver_order_header, retails_demo.gold_dim_customer
   - Write object: retails_demo.gold_dim_geography

6. gold_fact_sales
   - Program: script/data_pipline/95_gold_fact_sales.py
   - SQL: script/sql/silver_to_gold_gold_fact_sales.sql
   - Read objects: retails_demo.silver_order_header, retails_demo.silver_order_line, retails_demo.gold_dim_customer, retails_demo.gold_dim_product, retails_demo.gold_dim_date, retails_demo.gold_dim_channel, retails_demo.gold_dim_geography
   - Write object: retails_demo.gold_fact_sales

## 5. Recommended Execution Order

1. 05_data_cleaning_pipeline.py
2. 10_silver_customer.py
3. 20_silver_product.py
4. 30_silver_order_header.py
5. 40_silver_order_line.py
6. 90_data_quality_check.py
7. 50_gold_dim_customer.py
8. 60_gold_dim_product.py
9. 70_gold_dim_date.py
10. 80_gold_dim_channel.py
11. 85_gold_dim_geography.py
12. 95_gold_fact_sales.py
