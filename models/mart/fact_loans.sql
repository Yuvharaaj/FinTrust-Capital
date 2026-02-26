{{ config(
    materialized='incremental',
    unique_key='loan_id',
    incremental_strategy='merge'
) }}

-- ===============================================
-- 1️⃣ Watermark Logic
-- ===============================================

{% if is_incremental() %}

with max_loaded as (
    select coalesce(max(etl_loaded_at), '1900-01-01') as max_etl
    from {{ this }}
),

{% else %}

with max_loaded as (
    select '1900-01-01'::timestamp as max_etl
),

{% endif %}

-- ===============================================
-- 2️⃣ Detect Changed Loans
-- ===============================================

changed_loans as (

    -- Loan record updated
    select loan_id
    from {{ ref('stg_loans') }}
    where etl_loaded_at > (select max_etl from max_loaded)

    union

    -- New repayment inserted
    select loan_id
    from {{ ref('stg_repayments') }}
    where etl_loaded_at > (select max_etl from max_loaded)

    union

    -- New default inserted
    select loan_id
    from {{ ref('stg_defaults') }}
    where etl_loaded_at > (select max_etl from max_loaded)

),

-- ===============================================
-- 3️⃣ Base Loans
-- ===============================================

base_loans as (

    select *
    from {{ ref('stg_loans') }}

    {% if is_incremental() %}
        where loan_id in (select loan_id from changed_loans)
    {% endif %}

),

-- ===============================================
-- 4️⃣ Repayment Summary (Correct Source)
-- ===============================================

repayment_summary as (

    select
        loan_id,
        total_paid,
        last_payment_date
    from {{ ref('int_loan_repayment_summary') }}

),

-- ===============================================
-- 5️⃣ Default Summary (Aggregate Properly)
-- ===============================================

default_summary as (

    select
        loan_id,
        sum(write_off_amount) as total_write_off,
        sum(recovery_amount) as total_recovered,
        max(default_date) as latest_default_date,
        max(etl_loaded_at) as default_etl_loaded_at
    from {{ ref('stg_defaults') }}
    group by loan_id

),

-- ===============================================
-- 6️⃣ Final Fact Table
-- ===============================================

final as (

    select
        l.loan_id,
        l.application_id,
        l.customer_id,
        l.disbursement_date,
        l.principal_amount,
        l.interest_rate,
        l.tenure_months,
        l.loan_status,

        coalesce(r.total_paid, 0) as total_paid,
        coalesce(d.total_write_off, 0) as total_write_off,
        coalesce(d.total_recovered, 0) as total_recovered,

        greatest(l.principal_amount - coalesce(r.total_paid, 0), 0) as outstanding_amount,

        d.latest_default_date,

        greatest(
            l.etl_loaded_at,
            coalesce(d.default_etl_loaded_at, '1900-01-01')
        ) as etl_loaded_at

    from base_loans l
    left join repayment_summary r
        on l.loan_id = r.loan_id
    left join default_summary d
        on l.loan_id = d.loan_id

)

select * from final