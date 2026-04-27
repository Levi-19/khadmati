# Database Schema (ERD)

This document contains the Entity Relationship Diagram (ERD) for the Tasker application database using Supabase.

```mermaid
erDiagram
    users {
        uuid id PK
        string display_name
        string primary_role
        jsonb roles
        string status
        string email
        int age
        string avatar_url
        timestamp last_seen_at
        timestamp created_at
        timestamp updated_at
    }

    worker_profiles {
        uuid user_id PK "FK to users"
        string bio
        string governorate
        string city
        string work_governorate
        string work_city
        int years_experience
        boolean is_available
        boolean is_online
        float avg_rating
        int completed_orders_count
        boolean activated_by_admin
        timestamp created_at
        timestamp updated_at
    }

    client_profiles {
        uuid user_id PK "FK to users"
        string default_governorate
        string default_city
        string default_address
        timestamp created_at
        timestamp updated_at
    }

    services {
        uuid id PK
        string name
        string category
        string description
        boolean is_active
        timestamp created_at
        timestamp updated_at
    }

    worker_services {
        uuid id PK
        uuid worker_user_id FK
        uuid service_id FK
        timestamp created_at
    }

    worker_areas {
        uuid id PK
        uuid worker_user_id FK
        string governorate
        string city
        timestamp created_at
    }

    worker_portfolio_items {
        uuid id PK
        uuid worker_user_id FK
        string title
        string description
        timestamp created_at
        timestamp updated_at
    }

    worker_portfolio_images {
        uuid id PK
        uuid portfolio_item_id FK
        string image_path
        int sort_order
        timestamp created_at
    }

    orders {
        uuid id PK
        string order_no
        uuid client_id FK
        uuid worker_id FK
        uuid service_id FK
        string service_name
        string title
        string description
        string location_text
        float location_lat
        float location_lng
        timestamp scheduled_start_at
        timestamp scheduled_end_at
        string status
        string status_reason
        float estimated_price
        float final_price
        string currency
        uuid cancelled_by FK
        timestamp cancelled_at
        timestamp completed_at
        timestamp closed_at
        timestamp created_at
        timestamp updated_at
    }

    order_status_history {
        uuid id PK
        uuid order_id FK
        string from_status
        string to_status
        uuid changed_by_user_id FK
        uuid changed_by_admin_id
        string reason
        jsonb metadata
        timestamp created_at
    }

    reviews {
        uuid id PK
        uuid order_id FK
        uuid client_id FK
        uuid worker_id FK
        float rating
        string comment
        timestamp created_at
    }

    conversations {
        uuid id PK
        string type
        uuid order_id FK
        uuid last_message_id FK
        timestamp created_at
        timestamp updated_at
    }

    conversation_participants {
        uuid id PK
        uuid conversation_id FK
        uuid user_id FK
        timestamp created_at
    }

    messages {
        uuid id PK
        uuid conversation_id FK
        uuid sender_id FK
        uuid receiver_id FK
        string type
        string body
        string attachment_url
        boolean is_read
        timestamp read_at
        timestamp created_at
    }

    notifications {
        uuid id PK
        uuid recipient_user_id FK
        uuid sender_user_id FK
        string type
        string title
        string body
        uuid related_order_id FK
        uuid related_conversation_id FK
        boolean is_read
        timestamp read_at
        timestamp created_at
    }

    users ||--o| worker_profiles : "has"
    users ||--o| client_profiles : "has"
    
    worker_profiles ||--o{ worker_services : "provides"
    services ||--o{ worker_services : "offered_as"
    
    worker_profiles ||--o{ worker_areas : "covers"
    
    worker_profiles ||--o{ worker_portfolio_items : "owns"
    worker_portfolio_items ||--o{ worker_portfolio_images : "contains"
    
    client_profiles ||--o{ orders : "places"
    worker_profiles ||--o{ orders : "receives"
    services ||--o{ orders : "for_service"
    
    orders ||--o{ order_status_history : "tracks"
    orders ||--o| reviews : "receives"
    
    orders ||--o| conversations : "discusses"
    conversations ||--o{ conversation_participants : "has"
    users ||--o{ conversation_participants : "joins"
    
    conversations ||--o{ messages : "contains"
    users ||--o{ messages : "sends"
    
    users ||--o{ notifications : "receives"
```
