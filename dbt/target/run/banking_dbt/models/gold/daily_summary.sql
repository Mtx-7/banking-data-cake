
  
    

  create  table "banking_dw"."gold"."daily_summary__dbt_tmp"
  
  
    as
  
  (
    -- Gold Layer: Daily transaction summary

SELECT
    transaction_date,
    branch_id,
    merchant_category,
    COUNT(*)                                        AS total_transactions,
    COUNT(CASE WHEN transaction_type = 'DEBIT'  THEN 1 END) AS debit_count,
    COUNT(CASE WHEN transaction_type = 'CREDIT' THEN 1 END) AS credit_count,
    SUM(amount)                                     AS total_amount_mad,
    AVG(amount)                                     AS avg_amount_mad,
    MAX(amount)                                     AS max_amount_mad,
    COUNT(CASE WHEN is_high_value THEN 1 END)       AS high_value_count,
    NOW()                                           AS _processed_at
FROM silver.stg_transactions
GROUP BY 1, 2, 3
ORDER BY 1 DESC
  );
  