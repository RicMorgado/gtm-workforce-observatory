DROP VIEW IF EXISTS mart_gtm_workforce_health;
DROP VIEW IF EXISTS mart_attrition_monthly;
DROP VIEW IF EXISTS mart_headcount_monthly;

DROP TABLE IF EXISTS fact_worker_event;
DROP TABLE IF EXISTS fact_worker_monthly_snapshot;
DROP TABLE IF EXISTS dim_worker;
DROP TABLE IF EXISTS dim_job_profile;
DROP TABLE IF EXISTS dim_location;
DROP TABLE IF EXISTS dim_org;

CREATE TABLE dim_org (
    org_id varchar primary key,
    org_name varchar,
    business_unit varchar,
    region varchar,
    is_gtm boolean
);

CREATE TABLE dim_job_profile (
    job_profile_id varchar primary key,
    job_title varchar,
    job_family varchar,
    job_family_group varchar,
    level varchar,
    job_track varchar,
    critical_role_flag boolean
);

CREATE TABLE dim_location (
    location_id varchar primary key,
    country varchar,
    region varchar,
    city varchar,
    remote_type varchar,
    timezone_group varchar
);

CREATE TABLE dim_worker (
    worker_id varchar primary key,
    worker_type varchar,
    employment_type varchar,
    hire_date date,
    termination_date date,
    employment_status varchar,
    current_org_id varchar,
    current_job_profile_id varchar,
    current_location_id varchar,
    current_manager_worker_id varchar,
    level varchar,
    job_track varchar,
    is_manager boolean
);

CREATE TABLE fact_worker_monthly_snapshot (
    month_start_date date,
    worker_id varchar,
    org_id varchar,
    job_profile_id varchar,
    location_id varchar,
    manager_worker_id varchar,
    active_headcount integer,
    fte numeric(4,2),
    tenure_months integer,
    time_in_role_months integer,
    is_manager boolean,
    performance_bucket varchar,
    primary key (month_start_date, worker_id)
);

CREATE TABLE fact_worker_event (
    event_id varchar primary key,
    worker_id varchar,
    event_date date,
    event_type varchar,
    event_reason varchar,
    from_org_id varchar,
    to_org_id varchar,
    from_job_profile_id varchar,
    to_job_profile_id varchar,
    voluntary_flag boolean,
    regretted_flag boolean,
    promotion_flag boolean,
    internal_move_flag boolean
);

INSERT INTO dim_org VALUES
('ORG001', 'Sales', 'GTM', 'Global', true),
('ORG002', 'Customer Success', 'GTM', 'Global', true),
('ORG003', 'Marketing', 'GTM', 'Global', true),
('ORG004', 'RevOps', 'GTM', 'Global', true),
('ORG005', 'People', 'G&A', 'Global', false),
('ORG006', 'Engineering', 'R&D', 'Global', false);

INSERT INTO dim_job_profile VALUES
('JP001', 'Account Executive', 'Sales', 'GTM', 'IC3', 'IC', true),
('JP002', 'Senior Account Executive', 'Sales', 'GTM', 'IC4', 'IC', true),
('JP003', 'Sales Manager', 'Sales', 'GTM', 'M2', 'Manager', true),
('JP004', 'Customer Success Manager', 'Customer Success', 'GTM', 'IC3', 'IC', true),
('JP005', 'CS Manager', 'Customer Success', 'GTM', 'M2', 'Manager', true),
('JP006', 'Marketing Operations Analyst', 'Marketing', 'GTM', 'IC3', 'IC', false),
('JP007', 'RevOps Analyst', 'RevOps', 'GTM', 'IC3', 'IC', false),
('JP008', 'People Analytics Analyst', 'People', 'G&A', 'IC3', 'IC', false);

INSERT INTO dim_location VALUES
('LOC001', 'Germany', 'EMEA', 'Berlin', 'remote', 'CET'),
('LOC002', 'United Kingdom', 'EMEA', 'London', 'remote', 'GMT'),
('LOC003', 'Sweden', 'EMEA', 'Stockholm', 'hybrid', 'CET'),
('LOC004', 'United States', 'AMER', 'New York', 'remote', 'EST'),
('LOC005', 'Singapore', 'APAC', 'Singapore', 'remote', 'SGT');

