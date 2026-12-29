-- SQLite. Avval CSV faylni "raw_sales" nomli jadvalga import qiling.
DROP TABLE IF EXISTS clean_sales;

CREATE TABLE clean_sales AS
WITH t AS (  -- dublikat, bo'shliq, bo'sh qiymatlar
  SELECT DISTINCT
    TRIM(order_id) AS order_id,
    TRIM(order_date) AS d,
    LOWER(TRIM(customer_name)) AS name,
    CASE WHEN TRIM(email)    IN ('','N/A','-','null') THEN NULL ELSE LOWER(TRIM(email)) END AS email,
    CASE WHEN TRIM(phone)    IN ('','N/A','-','null') THEN NULL
         ELSE REPLACE(REPLACE(REPLACE(phone,' ',''),'-',''),'+','') END AS phone,
    CASE WHEN TRIM(city)     IN ('','N/A','-','null') THEN NULL ELSE TRIM(city) END AS city,
    LOWER(TRIM(product)) AS product,
    LOWER(TRIM(category)) AS category,
    CASE WHEN TRIM(quantity) IN ('','N/A','-','null') THEN NULL
         ELSE LOWER(TRIM(REPLACE(quantity,'dona',''))) END AS q,
    CASE WHEN TRIM(price_usd) IN ('','N/A','-','null') THEN NULL
         ELSE TRIM(REPLACE(REPLACE(price_usd,'$',''),'USD','')) END AS price,
    CASE WHEN TRIM(payment)  IN ('','N/A','-','null') THEN NULL ELSE LOWER(TRIM(payment)) END AS payment
  FROM raw_sales
),
n AS (  -- sonlar
  SELECT *, ABS(CAST(CASE q WHEN 'bir' THEN 1 WHEN 'ikki' THEN 2 WHEN 'uch' THEN 3 ELSE q END AS INTEGER)) AS qty
  FROM t
)
SELECT
  order_id,
  CASE
    WHEN d LIKE '____-__-__' THEN d
    WHEN d LIKE '__.__.____' OR d LIKE '__/__/____'
      THEN substr(d,7,4)||'-'||substr(d,4,2)||'-'||substr(d,1,2)
    WHEN d LIKE '__-___-____'
      THEN substr(d,8,4)||'-'||printf('%02d',(instr('JanFebMarAprMayJunJulAugSepOctNovDec',substr(d,4,3))+2)/3)||'-'||substr(d,1,2)
  END AS order_date,
  UPPER(substr(name,1,1)) || substr(name,2,instr(name,' ')-1)
    || UPPER(substr(name,instr(name,' ')+1,1)) || substr(name,instr(name,' ')+2) AS customer_name,
  CASE WHEN email LIKE '%_@_%.com' AND email NOT LIKE '%@%@%' THEN email END AS email,
  CASE WHEN length(phone)=9 THEN '+998'||phone
       WHEN length(phone)=12 AND phone LIKE '998%' THEN '+'||phone END AS phone,
  CASE
    WHEN city IN ('Тошкент','Tosh.') OR LOWER(city) IN ('toshkent','tashkent') THEN 'Toshkent'
    WHEN LOWER(city) IN ('samarqand','samarkand') THEN 'Samarqand'
    WHEN LOWER(city) IN ('buxoro','bukhara') THEN 'Buxoro'
    WHEN LOWER(city) IN ('andijon','andijan') THEN 'Andijon'
    WHEN LOWER(city) IN ('farg''ona','fargona','fergana') THEN 'Farg''ona'
    ELSE UPPER(substr(city,1,1))||LOWER(substr(city,2))
  END AS city,
  UPPER(substr(product,1,1))||substr(product,2) AS product,
  UPPER(substr(category,1,1))||substr(category,2) AS category,
  CASE WHEN qty <= 100 THEN qty END AS quantity,   -- outlier -> NULL
  CAST(price AS REAL) AS price_usd,
  UPPER(substr(payment,1,1))||substr(payment,2) AS payment
FROM n;
