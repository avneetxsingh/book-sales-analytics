SELECT
    b.isbn,
    b.book_title,
    b.book_author,
    b.binding,
    b.publish_date,
    b.product_class,
    gr.gr_rating,
    gr.gr_pages,
    gb.gb_desc,
    gb.gb_pages,
    COALESCE(gb.gb_genre, 'Unknown') AS genre

FROM {{ ref('Int_Books') }} b

LEFT JOIN {{ ref('Int_Good_Reads') }} gr
    ON b.isbn = gr.isbn

LEFT JOIN {{ ref('Int_Google_Books') }} gb
    ON b.isbn = gb.isbn