WITH nums AS (
    SELECT generate_series(1, 120) AS n
),
workers AS (
    SELECT
        'W' || lpad(n::text, 3, '0') AS worker_id,
        n,
        CASE
            WHEN n <= 8 THEN true
            ELSE false
        END AS is_manager,

        CASE
            WHEN n IN (17,22,26,33,38,49,64,77,88,103) THEN DATE '2024-10-01' + ((n % 6) * INTERVAL '30 days')
            WHEN n > 100 THEN DATE '2025-04-01' + ((n - 100) * INTERVAL '18 days')
            ELSE DATE '2023-01-01' + ((n * 11 % 650) * INTERVAL '1 day')
        END::date AS hire_date,

        CASE n
            WHEN 17 THEN DATE '2025-09-12'
            WHEN 22 THEN DATE '2025-10-18'
            WHEN 26 THEN DATE '2025-11-20'
            WHEN 33 THEN DATE '2025-12-08'
            WHEN 38 THEN DATE '2026-01-14'
            WHEN 49 THEN DATE '2026-02-11'
            WHEN 64 THEN DATE '2026-02-25'
            WHEN 77 THEN DATE '2026-03-10'
            WHEN 88 THEN DATE '2026-03-18'
            WHEN 103 THEN DATE '2026-03-24'
            ELSE NULL
        END::date AS termination_date
    FROM nums
)
INSERT INTO dim_worker
SELECT
    worker_id,
    'employee' AS worker_type,
    'full-time' AS employment_type,
    hire_date,
    termination_date,
    CASE WHEN termination_date IS NULL THEN 'active' ELSE 'terminated' END AS employment_status,

    CASE
        WHEN n IN (17,22,26,33,38,49,64,77,88,103) THEN 'ORG001'
        WHEN n <= 3 THEN 'ORG001'
        WHEN n IN (4,5) THEN 'ORG002'
        WHEN n = 6 THEN 'ORG003'
        WHEN n IN (7,8) THEN 'ORG004'
        WHEN n % 10 BETWEEN 0 AND 4 THEN 'ORG001'
        WHEN n % 10 BETWEEN 5 AND 7 THEN 'ORG002'
        WHEN n % 10 = 8 THEN 'ORG003'
        ELSE 'ORG004'
    END AS current_org_id,

    CASE
        WHEN n IN (17,22,26,33,38,49,64,77,88,103) THEN 'JP001'
        WHEN n IN (1,2,3) THEN 'JP003'
        WHEN n IN (4,5) THEN 'JP005'
        WHEN n = 6 THEN 'JP006'
        WHEN n IN (7,8) THEN 'JP007'
        WHEN n % 10 BETWEEN 0 AND 3 THEN 'JP001'
        WHEN n % 10 = 4 THEN 'JP002'
        WHEN n % 10 BETWEEN 5 AND 7 THEN 'JP004'
        WHEN n % 10 = 8 THEN 'JP006'
        ELSE 'JP007'
    END AS current_job_profile_id,

    CASE
        WHEN n IN (17,22,26,33,38,49,64,77,88,103) THEN 'LOC001'
        WHEN n % 5 = 0 THEN 'LOC004'
        WHEN n % 5 = 1 THEN 'LOC001'
        WHEN n % 5 = 2 THEN 'LOC002'
        WHEN n % 5 = 3 THEN 'LOC003'
        ELSE 'LOC005'
    END AS current_location_id,

    CASE
        WHEN n <= 8 THEN NULL
        WHEN n IN (17,22,26,33,38,49,64,77,88,103) THEN 'W001'
        WHEN n % 10 BETWEEN 0 AND 4 AND n % 5 IN (1,2,3) THEN 'W001'
        WHEN n % 10 BETWEEN 0 AND 4 THEN 'W002'
        WHEN n % 10 BETWEEN 5 AND 7 THEN 'W004'
        WHEN n % 10 = 8 THEN 'W006'
        ELSE 'W007'
    END AS current_manager_worker_id,

    CASE
        WHEN n <= 8 THEN 'M2'
        WHEN n % 10 = 4 THEN 'IC4'
        ELSE 'IC3'
    END AS level,

    CASE WHEN n <= 8 THEN 'Manager' ELSE 'IC' END AS job_track,
    is_manager
FROM workers;

