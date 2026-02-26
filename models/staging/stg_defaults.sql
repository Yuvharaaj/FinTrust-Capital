with DEFAULTS as (

    select * 
    from {{ source('LENDING_RAW', 'DEFAULTS') }}

)

select * 
from DEFAULTS