SELECT
    isbn,
    {{ clean_text('gb_title') }} AS gb_title,
    {{ clean_text('gb_author') }} AS gb_author,
    {{ clean_text('gb_desc') }} AS gb_desc,
    TRY_TO_NUMBER(TO_VARCHAR(gb_pages)) AS gb_pages,
    gb_genre

FROM {{ ref('All_years_data') }}

WHERE isbn IS NOT NULL

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY isbn
    ORDER BY
        CASE WHEN gb_genre IS NULL THEN 1 ELSE 0 END,
        source_year DESC,
        position
) = 1