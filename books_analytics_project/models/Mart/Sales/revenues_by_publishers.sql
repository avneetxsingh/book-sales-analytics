SELECT COALESCE(a.publisher_group, 'Unknown') AS publisher_group,
    SUM(f.sales_value) AS total_revenue
FROM {{ ref('fact_Sales') }} f
LEFT JOIN {{ ref('dim_Authors') }} a ON f.author_id = a.author_id
GROUP BY 1
