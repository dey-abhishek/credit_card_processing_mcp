"""
Script to generate synthetic/mocked credit card payment processing data
This script creates sample data for all the raw tables needed for the dbt pipeline
"""

import random
import pandas as pd
from datetime import datetime, timedelta
from faker import Faker

fake = Faker()

# Configuration
NUM_CARDS = 100
NUM_MERCHANTS = 50
NUM_TRANSACTIONS = 10000
NUM_STATEMENTS = 300
NUM_BALANCES = 500
NUM_PAYMENTS = 2000
NUM_FEES = 300
NUM_DISPUTES = 50
NUM_REFUNDS = 200
NUM_REVERSALS = 100
NUM_REWARDS = 500
NUM_INTEREST_RATES = 100
NUM_LIMITS = 100

START_DATE = datetime(2024, 1, 1)
END_DATE = datetime(2024, 12, 31)


def generate_card_number():
    """Generate a masked credit card number"""
    return f"****-****-****-{fake.random_int(min=1000, max=9999)}"


def generate_transactions():
    """Generate transaction data"""
    transactions = []
    transaction_types = ['sale', 'refund', 'reversal', 'authorization']
    statuses = ['approved', 'pending', 'failed', 'declined']
    
    for i in range(NUM_TRANSACTIONS):
        transactions.append({
            'transaction_id': f'TXN{str(i+1).zfill(8)}',
            'merchant_id': f'MERCH{random.randint(1, NUM_MERCHANTS)}',
            'card_number': generate_card_number(),
            'transaction_amount': round(random.uniform(10, 5000), 2),
            'transaction_date': fake.date_time_between(start_date=START_DATE, end_date=END_DATE),
            'transaction_type': random.choice(transaction_types),
            'status': random.choice(statuses),
            'currency_code': 'USD'
        })
    
    return pd.DataFrame(transactions)


def generate_statements():
    """Generate statement data"""
    statements = []
    
    for i in range(NUM_STATEMENTS):
        opening_balance = round(random.uniform(0, 10000), 2)
        closing_balance = round(opening_balance + random.uniform(-5000, 5000), 2)
        
        statements.append({
            'statement_id': f'STMT{str(i+1).zfill(8)}',
            'card_number': generate_card_number(),
            'statement_date': fake.date_between(start_date=START_DATE, end_date=END_DATE),
            'opening_balance': opening_balance,
            'closing_balance': closing_balance
        })
    
    return pd.DataFrame(statements)


def generate_balances():
    """Generate balance data"""
    balances = []
    
    for i in range(NUM_BALANCES):
        current_balance = round(random.uniform(0, 15000), 2)
        credit_limit = round(random.uniform(5000, 25000), 2)
        available_credit = max(0, credit_limit - current_balance)
        
        balances.append({
            'balance_id': f'BAL{str(i+1).zfill(8)}',
            'card_number': generate_card_number(),
            'balance_date': fake.date_time_between(start_date=START_DATE, end_date=END_DATE),
            'current_balance': current_balance,
            'available_credit': available_credit
        })
    
    return pd.DataFrame(balances)


def generate_limits():
    """Generate credit limit data"""
    limits = []
    
    for i in range(NUM_LIMITS):
        limits.append({
            'limit_id': f'LIM{str(i+1).zfill(8)}',
            'card_number': generate_card_number(),
            'credit_limit': round(random.uniform(5000, 25000), 2),
            'effective_date': fake.date_between(start_date=START_DATE, end_date=END_DATE)
        })
    
    return pd.DataFrame(limits)


def generate_rewards():
    """Generate rewards data"""
    rewards = []
    reward_types = ['cashback', 'points', 'miles', 'bonus']
    
    for i in range(NUM_REWARDS):
        rewards.append({
            'reward_id': f'REW{str(i+1).zfill(8)}',
            'card_number': generate_card_number(),
            'reward_points': random.randint(100, 10000),
            'reward_date': fake.date_between(start_date=START_DATE, end_date=END_DATE),
            'reward_type': random.choice(reward_types)
        })
    
    return pd.DataFrame(rewards)


def generate_interest_rates():
    """Generate interest rate data"""
    rates = []
    
    for i in range(NUM_INTEREST_RATES):
        rates.append({
            'rate_id': f'RATE{str(i+1).zfill(8)}',
            'card_number': generate_card_number(),
            'interest_rate': round(random.uniform(12.0, 28.0), 2),
            'effective_date': fake.date_between(start_date=START_DATE, end_date=END_DATE)
        })
    
    return pd.DataFrame(rates)


def generate_fees():
    """Generate fee data"""
    fees = []
    fee_types = ['late', 'annual', 'over_limit', 'cash_advance', 'foreign_transaction']
    
    for i in range(NUM_FEES):
        fees.append({
            'fee_id': f'FEE{str(i+1).zfill(8)}',
            'card_number': generate_card_number(),
            'fee_type': random.choice(fee_types),
            'fee_amount': round(random.uniform(25, 500), 2),
            'fee_date': fake.date_between(start_date=START_DATE, end_date=END_DATE)
        })
    
    return pd.DataFrame(fees)


def generate_payments():
    """Generate payment data"""
    payments = []
    payment_methods = ['ach', 'check', 'wire', 'online', 'auto_pay']
    
    for i in range(NUM_PAYMENTS):
        payments.append({
            'payment_id': f'PAY{str(i+1).zfill(8)}',
            'card_number': generate_card_number(),
            'payment_amount': round(random.uniform(100, 5000), 2),
            'payment_date': fake.date_time_between(start_date=START_DATE, end_date=END_DATE),
            'payment_method': random.choice(payment_methods)
        })
    
    return pd.DataFrame(payments)


