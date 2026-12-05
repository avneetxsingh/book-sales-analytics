WITH sales_metadata AS (

    SELECT
        sales_year,
        position,
        author,
        publisher_group

    FROM {{ ref('All_years_data') }}

    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY sales_year, position
        ORDER BY source_year DESC
    ) = 1

)

SELECT
    s.sales_id,
    s.isbn,
    a.author_id,
    g.genre_id,
    s.sales_year,
    s.position,
    s.volume_sold,
    s.sales_value,
    s.recommended_retail_price,
    s.average_selling_price

FROM {{ ref('Int_Sales') }} s

LEFT JOIN sales_metadata m
    ON s.sales_year = m.sales_year
    AND s.position = m.position

LEFT JOIN {{ ref('dim_Books') }} b
    ON s.isbn = b.isbn

LEFT JOIN {{ ref('dim_Authors') }} a
    ON m.author = a.author_name
    AND EQUAL_NULL(m.publisher_group, a.publisher_group)

LEFT JOIN {{ ref('dim_Genres') }} g
    ON b.genre = g.genre