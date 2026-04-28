DROP VIEW IF EXISTS mart_headcount_monthly;

DROP TABLE IF EXISTS fact_worker_event;
DROP TABLE IF EXISTS fact_worker_monthly_snapshot;
DROP TABLE IF EXISTS dim_worker;
DROP TABLE IF EXISTS dim_job_profile;
DROP TABLE IF EXISTS dim_location;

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

INSERT INTO dim_job_profile VALUES
('JP001', 'Account Executive', 'Sales', 'GTM', 'IC3', 'IC', true),
('JP002', 'Customer Success Manager', 'Customer Success', 'GTM', 'IC3', 'IC', true),
('JP003', 'Marketing Operations Analyst', 'Marketing', 'GTM', 'IC3', 'IC', false),
('JP004', 'People Analytics Analyst', 'People', 'G&A', 'IC3', 'IC', false),
('JP005', 'Sales Manager', 'Sales', 'GTM', 'M2', 'Manager', true),
('JP006', 'Engineering Manager', 'Engineering', 'R&D', 'M2', 'Manager', false);

INSERT INTO dim_location VALUES
('LOC001', 'Germany', 'EMEA', 'Berlin', 'remote', 'CET'),
('LOC002', 'United Kingdom', 'EMEA', 'London', 'remote', 'GMT'),
('LOC003', 'Sweden', 'EMEA', 'Stockholm', 'hybrid', 'CET'),
('LOC004', 'United States', 'AMER', 'New York', 'remote', 'EST');

INSERT INTO dim_worker VALUES
('W001', 'employee', 'full-time', '2023-02-15', NULL, 'active', 'ORG001', 'JP001', 'LOC001', 'W008', 'IC3', 'IC', false),
('W002', 'employee', 'full-time', '2023-06-01', NULL, 'active', 'ORG001', 'JP001', 'LOC002', 'W008', 'IC3', 'IC', false),
('W003', 'employee', 'full-time', '2024-08-12', '2026-03-10', 'terminated', 'ORG001', 'JP001', 'LOC001', 'W008', 'IC3', 'IC', false),
('W004', 'employee', 'full-time', '2024-03-20', NULL, 'active', 'ORG002', 'JP002', 'LOC001', 'W008', 'IC3', 'IC', false),
('W005', 'employee', 'full-time', '2024-11-04', NULL, 'active', 'ORG002', 'JP002', 'LOC003', 'W008', 'IC3', 'IC', false),
('W006', 'employee', 'full-time', '2025-01-10', NULL, 'active', 'ORG003', 'JP003', 'LOC001', 'W008', 'IC3', 'IC', false),
('W007', 'employee', 'full-time', '2023-09-18', NULL, 'active', 'ORG004', 'JP004', 'LOC001', NULL, 'IC3', 'IC', false),
('W008', 'employee', 'full-time', '2022-04-01', NULL, 'active', 'ORG001', 'JP005', 'LOC001', NULL, 'M2', 'Manager', true),
('W009', 'employee', 'full-time', '2026-02-03', NULL, 'active', 'ORG002', 'JP002', 'LOC002', 'W008', 'IC3', 'IC', false),
('W010', 'employee', 'full-time', '2026-03-15', NULL, 'active', 'ORG001', 'JP001', 'LOC001', 'W008', 'IC3', 'IC', false);

INSERT INTO fact_worker_monthly_snapshot VALUES
('2026-01-01','W001','ORG001','JP001','LOC001','W008',1,1.0,35,18,false,'solid'),
('2026-01-01','W002','ORG001','JP001','LOC002','W008',1,1.0,31,12,false,'high'),
('2026-01-01','W003','ORG001','JP001','LOC001','W008',1,1.0,17,10,false,'solid'),
('2026-01-01','W004','ORG002','JP002','LOC001','W008',1,1.0,22,14,false,'solid'),
('2026-01-01','W005','ORG002','JP002','LOC003','W008',1,1.0,14,8,false,'solid'),
('2026-01-01','W006','ORG003','JP003','LOC001','W008',1,1.0,12,12,false,'high'),
('2026-01-01','W007','ORG004','JP004','LOC001',NULL,1,1.0,28,16,false,'solid'),
('2026-01-01','W008','ORG001','JP005','LOC001',NULL,1,1.0,45,24,true,'high'),

('2026-02-01','W001','ORG001','JP001','LOC001','W008',1,1.0,36,19,false,'solid'),
('2026-02-01','W002','ORG001','JP001','LOC002','W008',1,1.0,32,13,false,'high'),
('2026-02-01','W003','ORG001','JP001','LOC001','W008',1,1.0,18,11,false,'solid'),
('2026-02-01','W004','ORG002','JP002','LOC001','W008',1,1.0,23,15,false,'solid'),
('2026-02-01','W005','ORG002','JP002','LOC003','W008',1,1.0,15,9,false,'solid'),
('2026-02-01','W006','ORG003','JP003','LOC001','W008',1,1.0,13,13,false,'high'),
('2026-02-01','W007','ORG004','JP004','LOC001',NULL,1,1.0,29,17,false,'solid'),
('2026-02-01','W008','ORG001','JP005','LOC001',NULL,1,1.0,46,25,true,'high'),
('2026-02-01','W009','ORG002','JP002','LOC002','W008',1,1.0,0,0,false,'unrated'),

('2026-03-01','W001','ORG001','JP001','LOC001','W008',1,1.0,37,20,false,'solid'),
('2026-03-01','W002','ORG001','JP001','LOC002','W008',1,1.0,33,14,false,'high'),
('2026-03-01','W004','ORG002','JP002','LOC001','W008',1,1.0,24,16,false,'solid'),
('2026-03-01','W005','ORG002','JP002','LOC003','W008',1,1.0,16,10,false,'solid'),
('2026-03-01','W006','ORG003','JP003','LOC001','W008',1,1.0,14,14,false,'high'),
('2026-03-01','W007','ORG004','JP004','LOC001',NULL,1,1.0,30,18,false,'solid'),
('2026-03-01','W008','ORG001','JP005','LOC001',NULL,1,1.0,47,26,true,'high'),
('2026-03-01','W009','ORG002','JP002','LOC002','W008',1,1.0,1,1,false,'unrated'),
('2026-03-01','W010','ORG001','JP001','LOC001','W008',1,1.0,0,0,false,'unrated');

INSERT INTO fact_worker_event VALUES
('EV001','W009','2026-02-03','hire','growth_headcount',NULL,'ORG002',NULL,'JP002',false,false,false,false),
('EV002','W003','2026-03-10','termination','voluntary_resignation','ORG001',NULL,'JP001',NULL,true,true,false,false),
('EV003','W010','2026-03-15','hire','backfill','ORG001',NULL,'JP001',false,false,false,false);

CREATE VIEW mart_headcount_monthly AS
SELECT
    s.month_start_date,
    o.org_name,
    o.business_unit,
    o.region,
    j.job_family,
    COUNT(DISTINCT s.worker_id) AS actual_headcount,
    SUM(s.fte) AS total_fte,
    ROUND(AVG(s.tenure_months), 1) AS avg_tenure_months,
    COUNT(DISTINCT CASE WHEN s.is_manager THEN s.worker_id END) AS manager_count
FROM fact_worker_monthly_snapshot s
JOIN dim_org o
    ON s.org_id = o.org_id
JOIN dim_job_profile j
    ON s.job_profile_id = j.job_profile_id
WHERE s.active_headcount = 1
GROUP BY
    s.month_start_date,
    o.org_name,
    o.business_unit,
    o.region,
    j.job_family;	