# Khadamati Schema Contract

This document is the final data-modeling handoff for the `Khadamati` project.
It is intended for the engineer who will implement the backend on Supabase.

The two Flutter apps are now aligned around the same domain direction:
- User/Worker/Client app (`Tasker`)
- Admin app (`untitled300`)

## Identity rules

- Authentication identity: `email`
- Passwords belong to `Supabase Auth`, not app tables
- Public app data belongs to relational tables
- Admin, client, and worker all originate from the same `users` table

## Core relational entities

### 1. `users`
- `id`
- `display_name`
- `primary_role`
- `roles`
- `status`
- `email`
- `age`
- `avatar_url`
- `last_seen_at`
- `created_at`
- `updated_at`

### 2. `client_profiles`
- `user_id`
- `default_governorate`
- `default_city`
- `default_address`
- `created_at`
- `updated_at`

### 3. `worker_profiles`
- `user_id`
- `bio`
- `governorate`
- `city`
- `work_governorate`
- `work_city`
- `years_experience`
- `is_available`
- `is_online`
- `avg_rating`
- `completed_orders_count`
- `activated_by_admin`
- `created_at`
- `updated_at`

### 4. `services`
- `id`
- `name`
- `category`
- `description`
- `is_active`
- `created_at`
- `updated_at`

### 5. `worker_services`
- `id`
- `worker_user_id`
- `service_id`
- `created_at`

### 6. `worker_areas`
- `id`
- `worker_user_id`
- `governorate`
- `city`
- `created_at`

### 7. `orders`
- `id`
- `order_no`
- `client_id`
- `worker_id`
- `service_id`
- `service_name`
- `title`
- `description`
- `location_text`
- `location_lat`
- `location_lng`
- `scheduled_start_at`
- `scheduled_end_at`
- `status`
- `status_reason`
- `estimated_price`
- `final_price`
- `currency`
- `cancelled_by`
- `cancelled_at`
- `completed_at`
- `closed_at`
- `created_at`
- `updated_at`

### 8. `order_status_history`
- `id`
- `order_id`
- `from_status`
- `to_status`
- `changed_by_user_id`
- `changed_by_admin_id`
- `reason`
- `metadata`
- `created_at`

### 9. `conversations`
- `id`
- `type`
- `order_id`
- `last_message_id`
- `created_at`
- `updated_at`

### 10. `conversation_participants`
- `id`
- `conversation_id`
- `user_id`
- `created_at`

### 11. `messages`
- `id`
- `conversation_id`
- `sender_id`
- `receiver_id`
- `type`
- `body`
- `attachment_url`
- `is_read`
- `read_at`
- `created_at`

### 12. `notifications`
- `id`
- `recipient_user_id`
- `sender_user_id`
- `type`
- `title`
- `body`
- `related_order_id`
- `related_conversation_id`
- `is_read`
- `read_at`
- `created_at`

### 13. `reviews`
- `id`
- `order_id`
- `client_id`
- `worker_id`
- `rating`
- `comment`
- `created_at`

### 14. `worker_portfolio_items`
- `id`
- `worker_user_id`
- `title`
- `description`
- `created_at`
- `updated_at`

### 15. `worker_portfolio_images`
- `id`
- `portfolio_item_id`
- `image_path`
- `sort_order`
- `created_at`

### 16. `audit_logs`
- `id`
- `admin_user_id`
- `action_type`
- `target_type`
- `target_id`
- `reason`
- `metadata`
- `created_at`

## Status of normalization

Already normalized in code:
- `servicesOffered -> services + worker_services`
- `workAreas -> worker_areas`
- `participantIds -> conversation_participants`
- `imagePaths -> worker_portfolio_images`

Intentional current decision:
- The profession/service catalog lives in `services`
- Worker selections live in `worker_services`
- Categories come from `services.category` (no separate categories table for now)

## Admin-specific notes

- Admin does not have a separate user source anymore in the schema direction
- Admin reads and updates the same `users`, `worker_profiles`, `orders`, `services`, and `audit_logs`
- Service management in admin should map to the same `services` table (including category)

## ERD

