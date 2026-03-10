-- Create schema for Database
CREATE SCHEMA IF NOT EXISTS bronze;
CREATE SCHEMA IF NOT EXISTS silver;
CREATE SCHEMA IF NOT EXISTS gold;

-- Create a Tables " layered Medallion"
CREATE TABLE IF NOT EXISTS bronze.raw_transactions (
    transaction_id       VARCHAR(50),
    customer_id          VARCHAR(50),
    transaction_date     VARCHAR(20),
    amount               VARCHAR(20),
    transaction_type     VARCHAR(20),
    merchant_category    VARCHAR(50),
    status               VARCHAR(20),
    branch_id            VARCHAR(20),
    country_code         VARCHAR(10),
    _loaded_at           TIMESTAMP DEFAULT NOW(),
    _source_file         VARCHAR(255)
);



