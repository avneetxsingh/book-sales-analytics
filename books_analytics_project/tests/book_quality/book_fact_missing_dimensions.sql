{{ config(severity='warn') }}
select sales_id, isbn, author_id, genre_id from {{ ref('fact_Sales') }} where author_id is null or genre_id is null
