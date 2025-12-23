{{ config(materialized='table') }}

with payment_processing as (
    select * from {{ ref('fct_payment_processing') }}
),

date_dim as (
    select * from {{ ref('dim_date') }}
),

card_dim as (
    select * from {{ ref('dim_card') }}
)

select
    pp.transaction_id,
    pp.transaction_date,
    dd.date_day,
    dd.year,
    dd.month,
    dd.quarter,
    dd.week,
    dd.day_of_week,
    dd.day_type,
    dd.season,
    pp.card_number,
    cd.credit_limit,
    cd.current_balance,
    cd.credit_utilization_ratio,
    cd.utilization_category,
    pp.merchant_id,
    pp.transaction_type,
    pp.status,
    pp.processing_status,
    pp.transaction_amount,
    pp.net_transaction_amount,
    pp.net_amount_after_adjustments,
    pp.total_refunds,
    pp.total_reversals,
    pp.has_dispute,
    pp.daily_total_transactions,
    pp.daily_total_payments,
    pp.daily_total_fees,
    pp.net_daily_activity
from payment_processing pp
left join date_dim dd on date_trunc('day', pp.transaction_date) = dd.date_day
left join card_dim cd on pp.card_number = cd.card_number

