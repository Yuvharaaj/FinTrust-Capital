with Loans as (

    select * 
    from {{ source('LENDING_RAW', 'LOANS') }}

)

select
    loan_id,
    application_id,
    customer_id,
    disbursement_date,
    principal_amount,
    interest_rate,
    tenure_months,
    lower(loan_status) as loan_status,
    etl_loaded_at 
from Loans