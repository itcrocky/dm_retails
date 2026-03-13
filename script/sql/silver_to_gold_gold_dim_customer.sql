-- Build gold_dim_customer from current silver_customer records

MERGE INTO ${schema}.gold_dim_customer AS t
USING (
  SELECT
    customer_sk,
    customer_nk,
    concat_ws(' ', coalesce(name, ''), coalesce(surname, '')) AS full_name,
    email,
    phone,
    address,
    country,
    region,
    CASE
      WHEN upper(country) IN ('UNITED STATES', 'CANADA', 'MEXICO') THEN 'North America'
      WHEN upper(country) IN ('BRAZIL', 'ARGENTINA', 'CHILE', 'PERU', 'COLOMBIA') THEN 'South America'
      WHEN upper(country) IN ('UNITED KINGDOM', 'FRANCE', 'GERMANY', 'ITALY', 'SPAIN', 'NETHERLANDS', 'SWEDEN', 'NORWAY', 'POLAND') THEN 'Europe'
      WHEN upper(country) IN ('CHINA', 'JAPAN', 'KOREA', 'INDIA', 'SINGAPORE', 'MALAYSIA', 'THAILAND', 'VIETNAM', 'INDONESIA') THEN 'Asia'
      WHEN upper(country) IN ('AUSTRALIA', 'NEW ZEALAND') THEN 'Oceania'
      WHEN upper(country) IN ('SOUTH AFRICA', 'NIGERIA', 'EGYPT', 'KENYA', 'MOROCCO') THEN 'Africa'
      ELSE 'Other'
    END AS continent,
    age,
    CASE
      WHEN age BETWEEN 18 AND 25 THEN '18-25'
      WHEN age BETWEEN 26 AND 35 THEN '26-35'
      WHEN age BETWEEN 36 AND 45 THEN '36-45'
      WHEN age BETWEEN 46 AND 55 THEN '46-55'
      WHEN age BETWEEN 56 AND 65 THEN '56-65'
      WHEN age > 65 THEN '66+'
      ELSE 'Unknown'
    END AS age_group,
    gender,
    is_current
  FROM ${schema}.silver_customer
  WHERE is_current = true
) AS s
ON t.customer_sk = s.customer_sk
WHEN MATCHED THEN UPDATE SET
  t.customer_nk = s.customer_nk,
  t.full_name = s.full_name,
  t.email = s.email,
  t.phone = s.phone,
  t.address = s.address,
  t.country = s.country,
  t.region = s.region,
  t.continent = s.continent,
  t.age = s.age,
  t.age_group = s.age_group,
  t.gender = s.gender,
  t.is_current = s.is_current
WHEN NOT MATCHED THEN INSERT (
  customer_sk,
  customer_nk,
  full_name,
  email,
  phone,
  address,
  country,
  region,
  continent,
  age,
  age_group,
  gender,
  is_current
) VALUES (
  s.customer_sk,
  s.customer_nk,
  s.full_name,
  s.email,
  s.phone,
  s.address,
  s.country,
  s.region,
  s.continent,
  s.age,
  s.age_group,
  s.gender,
  s.is_current
);
