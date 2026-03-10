
  
    

  create  table "banking_dw"."gold"."customer_risk__dbt_tmp"
  
  
    as
  
  (
    -- Gold Layer: Customer risk Scoring

WITH customer_stats AS (
    SELECT 
        customer_id,
        COUNT(*)                                    AS total_transactions,
        SUM(amount)                                 AS total_volume_mad,
        AVG(amount)                                 AS avg_transaction_mad,
        MAX(amount)                                 AS max_single_transaction,
        COUNT(CASE WHEN is_high_value THEN 1 END)   AS high_value_count,
        COUNT(DISTINCT merchant_category)           AS unique_categories,
        COUNT(DISTINCT transaction_date)            AS active_days

    FROM silver.stg_transactions
    GROUP BY customer_id
)

SELECT 
    customer_id,
    total_transactions,
    total_volume_mad,
    avg_transaction_mad,
    max_single_transaction,
    unique_categories,
    active_days,

    LEAST(100,
        (high_value_count*20) + 
        (CASE WHEN max_single_transaction > 200000 THEN 30 ELSE 0 END) +
        (CASE WHEN total_volume_mad > 500000 THEN 20 ELSE 0 END) +
        (CASE WHEN avg_transaction_mad > 50000 THEN 15 ELSE 0 END)
    ) AS risk_score,

    CASE
        WHEN high_value_count>=3 OR avg_transaction_mad > 200000 THEN 'HIGH'
        WHEN high_value_count>=1 OR avg_transaction_mad > 100000 THEN 'MEDIUM'
        ELSE 'LOW'
    END  AS risk_category,
    NOW() AS _processed_at

FROM customer_stats
ORDER BY risk_score DESC
  );
  