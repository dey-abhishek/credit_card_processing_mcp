{{ config(materialized='view') }}

with source as (
    select * from {{ source('raw_credit_card_data', 'reversals') }}
),

renamed as (
    select
        reversal_id,
        transaction_id,
        reversal_amount,
        reversal_date,
        reversal_reason,
        date_trunc('day', reversal_date) as reversal_date_day
    from source
)

select * from renamed

