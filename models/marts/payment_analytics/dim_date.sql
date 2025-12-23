{{ config(materialized='table') }}

-- Date dimension table for analytics
-- This would typically be a seed file or generated from a date range
-- For now, we'll create a simple version that can be expanded

with date_spine as (
    {{ dbt_utils.date_spine(
        datepart="day",
        start_date="cast('2020-01-01' as date)",
        end_date="cast('2025-12-31' as date)"
    )}}
)

select
    date_day,
    extract(year from date_day) as year,
    extract(month from date_day) as month,
    extract(day from date_day) as day,
    extract(quarter from date_day) as quarter,
    extract(week from date_day) as week,
    extract(dayofweek from date_day) as day_of_week,
    case 
        when extract(dayofweek from date_day) in (1, 7) then 'Weekend'
        else 'Weekday'
    end as day_type,
    case 
        when extract(month from date_day) in (11, 12, 1) then 'Holiday Season'
        when extract(month from date_day) in (6, 7, 8) then 'Summer'
        when extract(month from date_day) in (3, 4, 5) then 'Spring'
        else 'Fall/Winter'
    end as season
from date_spine

