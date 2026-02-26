with Loan_applications as (

    select * 
    from {{ source('LENDING_RAW', 'LOAN_APPLICATIONS') }}

)

select
    application_id,
    customer_id,
    application_date,
    LOAN_TYPE,
    REQUESTED_AMOUNT,
    interest_rate,
    tenure_months,
    lower(APPROVAL_status) as loan_status,
    APPROVED_AMOUNT,
    APPROVAL_DATE,
    CREDIT_SCORE,
    etl_loaded_at 
from Loan_applications