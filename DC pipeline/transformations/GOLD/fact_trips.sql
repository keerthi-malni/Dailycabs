CREATE OR REPLACE VIEW dailycabs.gold.fact_trips as (
    SELECT t.id,
    t.business_date,
    t.city_id,
    c.city_name,
    t.passenger_category,
    t.distance_travelled_kms,
    t.sales_amount,
    t.passenger_rating,
    t.driver_rating,
    ca.month,
    ca.day_of_month,
    ca.day_of_week,
    ca.month_name,
    ca.month_year,
    ca.quarter,
    ca.quarter_year,
    ca.week_of_year,
    ca.is_weekday,
    ca.is_weekend,
    ca.is_holiday as national_holiday
    from dailycabs.silver.trips t
    join dailycabs.silver.city  c on t.city_id=c.city_id
    join dailycabs.silver.calender ca on t.business_date=ca.date
);