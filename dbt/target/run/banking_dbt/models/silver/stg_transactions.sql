
  
    

  create  table "banking_dw"."silver"."stg_transactions__dbt_tmp"
  
  
    as
  
  (
    -- Silver Layer: Clean and validate raw transactions

WITH raw AS (
    SELECT * FROM bronze.raw_transactions
),

deduplicated AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY transaction_id
            ORDER BY _loaded_at ASC
        ) AS row_num
    FROM raw
),

cleaned AS (
    SELECT
        transaction_id,
        customer_id,
        CAST(transaction_date AS DATE)        AS transaction_date,
        CAST(amount AS DECIMAL(15,2))         AS amount,
        UPPER(TRIM(transaction_type))         AS transaction_type,
        UPPER(TRIM(merchant_category))        AS merchant_category,
        UPPER(TRIM(status))                   AS status,
        branch_id,
        country_code,
        _loaded_at,

        CASE
            WHEN CAST(amount AS DECIMAL) > 100000 THEN TRUE
            ELSE FALSE
        END AS is_high_value

    FROM deduplicated
    WHERE row_num = 1
      AND CAST(amount AS DECIMAL) > 0
      AND UPPER(status) != 'FAILED'
)

SELECT * FROM cleaned
  );
  