{{ config(
    materialized='incremental_iceberg',
    unique_key='customer_id',
    iceberg_table='iceberg_catalog.iceberg_db.bronze_customers',
    incremental_strategy='append'
) }}

SELECT
    customer_id,
    first_name,
    last_name,
    email,
    country,
    created_at,
    CURRENT_TIMESTAMP() as ingested_at,
    'postgres_source' as source_system
FROM postgres_catalog.sales.customers

{% if is_incremental() %}
  -- Only load new records since last ingestion
  WHERE created_at > (SELECT MAX(created_at) FROM iceberg_catalog.iceberg_db.bronze_customers)
{% endif %}
