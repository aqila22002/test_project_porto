ALTER TABLE dataset_ecomm
ALTER COLUMN "PurchaseDate"
TYPE DATE
USING "PurchaseDate"::DATE;

select * from dataset_ecomm ec limit 5 ;

SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'dataset_ecomm';

ALTER TABLE dataset_ecomm
RENAME COLUMN "ProductID" TO product_id;

ALTER TABLE dataset_ecomm
RENAME COLUMN "ProductName" TO product_name;

ALTER TABLE dataset_ecomm
RENAME COLUMN "Category" TO category;

ALTER TABLE dataset_ecomm
RENAME COLUMN "Price" TO price;

ALTER TABLE dataset_ecomm
RENAME COLUMN "QuantitySold" TO quantity_sold;

ALTER TABLE dataset_ecomm
RENAME COLUMN "Promotion" TO promotion;

ALTER TABLE dataset_ecomm
RENAME COLUMN "Discount" TO discount;

ALTER TABLE dataset_ecomm
RENAME COLUMN "Rating" TO rating;

ALTER TABLE dataset_ecomm
RENAME COLUMN "CustomerAge" TO customer_age;

ALTER TABLE dataset_ecomm
RENAME COLUMN "CustomerGender" TO customer_gender;

ALTER TABLE dataset_ecomm
RENAME COLUMN "CustomerLocation" TO customer_location;

ALTER TABLE dataset_ecomm
RENAME COLUMN "PurchaseDate" TO purchase_date;

-- Studi Kasus 1
--Nomor 1
select product_name,product_id ,concat(
	LEFT(product_name,3),
    '-',
    RIGHT(product_id::TEXT,2))
AS product_code
FROM dataset_ecomm;

-- Nomor 2
select 
	customer_location, 
	UPPER(customer_location) as upper_location 
from dataset_ecomm;

-- Nomor 3 
select 
	category, 
	replace(category, '&', 'and') as category_clean 
	from dataset_ecomm;

-- Studi Kasus 2
--Nomor 1
SELECT 
	price, 
	quantity_sold, 
	discount, 
	price*quantity_sold * (1-discount/100.0) 
	AS net_revenue 
	FROM dataset_ecomm; 

--Nomor 2
SELECT
    DATE_TRUNC('month', purchase_date) AS month,
    COUNT(*) AS total_transaction,
    SUM(
        (price * quantity_sold) * (1 - discount/100.0)
    ) AS total_net_revenue
FROM dataset_ecomm
GROUP BY DATE_TRUNC('month', purchase_date)
ORDER BY month;

--Nomor 3
SELECT
    DATE_TRUNC('month', purchase_date)::DATE AS month_date,
    EXTRACT(YEAR FROM purchase_date) AS year,
    EXTRACT(MONTH FROM purchase_date) AS month_num,
    COUNT(*) AS total_transaction,
    SUM(
        (price * quantity_sold) * (1 - discount/100.0)
    ) AS total_net_revenue
FROM dataset_ecomm
GROUP BY
    DATE_TRUNC('month', purchase_date),
    EXTRACT(YEAR FROM purchase_date),
    EXTRACT(MONTH FROM purchase_date)
ORDER BY month_date;

--studi kasus 3
--nomor 1
SELECT MAX(purchase_date)
FROM dataset_ecomm

SELECT *
FROM dataset_ecomm
WHERE purchase_date >= (
    SELECT MAX(purchase_date)
    FROM dataset_ecomm
) - INTERVAL '6 days';

--nomor 2
SELECT *
FROM dataset_ecomm
WHERE purchase_date >= current_date - INTERVAL '30 days';

--studi kasus 4
--nomor 1
WITH avg_revenue AS (
    SELECT AVG(
        (price * quantity_sold) *
        (1 - discount/100.0)
    ) AS avg_net_revenue
    FROM dataset_ecomm
)

SELECT *
FROM avg_revenue;

--nomor 2
SELECT
    *,
    (price * quantity_sold) * (1 - discount/100.0) AS net_revenue
FROM dataset_ecomm
WHERE
    (price * quantity_sold) * (1 - discount/100.0) > (
        SELECT avg_net_revenue
        FROM avg_revenue
    );

--studi kasus 5
--nomor 1
select 
	product_name,
	sum(quantity_sold) as total_sold,
	rank() over (
		order by sum(quantity_sold) desc
		) as ranking
from dataset_ecomm 
group by product_name
order by ranking
limit 10;

--nomor 2
with product_rank as(
	select
		category,
		product_name, 
		sum(quantity_sold) as total_sold,
		rank() over(
			partition by category
			order by sum(quantity_sold) desc 
			) as ranking
from dataset_ecomm
group by category, product_name
)
select *
from product_rank
where ranking <= 3
order by category, ranking;

















