{{ config(
    materialized='incremental',
    unique_key='portfolio_date',
    incremental_strategy='merge'
) }}

with base as (

    select *
    from {{ ref('fact_loans') }}

    {% if is_incremental() %}
        where etl_loaded_at > (
            select coalesce(max(etl_loaded_at),'1900-01-01') from {{ this }}
        )
    {% endif %}

)

select
    current_date as portfolio_date,
    count(loan_id) as total_loans,
    sum(principal_amount) as total_disbursed,
    sum(outstanding_amount) as total_outstanding,
    sum(total_write_off) as total_write_off,
    round(sum(total_write_off) * 100.0 / nullif(sum(principal_amount),0),2) as default_rate,
    max(etl_loaded_at) as etl_loaded_at
from base