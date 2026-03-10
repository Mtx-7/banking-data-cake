from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.operators.bash import BashOperator
from datetime import datetime, timedelta
import psycopg2
import csv

default_args = {
    'owner': 'data-engineer',
    'retries': 1,
    'retry_delay': timedelta(minutes=5),
}

DB_CONFIG = {
    'host': 'postgres',
    'database': 'banking_dw',
    'user': 'dataeng',
    'password': 'dataeng123',
    'port': 5432
}

def load_csv_to_bronze(**context):
    csv_file = '/opt/data/transactions.csv'

    conn = psycopg2.connect(**DB_CONFIG)
    cursor = conn.cursor()

    # Clear previous data
    cursor.execute('TRUNCATE TABLE bronze.raw_transactions')

    rows_loaded = 0
    with open(csv_file, 'r') as f:
        reader = csv.DictReader(f)
        for row in reader:
            cursor.execute('''
                INSERT INTO bronze.raw_transactions
                (transaction_id, customer_id, transaction_date,
                 amount, transaction_type, merchant_category,
                 status, branch_id, country_code,
                 _loaded_at, _source_file)
                VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,NOW(),%s)
            ''', (
                row['transaction_id'],
                row['customer_id'],
                row['transaction_date'],
                row['amount'],
                row['transaction_type'],
                row['merchant_category'],
                row['status'],
                row['branch_id'],
                row['country_code'],
                'transactions.csv'
            ))
            rows_loaded += 1

    conn.commit()
    cursor.close()
    conn.close()

    print(f'Loaded {rows_loaded} rows into bronze.raw_transactions')
    return rows_loaded


with DAG(
    dag_id='banking_data_pipeline',
    description='Banking pipeline: CSV → Bronze → Silver → Gold',
    default_args=default_args,
    start_date=datetime(2024, 1, 1),
    schedule_interval='0 6 * * *',
    catchup=False,
    tags=['banking', 'bronze'],
) as dag:

    # Task 1: CSV → Bronze
    task_load_csv = PythonOperator(
        task_id='load_csv_to_bronze',
        python_callable=load_csv_to_bronze,
    )

    # Task 2: Bronze → Silver
    task_dbt_silver = BashOperator(
        task_id='run_dbt_silver',
        bash_command='cd /opt/dbt && dbt run --select stg_transactions --profiles-dir /opt/dbt',
    )

    # Task 3: Silver → Gold
    task_dbt_gold = BashOperator(
        task_id='run_dbt_gold',
        bash_command='cd /opt/dbt && dbt run --select gold --profiles-dir /opt/dbt',
    )

    # Pipeline order
    task_load_csv >> task_dbt_silver >> task_dbt_gold