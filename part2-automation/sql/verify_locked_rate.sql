-- Set :transfer_id to the ID returned by POST /transfers and :api_rate to
-- the precise lockedRate from that same response before running this query.
SELECT
    id AS transfer_id,
    locked_rate AS persisted_locked_rate,
    ROUND(:api_rate, 2) AS expected_persisted_rate,
    CASE
        WHEN ABS(locked_rate - ROUND(:api_rate, 2)) < 0.000001 THEN 1
        ELSE 0
    END AS rate_matches_api_rounding
FROM transfers
WHERE id = :transfer_id;
