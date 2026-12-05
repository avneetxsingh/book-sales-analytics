{{ config(materialized='table') }}

SELECT
    isbn,
    book_title,
    book_author,
    gr_rating,
    genre
FROM {{ ref('dim_Books') }}
