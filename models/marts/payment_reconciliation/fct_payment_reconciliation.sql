{{ config(materialized='table') }}

with transactions as (
    select * from {{ ref('stg_transactions') }}
),

payments as (
    select * from {{ ref('stg_payments') }}
),

statements as (
    select * from {{ ref('stg_statements') }}
),

daily_activity as (
    select * from {{ ref('int_daily_card_activity') }}
),

reconciliation_window as (
    select 
        card_number,
        statement_date,
        opening_balance,
        closing_balance,
        balance_change,
        date_add(statement_date, -{{ var('payment_processing').reconciliation_window_days }}) as reconciliation_start_date,
        statement_date as reconciliation_end_date
    from statements
)

select
    rw.card_number,
    rw.statement_date,
    rw.reconciliation_start_date,
    rw.reconciliation_end_date,
    rw.opening_balance,
    rw.closing_balance,
    rw.balance_change,
    sum(da.net_daily_activity) as calculated_net_activity,
    rw.balance_change - sum(da.net_daily_activity) as reconciliation_difference,
    count(distinct t.transaction_id) as total_transactions,
    count(distinct p.payment_id) as total_payments,
    sum(case when t.status = 'approved' then 1 else 0 end) as approved_transactions,
    sum(case when t.status = 'failed' then 1 else 0 end) as failed_transactions,
    case 
        when abs(rw.balance_change - coalesce(sum(da.net_daily_activity), 0)) < 0.01 then 'reconciled'
        when abs(rw.balance_change - coalesce(sum(da.net_daily_activity), 0)) < 1.00 then 'minor_variance'
        else 'unreconciled'
    end as reconciliation_status
from reconciliation_window rw
left join daily_activity da on rw.card_number = da.card_number
    and da.activity_date >= rw.reconciliation_start_date
    and da.activity_date <= rw.reconciliation_end_date
left join transactions t on rw.card_number = t.card_number
    and t.transaction_date >= rw.reconciliation_start_date
    and t.transaction_date <= rw.reconciliation_end_date
left join payments p on rw.card_number = p.card_number
    and p.payment_date >= rw.reconciliation_start_date
    and p.payment_date <= rw.reconciliation_end_date
group by 
    rw.card_number,
    rw.statement_date,
    rw.reconciliation_start_date,
    rw.reconciliation_end_date,
    rw.opening_balance,
    rw.closing_balance,
    rw.balance_change

