CREATE OR REFRESH STREAMING TABLE dailycabs.bronze.city
TBLPROPERTIES (
    "comment"="city raw data processing",
    "quality"="bronze",
    "layer"="bronze",
    "format"="csv",
    "deltaEnableChangeDataFeed"="true",
    "delta.autoOptimize.optimizeWrite"="true",
    "delta.autoOptimize.autoCompact"="true"

)

AS SELECT *,
`_metadata`.file_path as file_name,
current_timestamp() as ingest_time
FROM STREAM (read_files("/Volumes/dailycabs/source/raw_data/city/",
format => 'csv',
header => 'true',
inferSchema =>'true',
mode => 'PERMISSIVE',
mergeSchema => 'true',
columnNameOfCorruptRecord => '_corrupt_record'
))