SELECT COALESCE(g.genre, 'Unknown') AS genre,
    SUM(f.volume_sold) AS total_volume,
    SUM(f.sales_value) AS total_revenue
FROM {{ ref('fact_Sales') }} f
LEFT JOIN {{ ref('dim_Genres') }} g ON f.genre_id = g.genre_id
GROUP BY 1
