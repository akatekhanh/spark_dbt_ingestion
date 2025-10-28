{{ config(
    materialized='incremental_iceberg',
    unique_key='customer_id',
    iceberg_table='iceberg.iceberg_db.bronze_customers',
    incremental_strategy='append'
) }}

-- Bronze layer: Incremental data ingestion from PostgreSQL via JDBC Catalog
-- Reads from: jdbc_catalog.sales.customers (PostgreSQL)
-- Writes to: iceberg.iceberg_db.bronze_customers (Iceberg)
-- Incremental logic: Load only records newer than max(created_at) in target

SELECT
    customer_id,
    first_name,
    last_name,
    email,
    country,
    created_at,
    CURRENT_TIMESTAMP() as ingested_at,
    'postgres_source' as source_system
FROM jdbc_catalog.sales.customers

{% if is_incremental() %}
  -- Only load new records since last ingestion
  WHERE created_at > (SELECT MAX(created_at) FROM iceberg.iceberg_db.bronze_customers)
{% endif %}
