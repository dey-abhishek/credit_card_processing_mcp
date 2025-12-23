{{ config(materialized='view') }}

with source as (
    select * from {{ source('raw_credit_card_data', 'limits') }}
),

renamed as (
    select
        limit_id,
        card_number,
        credit_limit,
        effective_date
    from source
)

select * from renamed

