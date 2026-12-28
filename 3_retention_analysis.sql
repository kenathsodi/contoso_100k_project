DROP TABLE IF EXISTS customer_status_list;

CREATE TEMP TABLE customer_status_list AS
WITH customer_last_purchase AS (
	SELECT
		customerkey ,
		cleaned_name,
		orderdate,
		row_number() OVER (PARTITION BY customerkey ORDER BY orderdate DESC) AS rn,
		first_purchase_date,
		cohort_year
	FROM cohort_analysis
)
SELECT 
	c.customerkey,
	c.cleaned_name,
	c.first_purchase_date,
	c.orderdate AS last_customer_purchase,
	CASE
		WHEN c.orderdate < (SELECT MAX(orderdate) FROM sales)::date - INTERVAL '6 months' THEN 'Churned'
		WHEN c.orderdate >= (SELECT MAX(orderdate) FROM sales)::date - INTERVAL '6 months' AND  c.orderdate = c.first_purchase_date THEN 'Churned'
		ELSE 'Active'
	END AS customer_status,
	cohort_year
FROM customer_last_purchase c
WHERE c.rn = 1;

SELECT
	cohort_year,
	customer_status,
	COUNT(customerkey) AS num_customers,
	ROUND(COUNT(customerkey) / SUM(COUNT(customerkey)) OVER (PARTITION BY cohort_year), 2) AS status_percentage
FROM customer_status_list
GROUP BY cohort_year, customer_status
ORDER BY cohort_year DESC;

SELECT
	customer_status,
	COUNT(customerkey),
	ROUND(COUNT(customerkey) / SUM(COUNT(customerkey)) OVER(), 2) AS status_percentage
FROM customer_status_list
GROUP BY customer_status;