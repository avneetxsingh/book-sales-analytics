# Book Sales Overview

An interactive Streamlit dashboard covering 2014–2023. Choose a year to see reported sales value, copies sold, weighted revenue per copy, the leading genres, and the ten bestselling books. The two trend charts keep the full period in view. Revenue uses the source dataset's sales-value units.

![Book sales dashboard](preview.png)

In 2023, sales value rose 7.9% over 2022. *Spare* led the annual book ranking with 706,978 copies sold.

## Run locally

From the repository root with the virtual environment activated, run:

```powershell
python -m pip install -r dashboard/requirements.txt
python -m streamlit run dashboard/app.py
```

The standalone preview uses the included aggregate Snowflake extract. For live figures, set `SNOWFLAKE_CONNECTION_NAME` to a configured Snowflake connection before starting Streamlit. The role needs warehouse access and read access to the three reporting tables. In Streamlit in Snowflake, the app can use the active Snowpark session.

## Reporting models

| dbt model | Dashboard use |
|---|---|
| `Yearly_Sales_Trends` | Annual revenue, copies, year-over-year change, and trend charts |
| `yearly_genre_sales` | Annual revenue by genre, including books with unknown genre |
| `top_selling_books_by_year` | Annual ranking by copies sold |

Revenue per copy is total revenue divided by total copies for the selected year. Live query results are cached for ten minutes.
