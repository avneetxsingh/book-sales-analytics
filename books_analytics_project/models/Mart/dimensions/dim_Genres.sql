SELECT DISTINCT
    MD5(genre) AS genre_id,
    genre

FROM {{ ref('dim_Books') }}