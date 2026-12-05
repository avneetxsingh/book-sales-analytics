with expected as (
    select column1 as source_year from values (2014),(2015),(2016),(2017),(2018),(2019),(2020),(2021),(2022),(2023)
), actual as (
    select source_year, count(*) as n from {{ ref('All_years_data') }} group by 1
)
select coalesce(e.source_year,a.source_year) as source_year, a.n
from expected e full outer join actual a on e.source_year=a.source_year
where e.source_year is null or coalesce(a.n,0) != 5000
