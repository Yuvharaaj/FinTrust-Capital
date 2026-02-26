{{ config(materialized='view') }}

with base as (

    select *
    from {{ ref('int_loan_repayment_summary') }}

),

loan_base as (

    select
        loan_id,
        principal_amount
    from {{ ref('stg_loans') }}

)

select
    b.loan_id,
    l.principal_amount,
    b.total_paid,
    greatest(l.principal_amount - b.total_paid, 0) as outstanding_principal
from base b
join loan_base l using (loan_id)