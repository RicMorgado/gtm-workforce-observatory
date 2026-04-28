# GTM Workforce Observatory

A People Analytics case study built with PostgreSQL, Grafana, Docker Compose, and SQL.

The project simulates how a People Analytics team could monitor GTM workforce health across headcount, plan attainment, attrition, span of control, and organizational risk.

## Why this project exists

This project was built as a practical and hypothetical case study for Grafana Labs.

The goal is not to create a generic HR dashboard. The goal is to show how workforce data can be modeled, documented, transformed into analytical marts, and presented through a leadership-facing Grafana dashboard.

## Business questions

The project is designed to answer four main questions:

1. Are GTM teams above or below headcount plan?
2. Where is attrition concentrated?
3. Is workforce capacity keeping up with plan?
4. Which teams show signs of organizational risk?

## Dashboard preview

### Overview

![Dashboard overview](screenshots/dashboard_overview.png)

### Actual vs Plan and Attrition

![Actual vs plan and attrition](screenshots/actual_vs_plan.png)

### Workforce Risk Table

![Workforce risk table](screenshots/workforce_risk_table.png)

## Dashboard sections

The Grafana dashboard currently includes:

- Executive Summary
- Latest Headcount
- Latest Headcount Gap
- Risk Level Distribution
- Headcount by Team
- Actual vs Plan
- Latest Headcount Gap by Team
- Voluntary Attrition Trend by Team
- Latest Voluntary Attrition by Team
- Latest Workforce Risk
- Risk Scoring Logic

## Architecture

This project does not implement a full Bronze-to-Silver ingestion pipeline.

It starts from curated synthetic People Analytics data, treated as a Core / Silver-like layer. From there, it builds a compact Kimball-style analytical model and Gold analytical marts consumed by Grafana.

```text
Curated synthetic data
        ↓
Core dimensional model
        ↓
Gold analytical marts
        ↓
Grafana dashboard
```

## Data model

### Core dimensions

- `dim_worker`
- `dim_org`
- `dim_job_profile`
- `dim_location`

### Core facts

- `fact_worker_monthly_snapshot`
- `fact_worker_event`
- `fact_headcount_plan`

### Gold marts

- `mart_headcount_monthly`
- `mart_attrition_monthly`
- `mart_gtm_workforce_health`

## Modeling approach

The model is intentionally compact.

The main workforce state is captured through a monthly snapshot fact:

- `fact_worker_monthly_snapshot`

Discrete workforce changes are captured through an event fact:

- `fact_worker_event`

Workforce planning is represented through:

- `fact_headcount_plan`

The project does not version fact rows. Historical workforce state is represented through periodic snapshots, while workforce changes are represented as events.

For this MVP, `dim_worker` is not modeled as SCD Type 2. In a production environment, worker attributes such as organization, manager, level, and location could be handled through effective-dated dimensions or source-system history, depending on governance and reporting requirements.

## Risk scoring logic

The `mart_gtm_workforce_health` mart includes an explainable `risk_score` and `risk_level`.

The risk score is based on:

- headcount gap vs plan
- voluntary attrition
- regretted attrition
- span of control
- average tenure

This is not a predictive model. It is an explainable prioritization indicator designed to help leadership identify where workforce capacity or retention pressure may require action.

Risk levels:

- `low`
- `medium`
- `high`

## Current analytical narrative

In the synthetic dataset, Sales is the highest-risk GTM team in the latest period.

It is below headcount plan, shows rising voluntary/regretted attrition, and has a high average span of control.

Customer Success shows medium risk, mainly due to manager load.

Marketing and RevOps remain comparatively stable.

## Tech stack

- PostgreSQL
- Grafana OSS
- Grafana Image Renderer
- Docker Compose
- SQL
- Synthetic People Analytics data

## Project structure

```text
gtm-workforce-observatory/
│
├── README.md
├── docker-compose.yml
│
├── sql/
│   ├── 01_create_and_load.sql
│   ├── 02_people_model_seed.sql
│   ├── 03_seed_v1_core_people_data.sql
│   └── 04_add_headcount_plan.sql
│
├── docs/
│   ├── data_scenario.md
│   └── data_model_v1.md
│
├── grafana/
│   └── gtm-workforce-observatory-dashboard.json
│
└── screenshots/
    ├── dashboard_overview.png
    ├── actual_vs_plan.png
    └── workforce_risk_table.png
```

Some supporting documentation files may be added as the project evolves.

## Grafana dashboard export

The Grafana dashboard JSON export is available at:

```text
grafana/gtm-workforce-observatory-dashboard.json
```

It can be imported into a Grafana instance connected to the local PostgreSQL database created by this project.

The dashboard uses a `Team` variable to filter the views by GTM team. The default view is set to `All`.

## How to run locally

From the project root:

```bash
docker compose up -d
```

Grafana will be available at:

```text
http://localhost:3000
```

Default Grafana credentials:

```text
Username: admin
Password: admin
```

PostgreSQL connection for local SQL tools such as DataGrip or DBeaver:

```text
Host: localhost
Port: 5432
Database: workforce
Username: workforce_user
Password: workforce_pass
```

PostgreSQL connection inside Grafana:

```text
Host: postgres:5432
Database: workforce
User: workforce_user
Password: workforce_pass
TLS/SSL Mode: disable
```

## Useful validation queries

### Latest workforce risk view

```sql
SELECT
org_name,
actual_headcount,
planned_headcount,
headcount_gap,
ROUND(headcount_gap_pct * 100, 1) AS headcount_gap_pct,
avg_span_of_control,
ROUND(voluntary_attrition_rate * 100, 1) AS voluntary_attrition_pct,
ROUND(regretted_attrition_rate * 100, 1) AS regretted_attrition_pct,
risk_score,
risk_level
FROM mart_gtm_workforce_health
WHERE month_start_date = (
SELECT MAX(month_start_date)
FROM mart_gtm_workforce_health
)
ORDER BY risk_score DESC, headcount_gap ASC;
```

### Latest actual vs plan

```sql
SELECT
month_start_date,
org_name,
actual_headcount,
planned_headcount,
headcount_gap,
headcount_gap_pct
FROM mart_gtm_workforce_health
WHERE month_start_date = (
SELECT MAX(month_start_date)
FROM mart_gtm_workforce_health
)
ORDER BY headcount_gap ASC;
```

## Project limitations

This is a portfolio case study using synthetic data.

It does not include:

- real employee data
- real Grafana Labs data
- real Workday, Greenhouse, ATS, LMS, or HRIS integrations
- production-grade access control
- automated ELT orchestration
- dbt tests or CI/CD

The focus is on analytical modeling, metric definition, SQL marts, and dashboard storytelling.

## Next possible improvements

- Add recruiting pipeline data
- Add requisition lifecycle metrics
- Add performance review cycles
- Add engagement survey aggregates
- Add metric tests and documentation
- Add dbt-style model organization
- Publish a Grafana snapshot
- Add a one-page case study summary

## Author

Built by Ricardo Morgado as a practical People Analytics and Grafana case study.

## Live dashboard snapshot

A public Grafana snapshot is available here:

https://snapshots.raintank.io/dashboard/snapshot/OdEP1SgVlY9evqPlILyyHKUjOYgfFf9L

The snapshot is a frozen, publicly viewable version of the dashboard. It does not require access to the local PostgreSQL database or local Grafana instance.