INSERT INTO fact_worker_monthly_snapshot
SELECT
    m.month_start_date,
    w.worker_id,
    w.current_org_id,
    w.current_job_profile_id,
    w.current_location_id,
    w.current_manager_worker_id,
    1 AS active_headcount,
    1.0 AS fte,
    (
        EXTRACT(YEAR FROM age(m.month_start_date, w.hire_date)) * 12
        + EXTRACT(MONTH FROM age(m.month_start_date, w.hire_date))
    )::int AS tenure_months,
    (
        EXTRACT(YEAR FROM age(m.month_start_date, w.hire_date)) * 12
        + EXTRACT(MONTH FROM age(m.month_start_date, w.hire_date))
    )::int AS time_in_role_months,
    w.is_manager,
    CASE
        WHEN substring(w.worker_id from 2)::int % 13 = 0 THEN 'low'
        WHEN substring(w.worker_id from 2)::int % 5 = 0 THEN 'high'
        ELSE 'solid'
    END AS performance_bucket
FROM (
    SELECT generate_series(DATE '2025-04-01', DATE '2026-03-01', INTERVAL '1 month')::date AS month_start_date
) m
JOIN dim_worker w
    ON w.hire_date <= m.month_start_date
   AND (w.termination_date IS NULL OR w.termination_date > m.month_start_date);

INSERT INTO fact_worker_event
SELECT
    'HIRE_' || worker_id AS event_id,
    worker_id,
    hire_date AS event_date,
    'hire' AS event_type,
    CASE
        WHEN substring(worker_id from 2)::int > 100 THEN 'growth_headcount'
        ELSE 'standard_hire'
    END AS event_reason,
    NULL AS from_org_id,
    current_org_id AS to_org_id,
    NULL AS from_job_profile_id,
    current_job_profile_id AS to_job_profile_id,
    false AS voluntary_flag,
    false AS regretted_flag,
    false AS promotion_flag,
    false AS internal_move_flag
FROM dim_worker
WHERE hire_date >= DATE '2025-04-01'
  AND hire_date < DATE '2026-04-01';

INSERT INTO fact_worker_event
SELECT
    'TERM_' || worker_id AS event_id,
    worker_id,
    termination_date AS event_date,
    'termination' AS event_type,
    CASE
        WHEN current_org_id = 'ORG001' AND current_location_id = 'LOC001' THEN 'voluntary_resignation'
        ELSE 'standard_exit'
    END AS event_reason,
    current_org_id AS from_org_id,
    NULL AS to_org_id,
    current_job_profile_id AS from_job_profile_id,
    NULL AS to_job_profile_id,
    true AS voluntary_flag,
    CASE
        WHEN current_org_id = 'ORG001' AND current_location_id = 'LOC001' THEN true
        ELSE false
    END AS regretted_flag,
    false AS promotion_flag,
    false AS internal_move_flag
FROM dim_worker
WHERE termination_date IS NOT NULL;

CREATE VIEW mart_headcount_monthly AS
SELECT
    s.month_start_date,
    o.org_name,
    o.business_unit,
    l.region AS location_region,
    l.country,
    j.job_family,
    COUNT(DISTINCT s.worker_id) AS actual_headcount,
    SUM(s.fte) AS total_fte,
    ROUND(AVG(s.tenure_months), 1) AS avg_tenure_months,
    COUNT(DISTINCT CASE WHEN s.is_manager THEN s.worker_id END) AS manager_count
FROM fact_worker_monthly_snapshot s
JOIN dim_org o ON s.org_id = o.org_id
JOIN dim_job_profile j ON s.job_profile_id = j.job_profile_id
JOIN dim_location l ON s.location_id = l.location_id
WHERE s.active_headcount = 1
GROUP BY
    s.month_start_date,
    o.org_name,
    o.business_unit,
    l.region,
    l.country,
    j.job_family;

