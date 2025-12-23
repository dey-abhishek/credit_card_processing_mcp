{{ config(materialized='table') }}

-- Card dimension table combining various card attributes

with limits as (
    select 
        card_number,
        credit_limit,
        effective_date,
        row_number() over (partition by card_number order by effective_date desc) as rn
    from {{ ref('stg_limits') }}
),

latest_limits as (
    select 
        card_number,
        credit_limit
    from limits
    where rn = 1
),

balances as (
    select 
        card_number,
        current_balance,
        available_credit,
        credit_utilization_ratio,
        balance_date,
        row_number() over (partition by card_number order by balance_date desc) as rn
    from {{ ref('stg_balances') }}
),

latest_balances as (
    select 
        card_number,
        current_balance,
        available_credit,
        credit_utilization_ratio
    from balances
    where rn = 1
)

select
    coalesce(ll.card_number, lb.card_number) as card_number,
    ll.credit_limit,
    lb.current_balance,
    lb.available_credit,
    lb.credit_utilization_ratio,
    case 
        when lb.credit_utilization_ratio < 0.3 then 'Low Utilization'
        when lb.credit_utilization_ratio < 0.7 then 'Medium Utilization'
        else 'High Utilization'
    end as utilization_category
from latest_limits ll
full outer join latest_balances lb on ll.card_number = lb.card_number

