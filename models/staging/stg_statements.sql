{{ config(materialized='view') }}

with source as (
    select * from {{ source('raw_credit_card_data', 'statements') }}
),

renamed as (
    select
        statement_id,
        card_number,
        statement_date,
        opening_balance,
        closing_balance,
        closing_balance - opening_balance as balance_change
    from source
)

select * from renamed

