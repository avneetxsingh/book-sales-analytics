select * from {{ ref('All_years_data') }} where sales_year is null or sales_year not between 2014 and 2023 or sales_year != source_year
