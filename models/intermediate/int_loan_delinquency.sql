{{ config(materialized='view') }}

with emi as (

    select
        loan_id,
        max(datediff(day, due_date, current_date)) as max_dpd
    from {{ ref('stg_emi_schedule') }}
    where due_date <= current_date
    group by loan_id

)

select
    loan_id,
    max_dpd as dpd,
    case
        when max_dpd <= 0 then 'current'
        when max_dpd <= 30 then '1-30'
        when max_dpd <= 60 then '31-60'
        when max_dpd <= 90 then '61-90'
        else '90+'
    end as delinquency_bucket
from emi