WITH first_success_tx AS (
    SELECT
        user_id,
        MIN(created_at) AS first_paid_at
    FROM "click super app".transactions
    WHERE status = 'success'
    GROUP BY user_id
),
steps_before_first_tx AS (
    SELECT
        e.user_id,
        COUNT(*) AS steps_to_first_payment
    FROM "click super app".events AS e
    INNER JOIN first_success_tx AS f
        ON e.user_id = f.user_id
    WHERE e.event_time <= f.first_paid_at
    GROUP BY e.user_id
),
tx_agg AS (
    SELECT
        user_id,
        COUNT(*) AS total_transactions,
        COUNT(*) FILTER (WHERE status = 'success') AS success_transactions,
        COUNT(*) FILTER (WHERE status = 'failed') AS failed_transactions,
        COALESCE(SUM(amount_uzs) FILTER (WHERE status = 'success'), 0) AS total_revenue
    FROM "click super app".transactions
    GROUP BY user_id
),
ev_agg AS (
    SELECT
        user_id,
        COUNT(*) FILTER (WHERE event_name = 'app_open') AS app_open_count,
        COUNT(*) FILTER (WHERE event_name = 'payment_page_open') AS payment_page_open_count,
        COUNT(*) FILTER (WHERE event_name IN ('app_open', 'payment_page_open')) AS total_events
    FROM "click super app".events
    GROUP BY user_id
)
SELECT
    ab.experiment_name,
    ab.variant,
    ab.assigned_at::date AS assigned_date,
    ab.user_id,
    u.region,
    u.os,
    u.age_group,
    u.gender,
    u.is_test_account,
    CASE WHEN COALESCE(t.success_transactions, 0) > 0 THEN 1 ELSE 0 END AS is_paying_user,
    COALESCE(t.total_transactions, 0) AS total_transactions,
    COALESCE(t.success_transactions, 0) AS success_transactions,
    COALESCE(t.failed_transactions, 0) AS failed_transactions,
    COALESCE(t.total_revenue, 0) AS total_revenue,
    COALESCE(e.app_open_count, 0) AS app_open_count,
    COALESCE(e.payment_page_open_count, 0) AS payment_page_open_count,
    COALESCE(e.total_events, 0) AS total_events,
    s.steps_to_first_payment
FROM "click super app".ab_assignments AS ab
LEFT JOIN "click super app".users AS u
    ON ab.user_id = u.user_id
LEFT JOIN tx_agg AS t
    ON ab.user_id = t.user_id
LEFT JOIN ev_agg AS e
    ON ab.user_id = e.user_id
LEFT JOIN steps_before_first_tx AS s
    ON ab.user_id = s.user_id
WHERE COALESCE(u.is_test_account, FALSE) = FALSE
