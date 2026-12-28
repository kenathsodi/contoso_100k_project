WITH sales_data AS (
	SELECT 
		s.customerkey,
		SUM(s.quantity * s.exchangerate * s.netprice) AS net_revenue
	FROM sales s 
	GROUP BY s.customerkey
)
SELECT
	AVG(sd.net_revenue) AS spending_customers_avg_net_revenue,
	AVG(coalesce(sd.net_revenue, 0)) AS all_customers_avg_net_revenue 
	

FROM customer c
LEFT JOIN sales_data sd
	ON c.customerkey = sd.customerkey

	