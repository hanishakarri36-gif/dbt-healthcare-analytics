# dbt-healthcare-analytics

A tested dbt project that turns raw claims, member and provider tables into a **single, trusted set of plan KPIs**,
including a Type 2 slowly changing dimension and a point-in-time fact join.

> **Portfolio project.** Independently written, clean-room demonstration on **synthetic seed data**
> (`scripts/make_seeds.py`). Runs on DuckDB locally; the same SQL patterns apply to Snowflake or Databricks SQL.
> No employer or client code, data or metric definitions are included.

## Business problem

When every dashboard calculates "denial rate" or "paid per member" in its own way, numbers disagree across teams and
nobody trusts any of them. Moving the logic into version-controlled, tested dbt models gives one definition per
metric, documented lineage, and automated checks that fail the build before bad numbers reach a dashboard.

## Lineage

```mermaid
flowchart LR
    s1[raw_claims] --> c[stg_claims]
    s2[raw_members] --> m[stg_members]
    s3[raw_providers] --> p[stg_providers]
    s4[raw_member_plan_history] --> h[stg_member_plan_history]
    c --> i[int_claims_enriched]
    p --> i
    h --> d[dim_member_plan_scd2]
    i --> f[fct_claims]
    d --> f
    f --> k[mart_plan_month_kpis]
```

| Layer | Materialization | Purpose |
|---|---|---|
| staging | view | Type casting, naming and standardization only |
| intermediate | ephemeral | Reusable joins and derived fields |
| marts | table | Facts, dimensions and KPI tables for BI |

## Quick start

```bash
pip install -r requirements.txt
export DBT_PROFILES_DIR=.
dbt build            # seeds, models, 18 data tests and 1 unit test
dbt docs generate && dbt docs serve
```

## What is tested (30 nodes, all passing in CI)

- **Generic tests:** primary keys `unique` + `not_null`, `relationships` from claims to members and providers, `accepted_values` on claim status, a custom `unique_combination` test on the KPI grain.
- **Singular tests:** a claim never pays more than its allowed amount; every claim after enrollment resolves to a plan period.
- **Unit test (dbt 1.8+):** the SCD2 model closes the previous period when a plan changes and ignores no-op changes.

## Sample output (synthetic data)

```
plan_code   service_month  claims  utilizing_members  denial_rate  in_network_rate  avg_days_to_receive
HMO-GOLD    2026-03-01        13                  8       0.2308           0.7692                 25.2
HMO-SILVER  2026-03-01        20                 14       0.2000           0.8000                 21.4
PPO-BRONZE  2026-03-01        23                 17       0.0870           0.7826                 25.0
PPO-GOLD    2026-03-01        37                 23       0.1081           0.6486                 24.6
```

29 of 120 synthetic members changed plans during the year. Their claims are attributed to the plan in effect on the
service date, not their current plan.

## Design decisions

- **Point-in-time join to SCD2** (`valid_from <= service_date < valid_to`) prevents restating history when a member switches plans.
- **`safe_ratio` macro** gives one rounding and divide-by-zero rule for every rate.
- **No external packages**, so CI needs only `pip install`; the custom grain test replaces `dbt_utils.unique_combination_of_columns`.
- **Claims before a member's first plan record** roll up to `UNASSIGNED` instead of disappearing, so totals still reconcile.

## Security

The DuckDB profile is file-based and needs no credentials. For a cloud warehouse, read credentials from environment
variables with `env_var()` in `profiles.yml` and keep them in the CI secret store.

## Limitations and next steps

- Seeds stand in for ingestion; in production, staging would read from sources loaded by an ingestion tool.
- Next: MetricFlow semantic models for the KPIs, incremental `fct_claims`, source freshness checks, and a Snowflake target.

## License

MIT
