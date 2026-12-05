# Book Sales Analytics · dbt + Snowflake

How did book revenue, copies sold, and bestselling titles change from 2014 to 2023? This project takes ten annual rankings of 5,000 books each and turns them into a tested Snowflake sales model and an interactive Streamlit dashboard.

In 2023, the books in the dataset sold **35.3 million copies** and generated **401.9 million in reported sales value**, up **7.9%** from 2022. *Spare* led the ranking with **706,978 copies**. These figures describe the ranked dataset. The dashboard leaves currency unspecified because the supplied files do not identify it.

![Book Sales Overview showing the 2023 revenue, volume, trends, genre breakdown, and bestselling titles](dashboard/preview.png)

## Try the dashboard

The included reporting extract lets you explore all ten years without a Snowflake account. From the repository root in PowerShell:

```powershell
py -3.13 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r dashboard/requirements.txt
python -m streamlit run dashboard/app.py
```

Open the local URL printed by Streamlit. Change the reporting year to update the metrics, genre chart, and top ten. For live data, set `SNOWFLAKE_CONNECTION_NAME` to a configured Snowflake connection with read access to the reporting tables before launching. [Dashboard details](dashboard/README.md)

## How the data moves

```mermaid
flowchart LR
    CSV["10 CSV seeds"] --> RAW["Snowflake raw tables"]
    RAW --> STG["All years staging table"]
    STG --> INT["Intermediate models"]
    INT --> DIM["Book, author and genre dimensions"]
    INT --> FACT["Sales fact"]
    DIM --> FACT
    FACT --> MART["Reporting marts"]
    MART --> APP["Streamlit dashboard"]
    DIM --> SRC["Practice copy of book dimension"]
    SRC --> SNAP["SCD Type 2 snapshot"]
    FEED["External practice feed"] --> FRESH["Source freshness check"]
```

One sales fact represents **one ranked position in one sales year**. An ISBN can appear in several years. The fact uses a deterministic key from year and position, while the book dimension keeps one row per ISBN. Missing author and genre labels stay visible as `Unknown` so those sales still count in the totals.

| Layer | What it does |
|---|---|
| Seeds and staging | Load the ten CSVs into the target's raw schema. A Jinja loop stacks the years and retains the source year. |
| Intermediate | Clean titles, parse dates, standardize ratings, and deduplicate books. An ephemeral author–publisher–ISBN model keeps repeat chart appearances from overweighting an author's average rating. |
| Dimensions and fact | Join each sale to book, author, and genre information. Author IDs include publisher group to match the granularity of the author model. |
| Reporting | Calculate revenue by author and publisher, genre sales, bestseller rankings, and annual growth. Revenue per copy uses total sales value divided by total copies. |
| Quality and history | dbt generic, singular, and unit tests check the data. A snapshot records changes to the practice book table. A separate external feed demonstrates ingestion freshness. |

The stack is **dbt Core, dbt-utils, Snowflake SQL, Jinja, Python, Streamlit, and PowerShell**. Transformations use table, view, and ephemeral materializations. Incremental materialization was studied separately and is outside this pipeline.

## Run the Snowflake pipeline

1. **Install dbt.** Activate the virtual environment above and run `python -m pip install -r requirements.txt`. The file pins the Core beta and Snowflake adapter used for this project.
2. **Prepare the database.** Have a Snowflake role with the appropriate privileges run [the database setup](setup/01_database.sql). The dbt role needs usage on a warehouse, access to `BOOKS_DWH`, and permission to create schemas and objects there. Run the following once in a Snowflake worksheet using the project role:

   ```sql
   CREATE SCHEMA IF NOT EXISTS BOOKS_DWH.DEV;
   USE SCHEMA BOOKS_DWH.DEV;
   ```

   Run [the practice feed setup](setup/02_practice_source.sql) in the same worksheet. It inserts the first sample observation only when the table is empty. If you use a different base schema, select it for both setup and dbt.

3. **Configure your local profile.** Merge the `books_analytics_project` entry from [the profile example](config/profiles.example.yml) into `~/.dbt/profiles.yml`. Create the file if needed. In your PowerShell session, enter the connection details for your own account:

   ```powershell
   $env:SNOWFLAKE_ACCOUNT = Read-Host 'Snowflake account identifier'
   $env:SNOWFLAKE_USER = Read-Host 'Snowflake username'
   $env:SNOWFLAKE_ROLE = Read-Host 'Project role'
   $env:SNOWFLAKE_WAREHOUSE = Read-Host 'Warehouse'
   $env:DBT_ENV_SECRET_PASSWORD = (Get-Credential -UserName $env:SNOWFLAKE_USER -Message 'Snowflake credentials').GetNetworkCredential().Password
   ```

   The example uses password authentication and defaults to schema `DEV`. If your account requires SSO, use your organization's dbt authentication settings. Set `BOOKS_TARGET_SCHEMA` to use a different base schema.

4. **Run the pipeline.** From the repository root:

   ```powershell
   .\books_analytics_project\run_pipeline.ps1
   ```

   The runner installs dbt packages, checks connectivity, checks source freshness, runs `dbt build`, and generates documentation. The build loads seeds, builds models and snapshots, and runs tests in dependency order. The runner stops on a failed command. To explore generated lineage:

   ```powershell
   cd books_analytics_project
   dbt docs serve
   ```

## Quality checks and practice exercises

- **Reconciliation.** Tests check 5,000 rows per year, uniqueness of year and position, non-negative sales, foreign keys, and agreement between fact and reporting totals. A genre dimension unit test exercises deduplication. [Data tests](books_analytics_project/tests/book_quality) · [Model and unit tests](books_analytics_project/models/book_quality.yml)
- **Freshness.** The practice feed records a warehouse-generated arrival timestamp. Its latest batch warns after 24 hours and fails after 48. To simulate the next genuine arrival in the practice schema, insert a new observation, for example `INSERT INTO book_rating_feed (isbn, observed_rating) VALUES ('9780002555029', 4.06);`. Run `dbt source freshness` from the dbt directory to inspect its status. The historical seeds are fixed annual files.
- **SCD Type 2.** After the initial build, change one rating in `DEV.BOOK_SNAPSHOT_SOURCE` and run `dbt snapshot --select books_snapshot`. Check that ISBN in `DEV_SNAPSHOTS.BOOKS_SNAPSHOT`. The previous version has an end timestamp and the current version has a null `dbt_valid_to`. A full build recreates the practice copy, so use the snapshot-only command between a manual edit and its capture.
- **Sanity checks.** [Example SQL queries](setup/check_sales.sql) show annual row counts, sales totals, and growth after a build.

## Repository guide

| Location | Contents |
|---|---|
| [books_analytics_project](books_analytics_project/) | dbt models, seeds, macros, tests, snapshots, package lock, and pipeline runner |
| [dashboard](dashboard/) | Streamlit app, portable extract, screenshot, and dashboard dependencies |
| [setup](setup/) | Database setup, practice source initialization, and verification SQL |
| [config](config/) | Credential-free dbt profile example |

## What I learned

Deciding the grain of the sales fact made the rest of the project easier to test. Counting ISBNs alone would miss repeat appearances across years. Reconciling revenue also exposed why a missing author should stay in the reporting population. For the dashboard, grouping genre revenue by year made its filter agree with the headline figures.

## Data and license

The ten supplied CSVs cover 2014–2023 and include rankings, sales values, volumes, and book metadata. Original source attribution and redistribution terms were not supplied with the files. The [MIT license](LICENSE) applies to the project code. Dataset contents, book descriptions, and data-derived extracts are excluded from that license.
