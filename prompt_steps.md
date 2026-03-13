# 0
Create a set of data in csv format for a retails orginization with at least following tables in "data" folder:

customer.csv (with 1000 customer records with demographic columns: name, surename, phone, email, address, country, and more) --> include 10% of data with data quality issue like invaid email format, unstandard data like "USA", "US".
product.csv (with 300 product records with at product name, product cateogy, product supplier, selling price, list price and so on)
--> 5% of data with some data quality issues
order_header.csv (with 10,000 records, across 3 years data with joining key to order line, customer and product, timestamp, selling_channel, region)
order_line.csv (corespone to order_header.csv)

## respone
To generate realistic, large-scale CSV data with the required data quality issues, I recommend using a Python script. Would you like me to create a Python script in your workspace that will generate all four CSV files with the specified structure, record counts, and data quality issues? This approach ensures you get actual, usable data rather than placeholders. Let me know if you want the script, or if you want the raw CSVs directly (which may be too large to display here).

A Python script named generate_retail_data.py has been created in the script folder. This script will generate all four CSV files with the required structure, record counts, and data quality issues in the data folder.

To use it:

Make sure you have Python and the Faker library installed (pip install faker).
Run the script: python generate_retail_data.py
Let me know if you want installation or run instructions, or if you need any

## 0.1
yes please and put the script under "script" folder

# 1
Perform data profiling for the data and put the result in the summary in data_profling_summary.md and the details in data_profiling_details.md under "data_profiliing" folder.  
Details data profiling shall include at least: 
- columns level profiling showing the generate statisitc, number of null, % of null, top 25 records.
- Data integrity for the unique identifier found
- Data integrity for the joining key found between tables
- Outlier if any

Summary data profiliing to include the overview of the data description for each datasets and all datasets as a whole. 

# 1.1
Add generate discription to the summary. What are the data is about?

For details markdown, stcture it for each datasets
1. Total number of rows
2. Total number of columns
3. list uniqe identifier found
4. highlight high null % columns
5. Add top 20 valus for each columns
6. show max. and min. value for timestamp columns

# 1.2
Do you find any sentive data or PII within the dataset? 

## Respond: 
Yes, the dataset contains personally identifiable information (PII) and sensitive data, especially in customer.csv. This includes:

Name and surname
Phone number
Email address
Physical address
These fields are considered PII and should be handled according to data privacy and protection regulations (such as GDPR or CCPA) if used with real individuals. The other tables (product, order_header, order_line) do not contain direct PII.


# 2
I am going to design and implmenet a data platform with this set of data base on medallion architecture (Bronze, Silver and Gold layers). Considering following design principal: 
1. Bronze layer: 
- To state exact the same schema as data soruces
- Data arrive daily and have to archive after data is loaded for the night batch job

2. Silver layer: 
- Keep track data change using SCD Type 2.
- Apply data duplication, data cleaning and data standarization  rules. 
- Run data quality check for the defined matrix 

3. Gold layer: 
- Dimenional model for data analytic
- Foccus on number of transaction, sell volume and amount as key matrix
- Dimension with hierarchy for slic-and-dic data and drill up and down

Base on the above design principal, generate a logical data model markdown file with ER diagram in mermaind format in "data_model" folder. That should include: 
1. Introduction
2. Data Model Design principal 
3. Data Model for each layer
4. ER Diagram for each layer

## >Respond
The logical data model has been created at data_model/logical_data_model.md. Here's a summary of what's included:

Structure:

Introduction — describes all four source datasets and notes PII concerns
Design Principles — details Bronze/Silver/Gold rules (archiving, SCD Type 2, DQ checks, star schema)
Data Model per Layer — full table definitions with column names, types, and notes for all tables across all three layers
ER Diagrams (Mermaid) — one diagram per layer:
Bronze: 4 raw tables with source relationships
Silver: SCD Type 2 tables + a silver_dq_results table for quality check tracking
Gold: Star schema with fact_sales + 5 dimensions (dim_customer, dim_product, dim_date, dim_channel, dim_geography) — all with hierarchies for drill-up/down

## 2.1 
Put the ER Diagrams right after each layter (in section 3). not a sparate section.