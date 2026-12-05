{% macro clean_text(column_name)%}
    NULLIF(TRIM({{ column_name }}), '')
{% endmacro %}