def generate_disputes():
    """Generate dispute data"""
    disputes = []
    dispute_reasons = ['unauthorized', 'duplicate', 'incorrect_amount', 'goods_not_received', 'refund_not_received']
    dispute_statuses = ['open', 'closed', 'won', 'lost', 'pending']
    
    # Need to reference existing transactions
    transaction_ids = [f'TXN{str(i+1).zfill(8)}' for i in range(min(100, NUM_TRANSACTIONS))]
    
    for i in range(NUM_DISPUTES):
        disputes.append({
            'dispute_id': f'DSP{str(i+1).zfill(8)}',
            'transaction_id': random.choice(transaction_ids),
            'card_number': generate_card_number(),
            'dispute_reason': random.choice(dispute_reasons),
            'dispute_date': fake.date_between(start_date=START_DATE, end_date=END_DATE),
            'dispute_status': random.choice(dispute_statuses)
        })
    
    return pd.DataFrame(disputes)


def generate_returns():
    """Generate return data"""
    returns = []
    transaction_ids = [f'TXN{str(i+1).zfill(8)}' for i in range(min(100, NUM_TRANSACTIONS))]
    
    for i in range(200):  # NUM_RETURNS
        returns.append({
            'return_id': f'RET{str(i+1).zfill(8)}',
            'transaction_id': random.choice(transaction_ids),
            'return_amount': round(random.uniform(10, 1000), 2),
            'return_date': fake.date_between(start_date=START_DATE, end_date=END_DATE)
        })
    
    return pd.DataFrame(returns)


def generate_refunds():
    """Generate refund data"""
    refunds = []
    refund_reasons = ['customer_request', 'merchant_error', 'product_defect', 'cancellation']
    transaction_ids = [f'TXN{str(i+1).zfill(8)}' for i in range(min(100, NUM_TRANSACTIONS))]
    
    for i in range(NUM_REFUNDS):
        refunds.append({
            'refund_id': f'REF{str(i+1).zfill(8)}',
            'transaction_id': random.choice(transaction_ids),
            'refund_amount': round(random.uniform(10, 2000), 2),
            'refund_date': fake.date_between(start_date=START_DATE, end_date=END_DATE),
            'refund_reason': random.choice(refund_reasons)
        })
    
    return pd.DataFrame(refunds)


def generate_reversals():
    """Generate reversal data"""
    reversals = []
    reversal_reasons = ['timeout', 'system_error', 'network_error', 'authorization_failed']
    transaction_ids = [f'TXN{str(i+1).zfill(8)}' for i in range(min(100, NUM_TRANSACTIONS))]
    
    for i in range(NUM_REVERSALS):
        reversals.append({
            'reversal_id': f'REV{str(i+1).zfill(8)}',
            'transaction_id': random.choice(transaction_ids),
            'reversal_amount': round(random.uniform(10, 1500), 2),
            'reversal_date': fake.date_between(start_date=START_DATE, end_date=END_DATE),
            'reversal_reason': random.choice(reversal_reasons)
        })
    
    return pd.DataFrame(reversals)


def main():
    """Generate all mock data files"""
    print("Generating mock credit card payment processing data...")
    
    output_dir = "data/raw"
    import os
    os.makedirs(output_dir, exist_ok=True)
    
    # Generate all datasets
    print("Generating transactions...")
    transactions_df = generate_transactions()
    transactions_df.to_csv(f"{output_dir}/transactions.csv", index=False)
    
    print("Generating statements...")
    statements_df = generate_statements()
    statements_df.to_csv(f"{output_dir}/statements.csv", index=False)
    
    print("Generating balances...")
    balances_df = generate_balances()
    balances_df.to_csv(f"{output_dir}/balances.csv", index=False)
    
    print("Generating limits...")
    limits_df = generate_limits()
    limits_df.to_csv(f"{output_dir}/limits.csv", index=False)
    
    print("Generating rewards...")
    rewards_df = generate_rewards()
    rewards_df.to_csv(f"{output_dir}/rewards.csv", index=False)
    
    print("Generating interest rates...")
    interest_rates_df = generate_interest_rates()
    interest_rates_df.to_csv(f"{output_dir}/interest_rates.csv", index=False)
    
    print("Generating fees...")
    fees_df = generate_fees()
    fees_df.to_csv(f"{output_dir}/fees.csv", index=False)
    
    print("Generating payments...")
    payments_df = generate_payments()
    payments_df.to_csv(f"{output_dir}/payments.csv", index=False)
    
    print("Generating disputes...")
    disputes_df = generate_disputes()
    disputes_df.to_csv(f"{output_dir}/disputes.csv", index=False)
    
    print("Generating returns...")
    returns_df = generate_returns()
    returns_df.to_csv(f"{output_dir}/returns.csv", index=False)
    
    print("Generating refunds...")
    refunds_df = generate_refunds()
    refunds_df.to_csv(f"{output_dir}/refunds.csv", index=False)
    
    print("Generating reversals...")
    reversals_df = generate_reversals()
    reversals_df.to_csv(f"{output_dir}/reversals.csv", index=False)
    
    print(f"\nAll mock data files have been generated in {output_dir}/")
    print("You can now load these into your Databricks tables using:")
    print("  - Databricks UI (Upload data)")
    print("  - Databricks SQL (COPY INTO)")
    print("  - dbt seeds (if using dbt seeds)")


if __name__ == "__main__":
    main()

