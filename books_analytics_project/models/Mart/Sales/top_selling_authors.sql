SELECT a.author_name, SUM(f.volume_sold) AS total_volume
FROM {{ ref('fact_Sales') }} f
JOIN {{ ref('dim_Authors') }} a ON f.author_id = a.author_id
GROUP BY a.author_name
ORDER BY total_volume DESC, a.author_name
LIMIT 10
