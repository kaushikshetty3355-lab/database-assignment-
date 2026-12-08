USE ott_platform;

CALL sp_register_user('Test User', 'test.user@example.com', SHA2('Test@1234', 256), '9000000001');
SELECT user_id INTO @test_user_id FROM users WHERE email = 'test.user@example.com';

UPDATE users
SET full_name = 'Test User Updated', phone = '9000000002'
WHERE user_id = @test_user_id;

CALL sp_register_user('Delete Me', 'delete.me@example.com', SHA2('Delete@1234', 256), '9000000003');
DELETE FROM users WHERE email = 'delete.me@example.com';

SELECT user_id, full_name, email, phone, status, created_at
FROM users
ORDER BY user_id;

SELECT COUNT(*) > 0 AS email_already_exists
FROM users
WHERE email = 'aarav.sharma@example.com';

SELECT COUNT(*) AS total_users FROM users;

CALL sp_add_content('Test Movie', 'A movie used for testing.', 2026, 'Movie', 'U', 'English', 100, 7.5);
SELECT content_id INTO @test_content_id
FROM content
WHERE title = 'Test Movie'
ORDER BY content_id DESC
LIMIT 1;

UPDATE content
SET title = 'Test Movie (Updated)', rating = 8.3
WHERE content_id = @test_content_id;

DELETE FROM content WHERE content_id = @test_content_id;

SELECT content_id, title, content_type, release_year, rating
FROM content
ORDER BY rating DESC, title ASC;

SELECT * FROM vw_high_rated_content;

SELECT content_id, title, release_year
FROM content
WHERE release_year > (SELECT release_year FROM content WHERE title = 'Monsoon Melodies')
ORDER BY release_year;

SELECT content_id, title, release_year
FROM content
WHERE content_id IN (SELECT content_id FROM content WHERE release_year > 2020)
ORDER BY release_year;

CALL sp_add_plan('Family Pack', 999.00, 30, '4K');

UPDATE subscription_plans
SET price = 899.00, video_quality = '4K HDR'
WHERE plan_name = 'Family Pack';

SELECT COUNT(*) AS total_plans FROM subscription_plans;

CALL sp_add_subscription(@test_user_id, 3);
SELECT subscription_id INTO @test_sub_id
FROM user_subscriptions
WHERE user_id = @test_user_id
ORDER BY subscription_id DESC
LIMIT 1;

SELECT u.user_id, u.full_name, s.subscription_id, p.plan_name,
       s.start_date, s.end_date, s.status
FROM users u
JOIN user_subscriptions s ON s.user_id = u.user_id
JOIN subscription_plans p ON p.plan_id = s.plan_id
WHERE u.user_id = 4;

SELECT DISTINCT u.user_id, u.full_name, u.email, p.plan_name, s.end_date
FROM users u
JOIN user_subscriptions s ON s.user_id = u.user_id
JOIN subscription_plans p ON p.plan_id = s.plan_id
WHERE s.status = 'ACTIVE'
  AND s.end_date >= CURDATE()
ORDER BY u.user_id;

SELECT p.plan_id, p.plan_name, COUNT(DISTINCT s.user_id) AS total_users
FROM subscription_plans p
LEFT JOIN user_subscriptions s ON s.plan_id = p.plan_id
GROUP BY p.plan_id, p.plan_name
ORDER BY total_users DESC;

SELECT p.plan_id, p.plan_name, COUNT(DISTINCT s.user_id) AS total_users
FROM user_subscriptions s
JOIN subscription_plans p ON p.plan_id = s.plan_id
GROUP BY p.plan_id, p.plan_name
HAVING COUNT(DISTINCT s.user_id) > 10;

SELECT fn_check_subscription_status(1)     AS sub_1_status,
       fn_check_subscription_status(4)     AS sub_4_status,
       fn_check_subscription_status(8)     AS sub_8_status,
       fn_check_subscription_status(99999) AS sub_unknown;

SELECT subscription_id, user_id, fn_check_subscription_status(subscription_id) AS current_status
FROM user_subscriptions;

CALL sp_add_watch_history(@test_user_id, 1, 45);

SELECT u.user_id, u.full_name, w.history_id, w.content_id, w.watch_time, w.watched_at
FROM users u
JOIN watch_history w ON w.user_id = u.user_id
WHERE u.user_id = 1
ORDER BY w.watched_at DESC;

SELECT content_id, COUNT(*) AS total_views
FROM watch_history
GROUP BY content_id
ORDER BY content_id;

SELECT c.content_id, c.title, COUNT(*) AS total_views
FROM watch_history w
JOIN content c ON c.content_id = w.content_id
GROUP BY c.content_id, c.title
ORDER BY total_views DESC
LIMIT 1;

SELECT u.full_name, c.title, c.content_type, w.watch_time, w.watched_at
FROM watch_history w
JOIN users   u ON u.user_id    = w.user_id
JOIN content c ON c.content_id = w.content_id
ORDER BY w.watched_at DESC;

CALL sp_record_payment(@test_user_id, @test_sub_id, 499.00, 'UPI', 'SUCCESS');

SELECT pay.payment_id, u.full_name, pl.plan_name, pay.amount,
       pay.payment_method, pay.payment_status, pay.payment_date
FROM payments pay
JOIN user_subscriptions s  ON s.subscription_id = pay.subscription_id
JOIN subscription_plans pl ON pl.plan_id        = s.plan_id
JOIN users u               ON u.user_id         = pay.user_id
ORDER BY pay.payment_date DESC;

SELECT fn_get_total_revenue() AS total_revenue;

SELECT pl.plan_id, pl.plan_name, COALESCE(SUM(pay.amount), 0) AS plan_revenue
FROM subscription_plans pl
LEFT JOIN user_subscriptions s ON s.plan_id = pl.plan_id
LEFT JOIN payments pay         ON pay.subscription_id = s.subscription_id
                              AND pay.payment_status = 'SUCCESS'
GROUP BY pl.plan_id, pl.plan_name
ORDER BY plan_revenue DESC;

SELECT DISTINCT u.user_id, u.full_name, pay.amount
FROM payments pay
JOIN users u ON u.user_id = pay.user_id
WHERE pay.payment_status = 'SUCCESS'
  AND pay.amount > (SELECT AVG(amount) FROM payments WHERE payment_status = 'SUCCESS')
ORDER BY pay.amount DESC;

SELECT * FROM vw_high_rated_content;
SELECT * FROM vw_user_subscription_details ORDER BY user_id, subscription_id;
SELECT * FROM vw_revenue_summary;

CALL sp_cancel_subscription(@test_sub_id);

SELECT fn_count_user_subscriptions(4) AS subscriptions_of_user_4;
SELECT fn_get_total_views(4) AS views_of_content_4;

DELETE FROM payments           WHERE user_id = @test_user_id;
DELETE FROM user_subscriptions WHERE user_id = @test_user_id;
DELETE FROM users              WHERE user_id = @test_user_id;
DELETE FROM subscription_plans WHERE plan_name = 'Family Pack';
