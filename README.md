# OTT Streaming Platform – Backend SQL System

A MySQL 8.0+ relational database backend implementing the **OTT Streaming Platform Software Requirement Specification (SRS)**.

## Tech Stack

- **Database:** MySQL 8.0.16+ (required for enforced `CHECK` constraints)

## Project Structure

| File | Description |
| :--- | :--- |
| `01_schema.sql` | Creates the `ott_platform` database, 8 tables, constraints, and indexes |
| `02_sample_data.sql` | Inserts sample data for users, plans, genres, content, subscriptions, payments, and watch history |
| `03_functions_procedures_views.sql` | Creates 4 stored functions, 7 stored procedures, and 3 views |
| `04_module_queries.sql` | Re-runnable module queries covering SRS Sections 3–11 |

## Database Schema (8 Tables)

- `users`
- `subscription_plans`
- `user_subscriptions`
- `content`
- `genres`
- `content_genre`
- `watch_history`
- `payments`

## Stored Routines & Views

- **Views (3):** `vw_high_rated_content`, `vw_user_subscription_details`, `vw_revenue_summary`
- **Stored Procedures (7):** `sp_register_user`, `sp_add_content`, `sp_add_plan`, `sp_add_subscription`, `sp_add_watch_history`, `sp_record_payment`, `sp_cancel_subscription`
- **Functions (4):** `fn_get_total_revenue`, `fn_count_user_subscriptions`, `fn_check_subscription_status`, `fn_get_total_views`

## How to Run

Execute the scripts in order using the MySQL CLI or MySQL Workbench:

```bash
mysql -u root -p < 01_schema.sql
mysql -u root -p < 02_sample_data.sql
mysql -u root -p < 03_functions_procedures_views.sql
mysql -u root -p < 04_module_queries.sql
```

> `04_module_queries.sql` automatically cleans up the test records it creates at the end so it can be re-run safely.

## Sample Data Notes

- All 12 sample users use the password `Password@123` (stored as a SHA-256 hash).
- `content.rating` (`0.0`–`10.0`) is included to support rating-based sorting and `vw_high_rated_content` (`rating >= 8.0`).
- Revenue calculations include only payments with `payment_status = 'SUCCESS'`.
