{% for year in range(2014, 2024) %}

SELECT
    "ISBN" AS isbn,
    "Sales_Year" AS sales_year,
    "Position" AS position,
    "Title" AS title,
    -- Keep sales with missing author metadata in the author breakdown.
    COALESCE(NULLIF(TRIM("Author"), ''), 'Unknown') AS author,
    "Imprint" AS imprint,
    "Publisher_Group" AS publisher_group,
    "Volume" AS volume,
    "Value" AS value,
    "RRP" AS rrp,
    "ASP" AS asp,
    "Binding" AS binding,
    "Publ_Date" AS publ_date,
    "Product_Class" AS product_class,
    "GR_Title" AS gr_title,
    "GR_Author" AS gr_author,
    "GR_Rating" AS gr_rating,
    "GR_Pages" AS gr_pages,
    "GB_Title" AS gb_title,
    "GB_Author" AS gb_author,
    "GB_Desc" AS gb_desc,
    "GB_Pages" AS gb_pages,
    "GB_Genre" AS gb_genre,
    {{ year }} AS source_year

FROM {{ ref('final_books_dataset_' ~ year) }}

{% if not loop.last %}
    UNION ALL
{% endif %}

{% endfor %}
