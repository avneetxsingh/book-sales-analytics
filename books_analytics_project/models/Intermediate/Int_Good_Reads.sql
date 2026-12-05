SELECT
    isbn,
    gr_title,
    gr_author,
    TRY_TO_DOUBLE(TO_VARCHAR(gr_rating)) AS gr_rating,
    TRY_TO_NUMBER(TO_VARCHAR(gr_pages)) AS gr_pages

FROM {{ ref('All_years_data') }}

WHERE isbn IS NOT NULL

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY isbn
    ORDER BY
        gr_rating DESC NULLS LAST,
        source_year DESC,
        position
) = 1