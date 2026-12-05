{% macro deduplicate(partition_column, order_column) %}

    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY {{ partition_column }}
        ORDER BY {{ order_column }}
    ) = 1

{% endmacro %}