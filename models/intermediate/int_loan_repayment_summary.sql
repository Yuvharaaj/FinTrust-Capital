{{ config(materialized='view') }}

with repayments as (

    select *
    from {{ ref('stg_repayments') }}

),

emi as (

    select *
    from {{ ref('stg_emi_schedule') }}

),

repayment_agg as (

    select
        loan_id,
        sum(amount_paid) as total_paid,
        max(payment_date) as last_payment_date
    from repayments
    group by loan_id

),

emi_agg as (

    select
        loan_id,
        sum(principal_component) as total_principal_due,
        sum(interest_component) as total_interest_due
    from emi
    group by loan_id

)

select
    l.loan_id,
    coalesce(r.total_paid,0) as total_paid,
    coalesce(e.total_principal_due,0) as total_principal_due,
    coalesce(e.total_interest_due,0) as total_interest_due,
    r.last_payment_date
from {{ ref('stg_loans') }} l
left join repayment_agg r on l.loan_id = r.loan_id
left join emi_agg e on l.loan_id = e.loan_id