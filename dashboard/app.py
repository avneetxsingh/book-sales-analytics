import ast
from html import escape
from pathlib import Path

import altair as alt
import pandas as pd
import streamlit as st

from data import load_reports


st.set_page_config(page_title="Book Sales | Sales Overview", page_icon="📚", layout="wide")
st.html("<style>" + Path(__file__).with_name("style.css").read_text() + "</style>")


@st.cache_data(ttl=600, show_spinner="Reading sales reports…")
def reports():
    return load_reports()


def compact(value):
    for threshold, suffix in [(1e9, "B"), (1e6, "M"), (1e3, "K")]:
        if abs(value) >= threshold:
            return f"{value / threshold:,.1f}{suffix}"
    return f"{value:,.0f}"


def genre_label(value):
    if value.startswith("["):
        try:
            items = ast.literal_eval(value)
            if isinstance(items, list) and all(isinstance(i, str) for i in items):
                return " / ".join(items) or "Unknown"
        except (SyntaxError, ValueError):
            pass
    return value


def trend(frame, field, title, color, year):
    base = alt.Chart(frame).encode(
        x=alt.X("sales_year:O", title=None, axis=alt.Axis(labelAngle=0, labelOverlap=True)),
        y=alt.Y(f"{field}:Q", title=None, axis=alt.Axis(format="~s", tickCount=4)),
        tooltip=[alt.Tooltip("sales_year:O", title="Year"),
                 alt.Tooltip(f"{field}:Q", title=title, format=",.0f")],
    )
    line = base.mark_line(color=color, strokeWidth=3, point=alt.OverlayMarkDef(color=color))
    focus = base.transform_filter(alt.datum.sales_year == year).mark_circle(
        color=color, size=130, stroke="white", strokeWidth=2, opacity=1
    )
    chart = (line + focus).properties(height=155).configure_view(stroke=None).configure_axis(
        labelColor="#56534c", gridColor="#eae5dc", domain=False, ticks=False, labelPadding=7
    )
    st.altair_chart(chart, width="stretch", theme=None)


data, source = reports()
years = data["years"].copy()
for col in ("total_revenue", "total_volume", "yoy_growth_pct"):
    years[col] = pd.to_numeric(years[col])
available = sorted(years.sales_year.astype(int), reverse=True)
period = f"{min(available)}–{max(available)}"
st.html(f"""<header class="mast">
  <div class="imprint"><span class="mark">▥</span> Publishing analytics</div>
  <h1>Book Sales Overview</h1>
  <div class="edition">Annual sales reports <span> / </span> {period}</div>
  <div class="shelf" aria-hidden="true"><i></i><i></i><i></i><i></i><i></i><i></i><i></i></div>
</header>""")
heading, picker = st.columns([3, 1], vertical_alignment="bottom")
with picker:
    year = st.selectbox("Reporting year", available)
with heading:
    st.html(f'<h2>Sales performance <em>{year}</em></h2>')
row = years.loc[years.sales_year == year].iloc[0]
growth = row.yoy_growth_pct
average = row.total_revenue / row.total_volume if row.total_volume else None
metrics = [
    ("Total revenue", compact(row.total_revenue), f"{row.total_revenue:,.2f} sales value"),
    ("Copies sold", compact(row.total_volume), f"{row.total_volume:,.0f} copies"),
    ("Revenue per copy", f"{average:,.2f}" if average is not None else "—", "Weighted average"),
    ("Revenue growth", f"{growth:+.1f}%" if pd.notna(growth) else "—",
     f"Compared with {year-1}" if pd.notna(growth) else "First reporting year"),
]
st.html('<div class="metrics">' + "".join(
    f'<section><div>{label}</div><strong>{value}</strong><small>{note}</small></section>'
    for label, value, note in metrics
) + "</div>")

with st.container(border=True):
    st.html(f'<h3>Ten-year sales trend</h3><p class="sub">{period} · Selected year highlighted</p>')
    left, right = st.columns(2, gap="medium")
    for col, field, title, color in [(left, "total_revenue", "Revenue", "#883f48"),
                                    (right, "total_volume", "Copies sold", "#497369")]:
        with col:
            st.html(f'<div class="chart-label"><b style="background:{color}"></b>{title}</div>')
            trend(years, field, title, color, year)

left, right = st.columns([0.95, 1.25], gap="medium")
with left, st.container(border=True):
    st.html(f'<h3>Revenue by genre</h3><p class="sub">Top eight by sales value · {year}</p>')
    genres = data["genres"].loc[data["genres"].sales_year == year].copy()
    genres["genre"] = genres.genre.map(genre_label)
    genres["total_revenue"] = pd.to_numeric(genres.total_revenue)
    totals = genres.groupby("genre").total_revenue.sum().nlargest(8)
    bars = []
    for label, value in totals.items():
        width = 100 * value / totals.max() if totals.max() else 0
        bars.append(f'<div class="barrow"><span>{escape(label)}</span><b>{compact(value)}</b>'
                    f'<div class="track"><div style="width:{width:.3f}%"></div></div></div>')
    st.html('<div class="bars">' + "".join(bars) + '</div>')
with right, st.container(border=True):
    st.html(f'<h3>Bestselling books</h3><p class="sub">Ranked by copies sold · {year}</p>')
    books = data["books"].loc[data["books"].sales_year == year].sort_values("sales_rank")
    rows = "".join(
        f'<tr><td>{int(book.sales_rank):02}</td><td>{escape(str(book.book_title or book.isbn))}</td>'
        f'<td>{book.total_volume:,.0f}</td></tr>' for book in books.itertuples()
    )
    st.html('<table class="ranking"><thead><tr><th>Rank</th><th>Title</th><th>Copies</th></tr></thead>'
            f'<tbody>{rows}</tbody></table>')
st.caption(f"Source · {source}  /  BOOKS_DWH  /  dbt sales marts")
