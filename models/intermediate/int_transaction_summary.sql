{{ config(materialized='view') }}

with transactions as (
    select * from {{ ref('stg_transactions') }}
),

refunds as (
    select 
        transaction_id,
        refund_amount,
        refund_date
    from {{ ref('stg_refunds') }}
),

reversals as (
    select 
        transaction_id,
        reversal_amount,
        reversal_date
    from {{ ref('stg_reversals') }}
),

disputes as (
    select 
        transaction_id,
        dispute_status,
        dispute_id
    from {{ ref('stg_disputes') }}
)

select
    t.transaction_id,
    t.merchant_id,
    t.card_number,
    t.transaction_amount,
    t.net_transaction_amount,
    t.transaction_date,
    t.transaction_type,
    t.status,
    t.currency_code,
    t.transaction_date_day,
    coalesce(r.refund_amount, 0) as total_refunds,
    coalesce(rev.reversal_amount, 0) as total_reversals,
    case when d.dispute_id is not null then true else false end as has_dispute,
    d.dispute_status,
    t.net_transaction_amount - coalesce(r.refund_amount, 0) - coalesce(rev.reversal_amount, 0) as net_amount_after_adjustments
from transactions t
left join refunds r on t.transaction_id = r.transaction_id
left join reversals rev on t.transaction_id = rev.transaction_id
left join disputes d on t.transaction_id = d.transaction_id

