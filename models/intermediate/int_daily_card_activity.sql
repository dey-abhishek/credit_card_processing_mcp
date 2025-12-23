{{ config(materialized='view') }}

with transactions as (
    select * from {{ ref('stg_transactions') }}
),

payments as (
    select * from {{ ref('stg_payments') }}
),

fees as (
    select * from {{ ref('stg_fees') }}
)

select
    date_trunc('day', activity_date) as activity_date,
    card_number,
    sum(case when activity_type = 'transaction' then amount else 0 end) as total_transactions,
    sum(case when activity_type = 'payment' then amount else 0 end) as total_payments,
    sum(case when activity_type = 'fee' then amount else 0 end) as total_fees,
    sum(amount) as net_daily_activity
from (
    select 
        transaction_date as activity_date,
        card_number,
        'transaction' as activity_type,
        net_transaction_amount as amount
    from transactions
    
    union all
    
    select 
        payment_date as activity_date,
        card_number,
        'payment' as activity_type,
        -payment_amount as amount  -- Payments reduce balance
    from payments
    
    union all
    
    select 
        fee_date as activity_date,
        card_number,
        'fee' as activity_type,
        fee_amount as amount
    from fees
) combined
group by date_trunc('day', activity_date), card_number

