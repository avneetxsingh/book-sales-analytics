import json
import os
from pathlib import Path

import pandas as pd


QUERIES = {
    "years": """select sales_year, total_volume, total_revenue, yoy_growth_pct
                from BOOKS_DWH.DEV.yearly_sales_trends order by sales_year""",
    "genres": """select sales_year, genre, total_revenue
                 from BOOKS_DWH.DEV.yearly_genre_sales order by sales_year, total_revenue desc, genre""",
    "books": """select sales_year, sales_rank, book_title, isbn, total_volume
                from BOOKS_DWH.DEV.top_selling_books_by_year
                where sales_rank <= 10 order by sales_year, sales_rank""",
}


def load_reports():
    if os.environ.get("SNOWFLAKE_CONNECTION_NAME"):
        import snowflake.connector

        with snowflake.connector.connect(connection_name=os.environ["SNOWFLAKE_CONNECTION_NAME"]) as connection:
            with connection.cursor() as cursor:
                reports = {}
                for name, query in QUERIES.items():
                    cursor.execute(query)
                    reports[name] = pd.DataFrame(cursor.fetchall(), columns=[c.name.lower() for c in cursor.description])
                return reports, "Snowflake"

    try:
        from snowflake.snowpark.context import get_active_session
        from snowflake.snowpark.exceptions import SnowparkSessionException
    except ImportError:
        session = None
    else:
        try:
            session = get_active_session()
        except SnowparkSessionException:
            session = None
    if session is not None:
        return {
            name: session.sql(query).to_pandas().rename(columns=str.lower)
            for name, query in QUERIES.items()
        }, "Snowflake"

    sample = json.loads(Path(__file__).with_name("report_snapshot.json").read_text(encoding="utf-8"))
    return {name: pd.DataFrame(sample[name]) for name in QUERIES}, "Saved Snowflake extract"
