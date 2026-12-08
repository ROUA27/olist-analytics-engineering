-- 1 ligne = 1 jour, du 1er janvier 2016 au 31 décembre 2018
with days as (
    {{ dbt_utils.date_spine(
        datepart="day",
        start_date="cast('2016-01-01' as date)",
        end_date="cast('2019-01-01' as date)"
    ) }}
)

select
    cast(date_day as date) as date_day,
    year(date_day) as year,
    month(date_day) as month,
    dayname(date_day) as day_name,
    dayofweek(date_day) in (0, 6) as is_weekend
from days
