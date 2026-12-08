-- 1 ligne = 1 code postal (la source en contient jusqu'à 1 146 par code)
select
    zip_code_prefix,
    avg(lat) as lat,
    avg(lng) as lng,
    mode(city) as city,
    mode(state) as state,
    count(*) as nb_source_rows
from {{ ref('stg_olist__geolocation') }}
group by 1
