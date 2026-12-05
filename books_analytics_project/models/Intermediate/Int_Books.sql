SELECT
    isbn,
    {{ clean_text('title') }} AS book_title,
    {{ clean_text('author') }} AS book_author,
    binding,
    {{ parse_date('publ_date') }} AS publish_date,
    product_class

FROM {{ ref('All_years_data') }}

WHERE author IS NOT NULL
  AND isbn IS NOT NULL

-- A book can chart in several years. Keep its latest ranked appearance.
{{ deduplicate('isbn', 'source_year DESC, position') }}
