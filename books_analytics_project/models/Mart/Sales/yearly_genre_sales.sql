select
    f.sales_year,
    coalesce(g.genre, 'Unknown') as genre,
    sum(f.sales_value) as total_revenue
from {{ ref('fact_Sales') }} f
left join {{ ref('dim_Genres') }} g on f.genre_id = g.genre_id
group by f.sales_year, coalesce(g.genre, 'Unknown')
