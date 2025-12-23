{{ config(materialized='view') }}

with source as (
    select * from {{ source('raw_credit_card_data', 'fees') }}
),

renamed as (
    select
        fee_id,
        card_number,
        fee_type,
        fee_amount,
        fee_date,
        date_trunc('day', fee_date) as fee_date_day
    from source
)

select * from renamed

