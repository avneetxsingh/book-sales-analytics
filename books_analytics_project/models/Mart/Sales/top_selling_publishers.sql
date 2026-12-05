SELECT a.publisher_group, SUM(f.volume_sold) AS total_volume
FROM {{ ref('fact_Sales') }} f
JOIN {{ ref('dim_Authors') }} a ON f.author_id = a.author_id
WHERE a.publisher_group IS NOT NULL
GROUP BY a.publisher_group
ORDER BY total_volume DESC, a.publisher_group
LIMIT 10
