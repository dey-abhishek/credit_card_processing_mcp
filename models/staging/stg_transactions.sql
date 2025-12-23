{{ config(materialized='view') }}

with source as (
    select * from {{ source('raw_credit_card_data', 'transactions') }}
),

renamed as (
    select
        transaction_id,
        merchant_id,
        card_number,
        transaction_amount,
        transaction_date,
        transaction_type,
        status,
        currency_code,
        -- Add any additional transformations here
        case 
            when transaction_type = 'sale' then transaction_amount
            else -transaction_amount
        end as net_transaction_amount,
        date_trunc('day', transaction_date) as transaction_date_day
    from source
)

select * from renamed