CREATE VIEW mart_attrition_monthly AS
WITH headcount AS (
    SELECT
        s.month_start_date,
        s.org_id,
        s.job_profile_id,
        s.location_id,
        COUNT(DISTINCT s.worker_id) AS actual_headcount
    FROM fact_worker_monthly_snapshot s
    GROUP BY 1,2,3,4
),
terminations AS (
    SELECT
        date_trunc('month', e.event_date)::date AS month_start_date,
        e.from_org_id AS org_id,
        e.from_job_profile_id AS job_profile_id,
        w.current_location_id AS location_id,
        COUNT(*) AS terminations,
        COUNT(*) FILTER (WHERE e.voluntary_flag) AS voluntary_terminations,
        COUNT(*) FILTER (WHERE e.regretted_flag) AS regretted_terminations
    FROM fact_worker_event e
    JOIN dim_worker w ON e.worker_id = w.worker_id
    WHERE e.event_type = 'termination'
    GROUP BY 1,2,3,4
)
SELECT
    h.month_start_date,
    o.org_name,
    o.business_unit,
    l.region AS location_region,
    l.country,
    j.job_family,
    h.actual_headcount,
    COALESCE(t.terminations, 0) AS terminations,
    COALESCE(t.voluntary_terminations, 0) AS voluntary_terminations,
    COALESCE(t.regretted_terminations, 0) AS regretted_terminations,
    ROUND(COALESCE(t.terminations, 0)::numeric / NULLIF(h.actual_headcount, 0), 4) AS attrition_rate,
    ROUND(COALESCE(t.voluntary_terminations, 0)::numeric / NULLIF(h.actual_headcount, 0), 4) AS voluntary_attrition_rate,
    ROUND(COALESCE(t.regretted_terminations, 0)::numeric / NULLIF(h.actual_headcount, 0), 4) AS regretted_attrition_rate
FROM headcount h
LEFT JOIN terminations t
    ON h.month_start_date = t.month_start_date
   AND h.org_id = t.org_id
   AND h.job_profile_id = t.job_profile_id
   AND h.location_id = t.location_id
JOIN dim_org o ON h.org_id = o.org_id
JOIN dim_job_profile j ON h.job_profile_id = j.job_profile_id
JOIN dim_location l ON h.location_id = l.location_id;

CREATE VIEW mart_gtm_workforce_health AS
WITH direct_reports AS (
    SELECT
        month_start_date,
        manager_worker_id AS worker_id,
        COUNT(*) AS direct_reports
    FROM fact_worker_monthly_snapshot
    WHERE manager_worker_id IS NOT NULL
    GROUP BY 1,2
),
span AS (
    SELECT
        s.month_start_date,
        s.org_id,
        ROUND(AVG(dr.direct_reports), 1) AS avg_span_of_control
    FROM fact_worker_monthly_snapshot s
    JOIN direct_reports dr
        ON s.month_start_date = dr.month_start_date
       AND s.worker_id = dr.worker_id
    WHERE s.is_manager = true
    GROUP BY 1,2
),
hc AS (
    SELECT
        month_start_date,
        org_name,
        business_unit,
        SUM(actual_headcount) AS actual_headcount,
        ROUND(AVG(avg_tenure_months), 1) AS avg_tenure_months,
        SUM(manager_count) AS manager_count
    FROM mart_headcount_monthly
    WHERE business_unit = 'GTM'
    GROUP BY 1,2,3
),
attr AS (
    SELECT
        month_start_date,
        org_name,
        ROUND(SUM(voluntary_terminations)::numeric / NULLIF(SUM(actual_headcount), 0), 4) AS voluntary_attrition_rate,
        ROUND(SUM(regretted_terminations)::numeric / NULLIF(SUM(actual_headcount), 0), 4) AS regretted_attrition_rate
    FROM mart_attrition_monthly
    WHERE business_unit = 'GTM'
    GROUP BY 1,2
)
SELECT
    hc.month_start_date,
    hc.org_name,
    hc.business_unit,
    hc.actual_headcount,
    hc.avg_tenure_months,
    hc.manager_count,
    COALESCE(span.avg_span_of_control, 0) AS avg_span_of_control,
    COALESCE(attr.voluntary_attrition_rate, 0) AS voluntary_attrition_rate,
    COALESCE(attr.regretted_attrition_rate, 0) AS regretted_attrition_rate,
    CASE
        WHEN COALESCE(attr.regretted_attrition_rate, 0) >= 0.04 THEN true
        WHEN COALESCE(span.avg_span_of_control, 0) >= 8 THEN true
        ELSE false
    END AS high_risk_flag
FROM hc
JOIN dim_org o ON hc.org_name = o.org_name
LEFT JOIN span
    ON hc.month_start_date = span.month_start_date
   AND o.org_id = span.org_id
LEFT JOIN attr
    ON hc.month_start_date = attr.month_start_date
   AND hc.org_name = attr.org_name
ORDER BY hc.month_start_date, hc.org_name;