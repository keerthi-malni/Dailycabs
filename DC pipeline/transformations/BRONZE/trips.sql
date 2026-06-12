CREATE OR REFRESH STREAMING TABLE dailycabs.bronze.trips
TBLPROPERTIES (
    "comment" = "streaming ingestion of raw data",
    "quality" = "bronze",
    "layer" = "bronze",
    "format" = "csv",
    "delta.columnMapping.mode" = "name",
    "deltaEnableChangeDataFeed" = "true",
    "delta.autoOptimize.optimizeWrite" = "true",
    "delta.autoOptimize.autoCompact" = "true"
)
AS SELECT *,
`distance_travelled(km)` AS distance_travelled_km,
`_metadata`.file_path as file_name,
current_timestamp() as ingest_timestamp
FROM STREAM (read_files("/Volumes/dailycabs/source/raw_data/trips/",
format => 'csv',
inferColumnTypes => true,
schemaEvolutionMode => 'rescue',
maxFilesPerTrigger => 100))