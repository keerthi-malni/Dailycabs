CREATE OR REPLACE MATERIALIZED VIEW dailycabs.silver.city
COMMENT "cleaned and standardized city data"
TBLPROPERTIES(
        "quality"="silver",
        "layer"="silver",
        "deltaEnableChangeDataFeed"="true",
        "delta.autoOptimize.optimizeWrite"="true",
        "delta.autoOptimize.autoCompact"="true"
)
AS SELECT city_id,city_name,ingest_time as bronze_ingest_timestamp,
current_timestamp() as silver_ingest_timestamp
FROM dailycabs.bronze.city;