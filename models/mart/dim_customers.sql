{{ 
    config(
        materialized='incremental',
        unique_key='customer_id',
        incremental_strategy='merge'
    ) 
}}

with changed_customers as (

    select distinct customer_id
    from {{ ref('fact_loans') }}

    {% if is_incremental() %}
        where etl_loaded_at > (
            select coalesce(max(etl_loaded_at),'1900-01-01') from {{ this }}
        )
    {% endif %}

),

loan_agg as (

    select
        f.customer_id,
        count(f.loan_id) as total_loans,
        sum(f.principal_amount) as total_borrowed,
        sum(f.total_paid) as total_paid,
        max(f.disbursement_date) as last_loan_date,
        max(f.etl_loaded_at) as etl_loaded_at
    from {{ ref('fact_loans') }} f
    join changed_customers c
        on f.customer_id = c.customer_id
    group by f.customer_id

)

select * from loan_agg
