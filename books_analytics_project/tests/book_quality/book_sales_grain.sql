select sales_year, position, count(*) as n from {{ ref('Int_Sales') }} group by 1,2 having count(*) > 1
