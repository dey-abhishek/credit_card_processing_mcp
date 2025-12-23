{{ config(materialized='table') }}

with transaction_summary as (
    select * from {{ ref('int_transaction_summary') }}
),

daily_activity as (
    select * from {{ ref('int_daily_card_activity') }}
),

balances as (
    select * from {{ ref('stg_balances') }}
)

select
    ts.transaction_id,
    ts.merchant_id,
    ts.card_number,
    ts.transaction_date,
    ts.transaction_date_day,
    ts.transaction_type,
    ts.status,
    ts.currency_code,
    ts.transaction_amount,
    ts.net_transaction_amount,
    ts.total_refunds,
    ts.total_reversals,
    ts.has_dispute,
    ts.dispute_status,
    ts.net_amount_after_adjustments,
    b.current_balance,
    b.available_credit,
    b.credit_utilization_ratio,
    da.total_transactions as daily_total_transactions,
    da.total_payments as daily_total_payments,
    da.total_fees as daily_total_fees,
    da.net_daily_activity,
    case 
        when ts.status = 'approved' and ts.has_dispute = false then 'processed'
        when ts.status = 'pending' then 'pending'
        when ts.has_dispute = true then 'disputed'
        else 'failed'
    end as processing_status
from transaction_summary ts
left join balances b on ts.card_number = b.card_number 
    and date_trunc('day', ts.transaction_date) = date_trunc('day', b.balance_date)
left join daily_activity da on ts.card_number = da.card_number
    and ts.transaction_date_day = da.activity_date

