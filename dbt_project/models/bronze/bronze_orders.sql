{{ config(
    materialized='incremental_iceberg',
    unique_key='order_id',
    iceberg_table='iceberg_catalog.iceberg_db.bronze_orders',
    incremental_strategy='append'
) }}

-- Bronze layer: Incremental data ingestion from PostgreSQL via JDBC Catalog
-- Reads from: postgres_catalog.sales.orders (PostgreSQL)
-- Writes to: iceberg_catalog.iceberg_db.bronze_orders (Iceberg)
-- Incremental logic: Load only records newer than max(created_at) in target

SELECT
    order_id,
    customer_id,
    order_date,
    product_name,
    quantity,
    price,
    total_amount,
    status,
    created_at,
    CURRENT_TIMESTAMP() as ingested_at,
    'postgres_source' as source_system
FROM postgres_catalog.sales.orders

{% if is_incremental() %}
  -- Only load new records since last ingestion
  WHERE created_at > (SELECT MAX(created_at) FROM iceberg_catalog.iceberg_db.bronze_orders)
{% endif %}
