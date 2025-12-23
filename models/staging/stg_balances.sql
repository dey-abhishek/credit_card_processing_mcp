{{ config(materialized='view') }}

with source as (
    select * from {{ source('raw_credit_card_data', 'balances') }}
),

renamed as (
    select
        balance_id,
        card_number,
        balance_date,
        current_balance,
        available_credit,
        current_balance / nullif(available_credit + current_balance, 0) as credit_utilization_ratio
    from source
)

select * from renamed

