{{ config(materialized='table') }}

with transaction_summary as (
    select * from {{ ref('int_transaction_summary') }}
),

payments as (
    select * from {{ ref('stg_payments') }}
),

statements as (
    select * from {{ ref('stg_statements') }}
)

select
    s.card_number,
    s.statement_date,
    s.opening_balance,
    s.closing_balance,
    sum(ts.net_amount_after_adjustments) as total_settled_transactions,
    sum(p.payment_amount) as total_settled_payments,
    s.closing_balance - (s.opening_balance + coalesce(sum(ts.net_amount_after_adjustments), 0) - coalesce(sum(p.payment_amount), 0)) as settlement_adjustment,
    count(distinct ts.transaction_id) as settled_transaction_count,
    count(distinct p.payment_id) as settled_payment_count,
    case 
        when abs(s.closing_balance - (s.opening_balance + coalesce(sum(ts.net_amount_after_adjustments), 0) - coalesce(sum(p.payment_amount), 0))) < 0.01 
        then 'settled'
        else 'pending_settlement'
    end as settlement_status
from statements s
left join transaction_summary ts on s.card_number = ts.card_number
    and ts.transaction_date <= s.statement_date
    and ts.processing_status = 'processed'
left join payments p on s.card_number = p.card_number
    and p.payment_date <= s.statement_date
group by 
    s.card_number,
    s.statement_date,
    s.opening_balance,
    s.closing_balance

