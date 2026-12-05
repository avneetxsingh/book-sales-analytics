{% macro parse_date(column_name) %}

    COALESCE(
        TRY_TO_DATE(TO_VARCHAR({{ column_name }}), 'YYYY-MM-DD'),
        TRY_TO_DATE(TO_VARCHAR({{ column_name }}), 'DD/MM/YYYY'),
        TRY_TO_DATE(TO_VARCHAR({{ column_name }}), 'MM/DD/YYYY')
    )

{% endmacro %}