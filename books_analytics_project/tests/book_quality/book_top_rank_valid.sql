select * from {{ ref('top_selling_books_by_year') }} where sales_rank not between 1 and 10
