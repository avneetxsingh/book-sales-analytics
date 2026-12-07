WITH author_ratings AS (

    SELECT
        a.author_name,
        a.publisher_group,
        -- Decimal arithmetic keeps averages ending in .005 consistent across rebuilds.
        ROUND(AVG(CAST(g.gr_rating AS NUMBER(10, 6))), 2) AS avg_rating

    FROM {{ ref('author_books') }} a

    LEFT JOIN {{ ref('Int_Good_Reads') }} g
        ON a.isbn = g.isbn

    GROUP BY
        a.author_name,
        a.publisher_group

)

SELECT
    MD5(
        CONCAT_WS(
            '|',
            author_name,
            COALESCE(publisher_group, '')
        )
    ) AS author_id,

    author_name,
    publisher_group,
    avg_rating

FROM author_ratings
