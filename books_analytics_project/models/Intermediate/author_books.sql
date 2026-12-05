{{ config(materialized='ephemeral') }}

-- Count each ISBN once per author and publisher when averaging ratings.
select distinct author as author_name, publisher_group, isbn
from {{ ref('All_years_data') }}
where author is not null and isbn is not null
