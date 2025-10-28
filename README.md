# Spark + dbt + Iceberg Ingestion Project

A minimal Docker Compose setup for POC/demo: ingesting data from PostgreSQL into Apache Iceberg using dbt and Spark 3.

## Architecture

- **PostgreSQL**: Source database with sample sales data
- **Spark 3.5**: Single Spark container (standalone mode) with Iceberg support
- **dbt**: Data transformation tool for managing ELT pipelines
- **Iceberg**: Table format with Hadoop catalog (local filesystem)

## Prerequisites

- Docker and Docker Compose installed
- Basic knowledge of dbt and Spark

## Quick Start

### 1. Download Required JARs

First, download the necessary Iceberg and PostgreSQL JDBC JARs:

```bash
chmod +x download-jars.sh
./download-jars.sh
```

This will download:
- Iceberg Spark Runtime
- PostgreSQL JDBC Driver

### 2. Start the Services

```bash
docker-compose up -d
```

This will start:
- PostgreSQL (port 5432)
- Spark (port 8080, 7077, 4040)
- dbt container

### 3. Verify PostgreSQL Data

Check that sample data was loaded:

```bash
docker exec -it postgres_source psql -U postgres -d source_db -c "SELECT * FROM sales.orders LIMIT 5;"
```

### 4. Run dbt to Ingest Data

Execute dbt inside the container:

```bash
# Enter dbt container
docker exec -it dbt_core bash

# Inside the container, run dbt
dbt debug  # Test connections
dbt run    # Run all models
dbt test   # Run tests
```

This will:
1. Read data from PostgreSQL
2. Create staging tables in Iceberg format
3. Create a fact table joining orders and customers

### 5. Access Spark UI

View Spark jobs at: http://localhost:8080

### 6. Query Iceberg Tables (Optional)

To query the Iceberg tables directly via Spark:

```bash
docker exec -it spark spark-sql \
  --conf spark.sql.extensions=org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions \
  --conf spark.sql.catalog.iceberg=org.apache.iceberg.spark.SparkCatalog \
  --conf spark.sql.catalog.iceberg.type=hadoop \
  --conf spark.sql.catalog.iceberg.warehouse=/warehouse \
  --jars /opt/bitnami/spark/jars_custom/iceberg-spark-runtime-3.5_2.12-1.4.3.jar
```

Then run:
```sql
SHOW DATABASES;
USE iceberg_db;
SHOW TABLES;
SELECT * FROM stg_orders LIMIT 10;
```

## Project Structure

```
.
├── docker-compose.yml           # Docker Compose configuration
├── download-jars.sh            # Script to download required JARs
├── profiles.yml                # dbt profile configuration
├── init-scripts/               # PostgreSQL initialization scripts
│   └── 01-init.sql            # Sample data setup
├── dbt_project/               # dbt project files
│   ├── dbt_project.yml        # dbt project configuration
│   └── models/
│       ├── staging/           # Staging models (raw data ingestion)
│       │   ├── stg_orders.sql
│       │   ├── stg_customers.sql
│       │   └── schema.yml
│       └── marts/             # Mart models (transformed data)
│           └── fct_orders.sql
├── spark-jars/                # Spark JARs (created by download script)
└── warehouse/                 # Iceberg warehouse (created by Spark)
```

## dbt Models

### Staging Layer
- **stg_orders**: Ingests orders from PostgreSQL into Iceberg
- **stg_customers**: Ingests customers from PostgreSQL into Iceberg

### Marts Layer
- **fct_orders**: Joins orders with customer information

## Configuration Details

### Iceberg Configuration
- **Catalog Type**: Hadoop
- **Warehouse Location**: `/warehouse` (mounted volume)
- **File Format**: Iceberg (Apache Parquet under the hood)

### Spark Configuration
- **Mode**: Standalone (single container)
- **Master**: `spark://spark:7077`

### PostgreSQL
- **Host**: postgres
- **Port**: 5432
- **Database**: source_db
- **Schema**: sales
- **User**: postgres
- **Password**: postgres

## Cleanup

To stop and remove all containers:

```bash
docker-compose down
```

To also remove volumes (including data):

```bash
docker-compose down -v
```

## Troubleshooting

### Issue: dbt cannot connect to Spark
- Ensure all containers are running: `docker-compose ps`
- Check Spark logs: `docker logs spark`

### Issue: JARs not found
- Run `./download-jars.sh` again
- Verify JARs exist in `spark-jars/` directory

### Issue: PostgreSQL connection failed
- Verify PostgreSQL is running: `docker exec -it postgres_source psql -U postgres`
- Check network connectivity between containers

## Next Steps

1. Add incremental models for better performance
2. Implement CDC (Change Data Capture) from PostgreSQL
3. Add data quality tests
4. Set up orchestration with Airflow
5. Scale to Spark cluster (master + workers) for production
6. Use cloud object storage (S3, GCS) instead of local Hadoop catalog

## Resources

- [dbt Documentation](https://docs.getdbt.com/)
- [Apache Iceberg Documentation](https://iceberg.apache.org/)
- [Spark SQL Guide](https://spark.apache.org/docs/latest/sql-programming-guide.html)
