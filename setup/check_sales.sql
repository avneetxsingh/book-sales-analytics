-- Use the database and base schema selected in your dbt profile.
SELECT sales_year, COUNT(*) AS ranked_sales
FROM fact_sales
GROUP BY sales_year
ORDER BY sales_year;

SELECT sales_year, total_revenue, total_volume, yoy_growth_pct
FROM yearly_sales_trends
ORDER BY sales_year;
