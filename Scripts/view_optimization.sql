DROP VIEW cohort_analysis;

CREATE OR REPLACE VIEW cohort_analysis AS
WITH customer_revenue AS (
	SELECT
		s.customerkey,
		s.orderdate,
		count(s.orderkey) AS num_orders,
		sum(s.netprice * s.quantity::double PRECISION * s.exchangerate) AS total_revenue
	FROM
		sales s
	GROUP BY
		s.customerkey,
		s.orderdate
)
 SELECT
	cr.customerkey,
	cr.orderdate,
	cr.num_orders,
	cr.total_revenue,
	c.countryfull,
	c.age,
	concat(TRIM(BOTH FROM c.givenname), ' ', TRIM(BOTH FROM c.surname)) AS cleaned_name,
	min(cr.orderdate) OVER (
		PARTITION BY cr.customerkey
	) AS first_purchase_date,
	EXTRACT(YEAR FROM min(cr.orderdate) OVER (PARTITION BY cr.customerkey)) AS cohort_year
	
FROM customer_revenue cr
	JOIN customer c
		ON cr.customerkey = c.customerkey;