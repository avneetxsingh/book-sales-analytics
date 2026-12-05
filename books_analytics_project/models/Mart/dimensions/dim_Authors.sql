SELECT
    author_id,
    author_name,
    publisher_group,
    avg_rating

FROM {{ ref('Int_Authors_Ratings') }}