with s as (select count(*) n, coalesce(sum(sales_value),0) revenue, coalesce(sum(volume_sold),0) volume from {{ ref('Int_Sales') }}),
f as (select count(*) n, coalesce(sum(sales_value),0) revenue, coalesce(sum(volume_sold),0) volume from {{ ref('fact_Sales') }})
select s.n as source_count, f.n as fact_count, s.revenue as source_revenue, f.revenue as fact_revenue, s.volume as source_volume, f.volume as fact_volume
from s cross join f where s.n != f.n or abs(s.revenue-f.revenue)>0.01 or s.volume != f.volume
