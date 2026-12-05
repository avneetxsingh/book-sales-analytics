WITH yearly_sales AS (
    SELECT sales_year, SUM(volume_sold) AS total_volume,
        SUM(sales_value) AS total_revenue
    FROM {{ ref('fact_Sales') }}
    GROUP BY sales_year
), previous_year AS (
    SELECT *, LAG(total_revenue) OVER (ORDER BY sales_year) AS previous_year_revenue
    FROM yearly_sales
)
SELECT *, ROUND((total_revenue - previous_year_revenue) /
    NULLIF(previous_year_revenue, 0) * 100, 2) AS yoy_growth_pct
FROM previous_year
