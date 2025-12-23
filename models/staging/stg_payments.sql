{{ config(materialized='view') }}

with source as (
    select * from {{ source('raw_credit_card_data', 'payments') }}
),

renamed as (
    select
        payment_id,
        card_number,
        payment_amount,
        payment_date,
        payment_method,
        date_trunc('day', payment_date) as payment_date_day
    from source
)

select * from renamed

