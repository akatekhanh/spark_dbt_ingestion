#!/bin/bash

# Script to download required Iceberg and PostgreSQL JDBC JARs for Spark

mkdir -p spark-jars

echo "Downloading Iceberg Spark Runtime..."
curl -L -o spark-jars/iceberg-spark-runtime-3.5_2.12-1.4.3.jar \
  https://repo1.maven.org/maven2/org/apache/iceberg/iceberg-spark-runtime-3.5_2.12/1.4.3/iceberg-spark-runtime-3.5_2.12-1.4.3.jar

echo "Downloading PostgreSQL JDBC Driver..."
curl -L -o spark-jars/postgresql-42.7.1.jar \
  https://jdbc.postgresql.org/download/postgresql-42.7.1.jar

echo "All JARs downloaded successfully!"
