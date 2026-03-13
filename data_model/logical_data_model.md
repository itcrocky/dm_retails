# Logical Data Model – Retail Data Platform (Medallion Architecture)

---

## 1. Introduction

This document describes the logical data model for a retail data platform built on the **Medallion Architecture** (Bronze → Silver → Gold). The source data originates from a retail organisation and consists of four datasets:

| Dataset | Description |
|---|---|
| `customer.csv` | Customer demographics and contact information (1,000 records) |
| `product.csv` | Product catalogue with category, supplier, and pricing (300 records) |
| `order_header.csv` | Order-level records with channel, region, and timestamp (10,000 records) |
| `order_line.csv` | Line-level order details with product, quantity, and price (~30,000 records) |

The data platform is designed to support analytical and reporting use cases, with a focus on sales transactions, revenue metrics, and customer/product analysis.

**Key PII Notice:** `customer.csv` contains personally identifiable information (PII) — name, surname, phone, email, and address. These fields must be handled in compliance with applicable data privacy regulations (e.g. GDPR, CCPA).

---

## 2. Data Model Design Principles

### Bronze Layer
- Mirrors the **exact schema** of source files with no transformations.
- Adds ingestion metadata: `load_date`, `source_file`, `batch_id`.
- Source files arrive **daily** via a nightly batch job.
- After successful load, source files are **archived** (moved to archive location with load date partition).
- Data is **append-only**; no updates or deletes.

### Silver Layer
- Applies **data deduplication**, **data cleaning**, and **data standardisation** rules (e.g. country code normalisation, email format validation).
- Tracks historical changes using **SCD Type 2** (surrogate key, `effective_from`, `effective_to`, `is_current`).
- Runs **data quality checks** and stores results in a dedicated DQ results table.
- Referential integrity is enforced at this layer.

### Gold Layer
- Implements a **dimensional model** (star schema) optimised for analytics.
- Key metrics focus on: **number of transactions**, **sell volume (quantity)**, and **revenue (amount)**.
- Dimensions include **hierarchies** to support slice-and-dice, drill-up, and drill-down operations:
  - Date: Year → Quarter → Month → Week → Day
  - Geography: Continent → Country → Region
  - Product: Category → Sub-Category → Product
  - Customer: Age Group → Gender → Customer

---

## 3. Data Model for Each Layer

### 3.1 Bronze Layer

The Bronze layer stores raw ingested data exactly as received from the source, with additional load metadata columns.

#### bronze_customer
| Column | Type | Notes |
|---|---|---|
| name | STRING | As-is from source |
| surname | STRING | As-is from source |
| phone | STRING | As-is from source |
| email | STRING | As-is from source (may contain invalid formats) |
| address | STRING | As-is from source |
| country | STRING | As-is from source (may contain USA/US/U.S.) |
| age | INTEGER | As-is from source |
| gender | STRING | As-is from source |
| load_date | DATE | Ingestion date |
| source_file | STRING | Source filename |
| batch_id | STRING | Batch job identifier |

#### bronze_product
| Column | Type | Notes |
|---|---|---|
| product_id | INTEGER | As-is from source |
| product_name | STRING | As-is from source |
| product_category | STRING | As-is from source |
| product_supplier | STRING | As-is from source |
| selling_price | STRING | As-is (may contain 'N/A') |
| list_price | FLOAT | As-is from source |
| load_date | DATE | Ingestion date |
| source_file | STRING | Source filename |
| batch_id | STRING | Batch job identifier |

#### bronze_order_header
| Column | Type | Notes |
|---|---|---|
| order_id | INTEGER | As-is from source |
| customer_id | INTEGER | As-is from source |
| order_date | TIMESTAMP | As-is from source |
| selling_channel | STRING | As-is from source |
| region | STRING | As-is from source |
| load_date | DATE | Ingestion date |
| source_file | STRING | Source filename |
| batch_id | STRING | Batch job identifier |

#### bronze_order_line
| Column | Type | Notes |
|---|---|---|
| order_id | INTEGER | As-is from source |
| order_line_id | INTEGER | As-is from source |
| product_id | INTEGER | As-is from source |
| quantity | INTEGER | As-is from source |
| selling_price | FLOAT | As-is from source |
| load_date | DATE | Ingestion date |
| source_file | STRING | Source filename |
| batch_id | STRING | Batch job identifier |

