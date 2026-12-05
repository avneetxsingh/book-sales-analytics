WITH book_sales AS (
    SELECT f.sales_year, f.isbn, b.book_title,
        SUM(f.volume_sold) AS total_volume
    FROM {{ ref('fact_Sales') }} f
    JOIN {{ ref('dim_Books') }} b ON f.isbn = b.isbn
    GROUP BY f.sales_year, f.isbn, b.book_title
)
SELECT *, ROW_NUMBER() OVER (
    PARTITION BY sales_year ORDER BY total_volume DESC, isbn
) AS sales_rank
FROM book_sales
QUALIFY sales_rank <= {{ var('top_n_books', 10) }}
