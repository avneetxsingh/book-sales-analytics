with f as (select coalesce(sum(sales_value),0) revenue from {{ ref('fact_Sales') }}),
m as (
select 'authors' as mart, coalesce(sum(total_revenue),0) revenue from {{ ref('revenue_by_authors') }}
union all select 'publishers', coalesce(sum(total_revenue),0) from {{ ref('revenues_by_publishers') }}
union all select 'genres', coalesce(sum(total_revenue),0) from {{ ref('sales_by_genre') }}
union all select 'yearly', coalesce(sum(total_revenue),0) from {{ ref('Yearly_Sales_Trends') }}
)
select m.mart,m.revenue as mart_revenue,f.revenue as fact_revenue from m cross join f where abs(m.revenue-f.revenue)>0.01