```mermaid
erDiagram
  USERS {
    uuid id PK
    text display_name
    text primary_role
    text[] roles
    text status
    text email
    int age
    text avatar_url
    timestamptz last_seen_at
    timestamptz created_at
    timestamptz updated_at
  }

  CLIENT_PROFILES {
    uuid user_id PK, FK
    text default_governorate
    text default_city
    text default_address
    timestamptz created_at
    timestamptz updated_at
  }

  WORKER_PROFILES {
    uuid user_id PK, FK
    text bio
    text governorate
    text city
    text work_governorate
    text work_city
    int years_experience
    bool is_available
    bool is_online
    numeric avg_rating
    int completed_orders_count
    bool activated_by_admin
    timestamptz created_at
    timestamptz updated_at
  }

  SERVICES {
    uuid id PK
    text name
    text category
    text description
    bool is_active
    timestamptz created_at
    timestamptz updated_at
  }

  WORKER_SERVICES {
    uuid id PK
    uuid worker_user_id FK
    uuid service_id FK
    timestamptz created_at
  }

  WORKER_AREAS {
    uuid id PK
    uuid worker_user_id FK
    text governorate
    text city
    timestamptz created_at
  }

  ORDERS {
    uuid id PK
    text order_no
    uuid client_id FK
    uuid worker_id FK
    uuid service_id FK
    text service_name
    text title
    text description
    text location_text
    float location_lat
    float location_lng
    timestamptz scheduled_start_at
    timestamptz scheduled_end_at
    text status
    text status_reason
    numeric estimated_price
    numeric final_price
    text currency
    text cancelled_by
    timestamptz cancelled_at
    timestamptz completed_at
    timestamptz closed_at
    timestamptz created_at
    timestamptz updated_at
  }

  ORDER_STATUS_HISTORY {
    uuid id PK
    uuid order_id FK
    text from_status
    text to_status
    uuid changed_by_user_id FK
    uuid changed_by_admin_id FK
    text reason
    jsonb metadata
    timestamptz created_at
  }

  CONVERSATIONS {
    uuid id PK
    text type
    uuid order_id FK
    uuid last_message_id
    timestamptz created_at
    timestamptz updated_at
  }

  CONVERSATION_PARTICIPANTS {
    uuid id PK
    uuid conversation_id FK
    uuid user_id FK
    timestamptz created_at
  }

  MESSAGES {
    uuid id PK
    uuid conversation_id FK
    uuid sender_id FK
    uuid receiver_id FK
    text type
    text body
    text attachment_url
    bool is_read
    timestamptz read_at
    timestamptz created_at
  }

  NOTIFICATIONS {
    uuid id PK
    uuid recipient_user_id FK
    uuid sender_user_id FK
    text type
    text title
    text body
    uuid related_order_id FK
    uuid related_conversation_id FK
    bool is_read
    timestamptz read_at
    timestamptz created_at
  }

  REVIEWS {
    uuid id PK
    uuid order_id FK
    uuid client_id FK
    uuid worker_id FK
    float rating
    text comment
    timestamptz created_at
  }

  WORKER_PORTFOLIO_ITEMS {
    uuid id PK
    uuid worker_user_id FK
    text title
    text description
    timestamptz created_at
    timestamptz updated_at
  }

  WORKER_PORTFOLIO_IMAGES {
    uuid id PK
    uuid portfolio_item_id FK
    text image_path
    int sort_order
    timestamptz created_at
  }

  AUDIT_LOGS {
    uuid id PK
    uuid admin_user_id FK
    text action_type
    text target_type
    uuid target_id
    text reason
    jsonb metadata
    timestamptz created_at
  }

  USERS ||--o| CLIENT_PROFILES : has
  USERS ||--o| WORKER_PROFILES : has
  USERS ||--o{ WORKER_SERVICES : selects
  SERVICES ||--o{ WORKER_SERVICES : assigned
  USERS ||--o{ WORKER_AREAS : serves
  USERS ||--o{ ORDERS : creates_as_client
  USERS ||--o{ ORDERS : assigned_as_worker
  SERVICES ||--o{ ORDERS : requested_in
  ORDERS ||--o{ ORDER_STATUS_HISTORY : tracks
  ORDERS ||--o{ CONVERSATIONS : attached_to
  CONVERSATIONS ||--o{ CONVERSATION_PARTICIPANTS : has
  USERS ||--o{ CONVERSATION_PARTICIPANTS : joins
  CONVERSATIONS ||--o{ MESSAGES : contains
  USERS ||--o{ MESSAGES : sends
  USERS ||--o{ NOTIFICATIONS : receives
  ORDERS ||--o| REVIEWS : ends_with
  USERS ||--o{ WORKER_PORTFOLIO_ITEMS : owns
  WORKER_PORTFOLIO_ITEMS ||--o{ WORKER_PORTFOLIO_IMAGES : contains
  USERS ||--o{ AUDIT_LOGS : performs_as_admin
```
