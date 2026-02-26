with FTC_payments as (

    select * 
    from {{ source('LENDING_RAW', 'REPAYMENTS') }}

)

select PAYMENT_ID,LOAN_ID,PAYMENT_DATE, AMOUNT_PAID, lower(payment_mode) as payment_mode, etl_loaded_at
from FTC_payments