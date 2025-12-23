{{ config(materialized='view') }}

with source as (
    select * from {{ source('raw_credit_card_data', 'refunds') }}
),

renamed as (
    select
        refund_id,
        transaction_id,
        refund_amount,
        refund_date,
        refund_reason,
        date_trunc('day', refund_date) as refund_date_day
    from source
)

select * from renamed

