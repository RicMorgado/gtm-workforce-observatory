CREATE TABLE dim_org (
    org_id varchar primary key,
    org_name varchar,
    business_unit varchar,
    region varchar,
    is_gtm boolean
);

COPY dim_org
FROM '/data/dim_org.csv'
WITH (FORMAT csv, HEADER true);