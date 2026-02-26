with EMI_SCHEDULE as (

    select * 
    from {{ source('LENDING_RAW', 'EMI_SCHEDULE') }}

)

select * 
from EMI_SCHEDULE