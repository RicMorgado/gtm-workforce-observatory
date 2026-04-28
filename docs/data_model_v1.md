\# Data Model v1



This project starts from curated synthetic People Analytics data and focuses on a simple dimensional model for GTM workforce analytics.



The model is intentionally small. The goal is to support a leadership-facing Grafana dashboard without adding unnecessary complexity.



\## Business focus



The v1 model answers three main questions:



1\. How is GTM headcount evolving?

2\. Where is attrition concentrated?

3\. Are there early signs of organizational risk?



\## Dimensions



\### dim\_worker



One row per worker.



Used for stable worker-level attributes and anonymized employee identifiers.



Columns:



\- worker\_id

\- worker\_type

\- employment\_type

\- hire\_date

\- termination\_date

\- employment\_status

\- current\_org\_id

\- current\_job\_profile\_id

\- current\_location\_id

\- current\_manager\_worker\_id

\- level

\- job\_track

\- is\_manager



For this MVP, `dim\_worker` is not SCD Type 2. Historical worker state is captured in `fact\_worker\_monthly\_snapshot`.



\### dim\_org



One row per organization/team.



Columns:



\- org\_id

\- org\_name

\- business\_unit

\- region

\- is\_gtm



\### dim\_job\_profile



One row per job profile.



Columns:



\- job\_profile\_id

\- job\_title

\- job\_family

\- job\_family\_group

\- level

\- job\_track

\- critical\_role\_flag



\### dim\_location



One row per location.



Columns:



\- location\_id

\- country

\- region

\- city

\- remote\_type

\- timezone\_group



\## Facts



\### fact\_worker\_monthly\_snapshot



Grain: one row per worker per month.



This is the main workforce snapshot fact. It captures the state of each worker at the start of each month.



Used for:



\- headcount

\- FTE

\- tenure

\- team composition

\- manager span of control

\- performance bucket

\- workforce trends



Columns:



\- month\_start\_date

\- worker\_id

\- org\_id

\- job\_profile\_id

\- location\_id

\- manager\_worker\_id

\- active\_headcount

\- fte

\- tenure\_months

\- time\_in\_role\_months

\- is\_manager

\- performance\_bucket



\### fact\_worker\_event



Grain: one row per worker event.



This captures discrete workforce events.



Used for:



\- hires

\- terminations

\- voluntary attrition

\- regretted attrition

\- promotions

\- internal mobility



Columns:



\- event\_id

\- worker\_id

\- event\_date

\- event\_type

\- event\_reason

\- from\_org\_id

\- to\_org\_id

\- from\_job\_profile\_id

\- to\_job\_profile\_id

\- voluntary\_flag

\- regretted\_flag

\- promotion\_flag

\- internal\_move\_flag



\## Gold marts



\### mart\_headcount\_monthly



Business-ready monthly headcount dataset.



Used by Grafana to show:



\- headcount by team

\- headcount by job family

\- average tenure

\- manager count



\### mart\_attrition\_monthly



Business-ready monthly attrition dataset.



Used by Grafana to show:



\- terminations

\- voluntary terminations

\- regretted terminations

\- attrition rate

\- attrition by team, job family, location, and tenure band



\### mart\_gtm\_workforce\_health



Leadership-facing analytical mart.



Used by Grafana to show a compact view of GTM organizational health.



Initial metrics:



\- actual headcount

\- voluntary attrition rate

\- regretted attrition rate

\- average tenure

\- manager count

\- average span of control

\- high risk flag



\## Modeling decisions



The model does not version fact rows.



Historical workforce state is represented through periodic monthly snapshots. Workforce changes are represented as discrete events.



This keeps the model simple, auditable, and suitable for a compact People Analytics case study.



A future version could add:



\- fact\_headcount\_plan

\- fact\_requisition\_snapshot

\- hiring funnel metrics

\- engagement survey scores

\- performance review cycles