#### Bronze Layer ER Diagram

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
    }
    bronze_product {
        int product_id
        string product_name
        string product_category
        string product_supplier
        string selling_price
        float list_price
        date load_date
        string source_file
        string batch_id
    }
    bronze_order_header {
        int order_id
        int customer_id
        timestamp order_date
        string selling_channel
        string region
        date load_date
        string source_file
        string batch_id
    }
    bronze_order_line {
        int order_id
        int order_line_id
        int product_id
        int quantity
        float selling_price
        date load_date
        string source_file
        string batch_id
    }

    bronze_order_header ||--o{ bronze_order_line : "order_id"
    bronze_order_header }o--|| bronze_customer : "customer_id"
    bronze_order_line }o--|| bronze_product : "product_id"
```

---

### 3.2 Silver Layer

The Silver layer applies cleansing, standardisation, deduplication, and SCD Type 2 change tracking.

#### silver_customer
| Column | Type | Notes |
|---|---|---|
| customer_sk | INTEGER | Surrogate key (PK) |
| customer_nk | INTEGER | Natural key from source |
| name | STRING | Cleaned |
| surname | STRING | Cleaned |
| phone | STRING | Standardised format |
| email | STRING | Validated, cleaned |
| address | STRING | Cleaned |
| country | STRING | Standardised (e.g. US→United States) |
| age | INTEGER | Validated |
| gender | STRING | Standardised |
| effective_from | DATE | SCD Type 2 start date |
| effective_to | DATE | SCD Type 2 end date (NULL if current) |
| is_current | BOOLEAN | True if active record |
| dq_flag | STRING | Data quality flag (PASS/WARN/FAIL) |
| load_date | DATE | Load date |

#### silver_product
| Column | Type | Notes |
|---|---|---|
| product_sk | INTEGER | Surrogate key (PK) |
| product_nk | INTEGER | Natural key from source |
| product_name | STRING | Standardised (title case) |
| product_category | STRING | Standardised |
| product_supplier | STRING | Standardised |
| selling_price | FLOAT | Cleaned (NULL if N/A) |
| list_price | FLOAT | Validated |
| effective_from | DATE | SCD Type 2 start date |
| effective_to | DATE | SCD Type 2 end date (NULL if current) |
| is_current | BOOLEAN | True if active record |
| dq_flag | STRING | Data quality flag |
| load_date | DATE | Load date |

#### silver_order_header
| Column | Type | Notes |
|---|---|---|
| order_id | INTEGER | Natural key (PK) |
| customer_sk | INTEGER | FK to silver_customer |
| order_date | TIMESTAMP | Validated |
| selling_channel | STRING | Standardised |
| region | STRING | Standardised |
| load_date | DATE | Load date |

#### silver_order_line
| Column | Type | Notes |
|---|---|---|
| order_line_id | INTEGER | Natural key (PK) |
| order_id | INTEGER | FK to silver_order_header |
| product_sk | INTEGER | FK to silver_product |
| quantity | INTEGER | Validated (> 0) |
| selling_price | FLOAT | Validated |
| load_date | DATE | Load date |

#### silver_dq_results
| Column | Type | Notes |
|---|---|---|
| dq_id | INTEGER | PK |
| table_name | STRING | Table checked |
| column_name | STRING | Column checked |
| check_type | STRING | e.g. NULL_CHECK, FORMAT_CHECK, RANGE_CHECK |
| failed_count | INTEGER | Number of failing records |
| failed_pct | FLOAT | Percentage of failing records |
| check_date | DATE | Date of check run |
| batch_id | STRING | Batch job identifier |

#### Silver Layer ER Diagram

```mermaid
erDiagram
    silver_customer {
        int customer_sk PK
        int customer_nk
        string name
        string surname
        string phone
        string email
        string address
        string country
        int age
        string gender
        date effective_from
        date effective_to
        boolean is_current
        string dq_flag
        date load_date
    }
    silver_product {
        int product_sk PK
        int product_nk
        string product_name
        string product_category
        string product_supplier
        float selling_price
        float list_price
        date effective_from
        date effective_to
        boolean is_current
        string dq_flag
        date load_date
    }
    silver_order_header {
        int order_id PK
        int customer_sk FK
        timestamp order_date
        string selling_channel
        string region
        date load_date
    }
    silver_order_line {
        int order_line_id PK
        int order_id FK
        int product_sk FK
        int quantity
        float selling_price
        date load_date
    }
    silver_dq_results {
        int dq_id PK
        string table_name
        string column_name
        string check_type
        int failed_count
        float failed_pct
        date check_date
        string batch_id
    }

    silver_order_header ||--o{ silver_order_line : "order_id"
    silver_customer ||--o{ silver_order_header : "customer_sk"
    silver_product ||--o{ silver_order_line : "product_sk"
```

---

### 3.3 Gold Layer

The Gold layer implements a star schema dimensional model for analytics and reporting.

#### fact_sales
| Column | Type | Notes |
|---|---|---|
| sales_sk | INTEGER | Surrogate key (PK) |
| order_id | INTEGER | Degenerate dimension |
| order_line_id | INTEGER | Degenerate dimension |
| customer_sk | INTEGER | FK to dim_customer |
| product_sk | INTEGER | FK to dim_product |
| date_sk | INTEGER | FK to dim_date |
| channel_sk | INTEGER | FK to dim_channel |
| geography_sk | INTEGER | FK to dim_geography |
| quantity | INTEGER | Sell volume metric |
| selling_price | FLOAT | Actual selling price |
| list_price | FLOAT | List price |
| discount_amount | FLOAT | list_price - selling_price |
| line_total | FLOAT | quantity × selling_price |

#### dim_customer
| Column | Type | Hierarchy Level |
|---|---|---|
| customer_sk | INTEGER | PK |
| customer_nk | INTEGER | Natural key |
| full_name | STRING | — |
| email | STRING | — |
| phone | STRING | — |
| address | STRING | — |
| country | STRING | Hierarchy L3 |
| region | STRING | Hierarchy L2 |
| continent | STRING | Hierarchy L1 |
| age | INTEGER | — |
| age_group | STRING | e.g. 18–25, 26–35 |
| gender | STRING | — |

#### dim_product
| Column | Type | Hierarchy Level |
|---|---|---|
| product_sk | INTEGER | PK |
| product_nk | INTEGER | Natural key |
| product_name | STRING | Hierarchy L3 |
| product_sub_category | STRING | Hierarchy L2 |
| product_category | STRING | Hierarchy L1 |
| product_supplier | STRING | — |
| list_price | FLOAT | — |
| price_tier | STRING | e.g. Budget / Mid / Premium |

#### dim_date
| Column | Type | Hierarchy Level |
|---|---|---|
| date_sk | INTEGER | PK |
| full_date | DATE | Hierarchy L5 |
| day | INTEGER | Hierarchy L5 |
| day_name | STRING | — |
| week | INTEGER | Hierarchy L4 |
| month | INTEGER | Hierarchy L3 |
| month_name | STRING | — |
| quarter | INTEGER | Hierarchy L2 |
| year | INTEGER | Hierarchy L1 |
| is_weekend | BOOLEAN | — |

#### dim_channel
| Column | Type | Notes |
|---|---|---|
| channel_sk | INTEGER | PK |
| channel_name | STRING | e.g. Online, In-Store |
| channel_type | STRING | e.g. Digital, Physical |

#### dim_geography
| Column | Type | Hierarchy Level |
|---|---|---|
| geography_sk | INTEGER | PK |
| region | STRING | Hierarchy L3 |
| country | STRING | Hierarchy L2 |
| continent | STRING | Hierarchy L1 |

#### Gold Layer ER Diagram

```mermaid
erDiagram
    fact_sales {
        int sales_sk PK
        int order_id
        int order_line_id
        int customer_sk FK
        int product_sk FK
        int date_sk FK
        int channel_sk FK
        int geography_sk FK
        int quantity
        float selling_price
        float list_price
        float discount_amount
        float line_total
    }
    dim_customer {
        int customer_sk PK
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
    }
    dim_product {
        int product_sk PK
        int product_nk
        string product_name
        string product_sub_category
        string product_category
        string product_supplier
        float list_price
        string price_tier
    }
    dim_date {
        int date_sk PK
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
    dim_channel {
        int channel_sk PK
        string channel_name
        string channel_type
    }
    dim_geography {
        int geography_sk PK
        string region
        string country
        string continent
    }

    fact_sales }o--|| dim_customer : "customer_sk"
    fact_sales }o--|| dim_product : "product_sk"
    fact_sales }o--|| dim_date : "date_sk"
    fact_sales }o--|| dim_channel : "channel_sk"
    fact_sales }o--|| dim_geography : "geography_sk"
```

---

*Generated: 13 March 2026*
