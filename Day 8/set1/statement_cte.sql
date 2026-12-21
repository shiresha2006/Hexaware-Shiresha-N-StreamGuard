USE BankTransferDB;

WITH MonthlyStatement AS (
    SELECT t.account_id,
           a.holder_name,
           t.txn_id,
           t.txn_date,
           t.txn_type,
           t.amount,
           t.balance_after,
           t.description
    FROM transactions t
    INNER JOIN accounts a ON t.account_id = a.account_id
    WHERE t.txn_date >= '2026-12-01'
      AND t.txn_date <  '2027-01-01'
)
SELECT account_id,
       holder_name,
       ROW_NUMBER() OVER (PARTITION BY account_id ORDER BY txn_date, txn_id) AS row_num,
       txn_date,
       txn_type,
       amount,
       COALESCE(
           LAG(balance_after) OVER (PARTITION BY account_id ORDER BY txn_date, txn_id),
           0.00
       ) AS previous_balance,
       balance_after AS closing_balance,
       description
FROM MonthlyStatement
ORDER BY account_id, row_num;