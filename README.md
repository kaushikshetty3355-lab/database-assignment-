# OTT Streaming Platform - Backend (MySQL)

MySQL 8.0+ backend database implementation for the OTT Streaming Platform SRS.

## Tech

- MySQL 8.0.16+ (`utf8mb4`, enforced `CHECK` constraints)

## Project structure

| File | Description |
| :--- | :--- |
| `01_schema.sql` | Database creation, all 8 tables, primary/foreign keys, `UNIQUE`/`CHECK` constraints, and indexes |
| `02_sample_data.sql` | Sample dataset (12 users, 4 plans, 7 genres, 10 content items, 15 subscriptions, 15 payments, 20 watch history records) |
| `03_functions_procedures_views.sql` | 4 functions, 7 stored procedures, and 3 views |
| `04_module_queries.sql` | Re-runnable verification queries for SRS Sections 3 to 11 |

## How to run

```bash
mysql -u root -p < 01_schema.sql
mysql -u root -p < 02_sample_data.sql
mysql -u root -p < 03_functions_procedures_views.sql
mysql -u root -p < 04_module_queries.sql
```

## ER diagram

```mermaid
erDiagram
    users {
        int user_id PK
        varchar full_name
        varchar email UK
        varchar password
        varchar phone UK
        datetime created_at
        varchar status
    }

    subscription_plans {
        int plan_id PK
        varchar plan_name UK
        decimal price
        int duration_days
        varchar video_quality
    }

    user_subscriptions {
        int subscription_id PK
        int user_id FK
        int plan_id FK
        date start_date
        date end_date
        varchar status
    }

    content {
        int content_id PK
        varchar title
        text description
        int release_year
        varchar content_type
        varchar age_rating
        varchar language
        int duration_minutes
        decimal rating
        datetime created_at
    }

    genres {
        int genre_id PK
        varchar genre_name UK
    }

    content_genre {
        int content_id PK,FK
        int genre_id PK,FK
    }

    watch_history {
        int history_id PK
        int user_id FK
        int content_id FK
        int watch_time
        datetime watched_at
    }

    payments {
        int payment_id PK
        int user_id FK
        int subscription_id FK
        decimal amount
        varchar payment_method
        varchar payment_status
        datetime payment_date
    }

    users ||--o{ user_subscriptions : "has"
    subscription_plans ||--o{ user_subscriptions : "includes"
    users ||--o{ payments : "makes"
    user_subscriptions ||--o{ payments : "billed_for"
    users ||--o{ watch_history : "logs"
    content ||--o{ watch_history : "watched_in"
    content ||--o{ content_genre : "tagged_with"
    genres ||--o{ content_genre : "categorizes"
```

## SRS coverage

| Section | Requirement | Implementation |
| :--- | :--- | :--- |
| 2 | 8 tables | `users`, `subscription_plans`, `user_subscriptions`, `content`, `genres`, `content_genre`, `watch_history`, `payments` |
| 3 | Add, update, delete, fetch users, duplicate email, count | `sp_register_user`, queries 3.1 to 3.6 |
| 4 | Add, update, delete content, sort by rating, high-rated view, subquery | `sp_add_content`, `vw_high_rated_content`, queries 4.1 to 4.6 |
| 5 | Add, update plan, count plans, unique plan name | `sp_add_plan`, queries 5.1 to 5.4 |
| 6 | Assign subscription, JOINs, GROUP BY, HAVING, status function | `sp_add_subscription`, `fn_check_subscription_status`, queries 6.1 to 6.6 |
| 7 | Insert watch record, history JOINs, views per content, most watched | `sp_add_watch_history`, `fn_get_total_views`, queries 7.1 to 7.5 |
| 8 | Record payment, history, total revenue, revenue per plan, above-average payers | `sp_record_payment`, `fn_get_total_revenue`, queries 8.1 to 8.5 |
| 9 | 3 views | `vw_high_rated_content`, `vw_user_subscription_details`, `vw_revenue_summary` |
| 10 | 5 stored procedures | register user, add subscription, add watch history, record payment, cancel subscription |
| 11 | 4 functions | total revenue, count user subscriptions, check subscription status, total views |
| 12 | Data integrity | PKs, FKs, UNIQUE, CHECK, validation with SIGNAL, transactions with rollback |

## Design decisions and deviations from the SRS

- `rating` column added to `content`. The SRS asks for "sort by rating" and a "high-rated" view but has no `rating` column. High-rated means `rating >= 8.0`.
- Table names. The SRS mixes `Subscriptions` and `USER_SUBSCRIPTIONS`. This project uses `users` and `user_subscriptions`.
- `AUTO_INCREMENT` primary keys, so procedures can insert rows without supplying IDs.
- `content_genre` uses a composite primary key `(content_id, genre_id)`.
- Foreign key rules (orphan prevention):
  - `payments` and `user_subscriptions` use `ON DELETE RESTRICT`, so financial and subscription records cannot be lost. To remove a user who has them, set `status = 'INACTIVE'` instead of deleting.
  - `watch_history` and `content_genre` use `ON DELETE CASCADE`.
- Active subscription means `status = 'ACTIVE'` and `end_date >= CURDATE()`. `fn_check_subscription_status` returns `ACTIVE`, `EXPIRED`, `CANCELLED` or `NOT FOUND`.
- Revenue counts only payments with status `SUCCESS` (failed and refunded payments are excluded).
- Passwords. Sample data uses `SHA2()` for demonstration. A real application should hash with `bcrypt` or `argon2` in the application layer and pass the hash to `sp_register_user`.
- `watch_time` is stored in minutes.

## Test accounts

All sample users share the password `Password@123` (stored as a SHA-256 hash).
