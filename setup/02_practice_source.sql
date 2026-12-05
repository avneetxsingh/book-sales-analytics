-- In a worksheet, select BOOKS_DWH and the same base schema used by dbt.
-- This small practice feed records when a rating observation arrived.
CREATE TABLE IF NOT EXISTS book_rating_feed (
    isbn VARCHAR NOT NULL,
    observed_rating NUMBER(3,2) NOT NULL,
    loaded_at TIMESTAMP_TZ DEFAULT CURRENT_TIMESTAMP() NOT NULL
);

INSERT INTO book_rating_feed (isbn, observed_rating)
SELECT '9780002555029', 3.56
WHERE NOT EXISTS (SELECT 1 FROM book_rating_feed);
