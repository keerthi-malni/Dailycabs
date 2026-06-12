-- Step 1: Staging view for transformation (streaming)
CREATE TEMPORARY VIEW trips_silver_staging
COMMENT "Transformed trips data ready for CDC upsert"
AS SELECT trip_id AS id,
    CAST(date AS DATE) AS business_date,
    city_id AS city_id,
    passenger_type AS passenger_category,
    distance_travelled_km AS distance_travelled_kms,
    fare_amount AS sales_amount,
    passenger_rating AS passenger_rating,
    driver_rating AS driver_rating,
    ingest_timestamp AS bronze_ingest_timestamp,
    CURRENT_TIMESTAMP() AS silver_processed_timestamp
FROM STREAM(dailycabs.bronze.trips);

-- Step 2: Create target streaming table with expectations
CREATE OR REFRESH STREAMING TABLE dailycabs.silver.trips(
  CONSTRAINT valid_date EXPECT (year(business_date) >= 2020),
  CONSTRAINT valid_driver_rating EXPECT (driver_rating BETWEEN 1 AND 10),
  CONSTRAINT valid_passenger_rating EXPECT (passenger_rating BETWEEN 1 AND 10)
)
COMMENT "cleaned and validated data with CDC upsert capability"
TBLPROPERTIES(
    "quality"="silver",
    "layer"="silver",
    "delta.enableChangeDataFeed"="true",
    "delta.autoOptimize.optimizeWrite"="true",
    "delta.autoOptimize.autoCompact"="true"
);

-- Step 3: Create CDC flow
CREATE FLOW trips_silver_flow AS AUTO CDC INTO dailycabs.silver.trips
FROM STREAM(trips_silver_staging)
KEYS (id)
SEQUENCE BY silver_processed_timestamp
STORED AS SCD TYPE 1;
