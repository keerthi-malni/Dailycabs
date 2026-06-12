CREATE OR REPLACE MATERIALIZED VIEW dailycabs.silver.calender
COMMENT "Calendar dimension with comprehensive date attributes and Indian holidays (2025)"
TBLPROPERTIES(
        "quality"="dailycabs.silver.calendar",
        "layer"= "silver",
        "delta.enableChangeDataFeed"="true",
        "delta.autoOptimize.optimizeWrite"= "true",
        "delta.autoOptimize.autoCompact"= "true"
)
AS SELECT 
    date,
    CAST(date_format(date, 'yyyyMMdd') AS INT) AS date_key,
    year(date) AS year,
    month(date) AS month,
    quarter(date) AS quarter,
    dayofmonth(date) AS day_of_month,
    date_format(date, 'EEEE') AS day_of_week,
    date_format(date, 'EEE') AS day_of_week_abbr,
    dayofweek(date) AS day_of_week_num,
    date_format(date, 'MMMM') AS month_name,
    concat(date_format(date, 'MMMM'), ' ', year(date)) AS month_year,
    concat('Q', quarter(date), ' ', year(date)) AS quarter_year,
    weekofyear(date) AS week_of_year,
    dayofyear(date) AS day_of_year,
    CASE 
        WHEN dayofweek(date) IN (1, 7) THEN TRUE 
        ELSE FALSE 
    END AS is_weekend,
    CASE 
        WHEN dayofweek(date) IN (1, 7) THEN FALSE 
        ELSE TRUE 
    END AS is_weekday,
    CASE 
        WHEN month(date) = 1 AND dayofmonth(date) = 26 THEN 'Republic Day'
        WHEN month(date) = 8 AND dayofmonth(date) = 15 THEN 'Independence Day'
        WHEN month(date) = 10 AND dayofmonth(date) = 2 THEN 'Gandhi Jayanti'
        ELSE NULL
    END AS holiday_name,
    CASE 
        WHEN CASE 
            WHEN month(date) = 1 AND dayofmonth(date) = 26 THEN TRUE
            WHEN month(date) = 8 AND dayofmonth(date) = 15 THEN TRUE
            WHEN month(date) = 10 AND dayofmonth(date) = 2 THEN TRUE
            ELSE FALSE
        END THEN TRUE
        ELSE FALSE
    END AS is_holiday,
    CURRENT_TIMESTAMP() AS silver_processed_timestamp
FROM (
    SELECT explode(
        sequence(
            to_date('${start_date}'),
            to_date('${end_date}'),
            interval 1 day
        )
         ) AS date
)
GROUP BY date;