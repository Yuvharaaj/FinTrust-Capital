{% snapshot loan_status_snapshot %}

{{
    config(
        target_schema='snapshots',
        unique_key='loan_id',
        strategy='check',
        check_cols=['loan_status']
    )
}}

select
    loan_id,
    loan_status
from {{ ref('stg_loans') }}

{% endsnapshot %}