# Bronze to Silver to Gold Pipeline (Databricks)

## Files

Python jobs in this folder:
- 05_data_cleaning_pipeline.py
- 10_silver_customer.py
- 20_silver_product.py
- 30_silver_order_header.py
- 40_silver_order_line.py
- 90_data_quality_check.py
- 50_gold_dim_customer.py
- 60_gold_dim_product.py
- 70_gold_dim_date.py
- 80_gold_dim_channel.py
- 85_gold_dim_geography.py
- 95_gold_fact_sales.py

SQL called by these jobs is under script/sql:
- bronze_to_silver_cleaning.sql
- bronze_to_silver_silver_customer.sql
- bronze_to_silver_silver_product.sql
- bronze_to_silver_silver_order_header.sql
- bronze_to_silver_silver_order_line.sql
- bronze_to_silver_data_quality.sql
- silver_to_gold_gold_dim_customer.sql
- silver_to_gold_gold_dim_product.sql
- silver_to_gold_gold_dim_date.sql
- silver_to_gold_gold_dim_channel.sql
- silver_to_gold_gold_dim_geography.sql
- silver_to_gold_gold_fact_sales.sql

## Run Order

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

## Databricks Job Parameters

Optional argument:
- --schema retails_demo

Example:
python script/data_pipline/10_silver_customer.py --schema retails_demo
