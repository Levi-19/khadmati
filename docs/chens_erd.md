# Chen's ERD 

This diagram represents the database schema using Chen's notation style via Mermaid.js flowcharts.

```mermaid
graph TD
    %% Entities (Rectangles)
    User[Users]
    Worker[Worker_Profiles]
    Client[Client_Profiles]
    Service[Services]
    Order[Orders]
    Review[Reviews]
    Conversation[Conversations]
    Message[Messages]
    Notification[Notifications]
    Portfolio[Portfolio_Items]

    %% Relationships (Diamonds)
    HasWP{Has Worker Profile}
    HasCP{Has Client Profile}
    Provides{Provides Service}
    Places{Places}
    ReceivesOrder{Receives}
    OrderService{Includes}
    HasReview{Has Review}
    OrderConv{Has Chat}
    HasMsg{Contains}
    SendMsg{Sends}
    ReceiveNotif{Receives Notif}
    HasPortfolio{Owns}

    %% Connect Entities to Relationships
    User ---|1| HasWP ---|0..1| Worker
    User ---|1| HasCP ---|0..1| Client
    
    Worker ---|1| Provides ---|M| Service
    Worker ---|1| HasPortfolio ---|M| Portfolio

    Client ---|1| Places ---|M| Order
    Worker ---|1| ReceivesOrder ---|M| Order
    Service ---|1| OrderService ---|M| Order

    Order ---|1| HasReview ---|0..1| Review
    Client ---|1| HasReview
    Worker ---|1| HasReview

    Order ---|1| OrderConv ---|0..1| Conversation
    Conversation ---|1| HasMsg ---|M| Message
    
    User ---|1| SendMsg ---|M| Message
    User ---|1| ReceiveNotif ---|M| Notification

    %% Key Attributes (Ellipses)
    
    %% Users
    A_U_ID([id])
    A_U_Name([display_name])
    A_U_Role([primary_role])
    User --- A_U_ID
    User --- A_U_Name
    User --- A_U_Role
    
    %% Worker
    A_W_ID([user_id])
    A_W_Bio([bio])
    A_W_Exp([years_experience])
    A_W_Rating([avg_rating])
    Worker --- A_W_ID
    Worker --- A_W_Bio
    Worker --- A_W_Exp
    Worker --- A_W_Rating

    %% Client
    A_C_ID([user_id])
    A_C_Gov([default_governorate])
    Client --- A_C_ID
    Client --- A_C_Gov

    %% Service
    A_S_ID([id])
    A_S_Name([name])
    A_S_Cat([category])
    Service --- A_S_ID
    Service --- A_S_Name
    Service --- A_S_Cat

    %% Order
    A_O_ID([id])
    A_O_No([order_no])
    A_O_Status([status])
    A_O_Price([final_price])
    Order --- A_O_ID
    Order --- A_O_No
    Order --- A_O_Status
    Order --- A_O_Price
    
    %% Review
    A_R_ID([id])
    A_R_Rating([rating])
    A_R_Comment([comment])
    Review --- A_R_ID
    Review --- A_R_Rating
    Review --- A_R_Comment
    
    %% Conversation & Messages
    A_Conv_ID([id])
    A_Conv_Type([type])
    Conversation --- A_Conv_ID
    Conversation --- A_Conv_Type
    
    A_M_ID([id])
    A_M_Body([body])
    Message --- A_M_ID
    Message --- A_M_Body

    %% Notifications
    A_N_ID([id])
    A_N_Title([title])
    Notification --- A_N_ID
    Notification --- A_N_Title

```
