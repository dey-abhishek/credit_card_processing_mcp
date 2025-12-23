{{ config(materialized='view') }}

with source as (
    select * from {{ source('raw_credit_card_data', 'disputes') }}
),

renamed as (
    select
        dispute_id,
        transaction_id,
        card_number,
        dispute_reason,
        dispute_date,
        dispute_status,
        date_trunc('day', dispute_date) as dispute_date_day
    from source
)

select * from renamed

