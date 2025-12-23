{{ config(materialized='table') }}

-- Dashboard metrics table for Databricks SQL Dashboard

with payment_processing as (
    select * from {{ ref('fct_payment_processing') }}
),

payment_reconciliation as (
    select * from {{ ref('fct_payment_reconciliation') }}
),

payment_settlement as (
    select * from {{ ref('fct_payment_settlement') }}
)

-- Daily Processing Metrics
select
    'daily_processing' as metric_type,
    date_trunc('day', transaction_date) as metric_date,
    count(distinct transaction_id) as total_transactions,
    count(distinct card_number) as unique_cards,
    count(distinct merchant_id) as unique_merchants,
    sum(case when processing_status = 'processed' then 1 else 0 end) as processed_transactions,
    sum(case when processing_status = 'pending' then 1 else 0 end) as pending_transactions,
    sum(case when processing_status = 'disputed' then 1 else 0 end) as disputed_transactions,
    sum(case when processing_status = 'failed' then 1 else 0 end) as failed_transactions,
    sum(net_amount_after_adjustments) as total_net_amount,
    avg(net_amount_after_adjustments) as avg_transaction_amount,
    sum(total_refunds) as total_refund_amount,
    sum(total_reversals) as total_reversal_amount
from payment_processing
group by date_trunc('day', transaction_date)

union all

-- Daily Reconciliation Metrics
select
    'daily_reconciliation' as metric_type,
    statement_date as metric_date,
    sum(total_transactions) as total_transactions,
    count(distinct card_number) as unique_cards,
    0 as unique_merchants,
    sum(case when reconciliation_status = 'reconciled' then 1 else 0 end) as processed_transactions,
    sum(case when reconciliation_status = 'minor_variance' then 1 else 0 end) as pending_transactions,
    0 as disputed_transactions,
    sum(case when reconciliation_status = 'unreconciled' then 1 else 0 end) as failed_transactions,
    sum(abs(reconciliation_difference)) as total_net_amount,
    0 as avg_transaction_amount,
    0 as total_refund_amount,
    0 as total_reversal_amount
from payment_reconciliation
group by statement_date

union all

-- Daily Settlement Metrics
select
    'daily_settlement' as metric_type,
    statement_date as metric_date,
    0 as total_transactions,
    count(distinct card_number) as unique_cards,
    0 as unique_merchants,
    sum(case when settlement_status = 'settled' then 1 else 0 end) as processed_transactions,
    0 as pending_transactions,
    0 as disputed_transactions,
    sum(case when settlement_status = 'pending_settlement' then 1 else 0 end) as failed_transactions,
    sum(total_settled_transactions) as total_net_amount,
    avg(total_settled_transactions) as avg_transaction_amount,
    0 as total_refund_amount,
    0 as total_reversal_amount
from payment_settlement
group by statement_date

