# Automated Job Postings Pipeline (v1) - dbt + duckDB

A public dbt + DuckDB pipeline over ~692k jo postings , rebuild and published automatically on every push.

# dbt-pipeline

Analytics pipeline that turns monthly job-posting parquet files into a DuckDB warehouse with dbt. It cleans raw postings, then builds monthly role counts, top locations, and a monthly remote-work summary.

## What it does

1. Download raw job postings and skills parquet files into `data/raw/`.
2. Build dbt models in DuckDB (`data/prod.duckdb`).
3. On CI, publish that database as the GitHub release `warehouse`.

Source data is the [dbt Analytics Engineering Course](https://github.com/lukebarousse/dbt_Analytics_Engineering_Course) `dataset-v1` release (July 2025 through June 2026, about 85 MB).

## Project layout

| Path | Purpose |
| --- | --- |
| `scripts/download_data.py` | Downloads raw parquet files into `data/raw/` |
| `analytics/` | dbt project (`profile: analytics`) |
| `analytics/models/` | Models, sources, and schema tests |
| `ci/profiles.yml` | DuckDB profile used by CI and local builds |
| `.github/workflows/dbt_build.yml` | Build on push to `main`, weekly, or manual dispatch |

## Prerequisites

- Python 3.12
- [uv](https://docs.astral.sh/uv/)
- GitHub CLI (`gh`) only if you publish a release locally

## Setup

From the repo root:

```bash
uv sync
uv run python scripts/download_data.py
```

Run the download from the repo root. Files land in `data/raw/`. Re-running skips files that are already there. `data/` is gitignored.

## Build the warehouse

```bash
cd analytics
uv run dbt build --profiles-dir ../ci
```

The profile writes `data/prod.duckdb` (threads: 4).

## Models

| Model | Grain | Description |
| --- | --- | --- |
| `job_postings` | One posting | Nine columns from `raw_job_postings_*.parquet`, with scraper error rows removed (`error IS NULL`). `job_title` is tested `not_null`. |
| `jobs_per_month` | Month × role | Posting counts by `search_term`. |
| `top_locations` | Location | Top 10 locations by posting count. |
| `monthly_summary` | Month | Total postings, remote postings, and remote share (`pct_remote`). |

`raw.job_postings` in `sources.yml` points at the same parquet glob. `job_postings.sql` reads the files directly.

## CI

`.github/workflows/dbt_build.yml` runs when:

- code is pushed to `main`
- Monday at 06:17 UTC
- the workflow is started manually

It syncs dependencies, downloads data, runs `dbt build`, then creates or updates the `warehouse` release and uploads `data/prod.duckdb`.