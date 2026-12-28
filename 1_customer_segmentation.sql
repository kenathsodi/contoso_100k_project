WITH customer_ltv AS (
	SELECT
		ca.customerkey,
		ca.cleaned_name AS name,
		SUM(ca.total_revenue) AS total_ltv
	FROM cohort_analysis ca
	GROUP BY ca.customerkey, name
), customer_segments AS (
	SELECT
		PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY total_ltv) AS ltv_25th_percentile,
		PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY total_ltv) AS ltv_75th_percentile
	FROM customer_ltv
), segement_values AS(
	SELECT 
		cl.*,
		CASE
			WHEN cl.total_ltv < cs.ltv_25th_percentile THEN '1 - Low value'
			WHEN cl.total_ltv <= cs.ltv_75th_percentile THEN '2 - Mid value'
			WHEN cl.total_ltv > cs.ltv_75th_percentile THEN '3 - High value'
		END AS customer_segment
		
	FROM customer_ltv cl, customer_segments cs 
)
SELECT 
	customer_segment,
	SUM(total_ltv) AS total_ltv,
	COUNT(customerkey) AS number_customers,
	SUM(total_ltv) / COUNT(customerkey) AS avg_ltv
FROM 
	segement_values 
GROUP BY customer_segment
ORDER BY customer_segment DESC