select sales_year, sales_rank, count(*) as n from {{ ref('top_selling_books_by_year') }} group by 1,2 having count(*) > 1
