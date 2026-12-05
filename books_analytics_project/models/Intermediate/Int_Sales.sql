SELECT
    {{ dbt_utils.generate_surrogate_key(
        ['sales_year', 'position']
    ) }} AS sales_id,

    isbn,
    sales_year,
    position,
    volume AS volume_sold,
    value AS sales_value,
    rrp AS recommended_retail_price,
    asp AS average_selling_price

FROM {{ ref('All_years_data') }}

WHERE isbn IS NOT NULL