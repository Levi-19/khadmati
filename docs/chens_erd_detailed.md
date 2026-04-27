# Detailed Chen's ERD

This diagram mimics the visual style requested (Chen's notation with colored entities, attributes as ovals, and relationships as diamonds) using Mermaid.js.

```mermaid
graph TD
    %% Styling to match the requested image colors
    classDef entity fill:#b3d4ff,stroke:#333,stroke-width:1px
    classDef attribute fill:#e6f9ff,stroke:#333,stroke-width:1px
    classDef relationship fill:#008060,stroke:#333,stroke-width:1px,color:#fff

    %% ================= ENTITIES =================
    User[Users]:::entity
    Worker[Worker_Profiles]:::entity
    Client[Client_Profiles]:::entity
    Service[Services]:::entity
    Order[Orders]:::entity
    Review[Reviews]:::entity
    Chat[Conversations]:::entity
    Message[Messages]:::entity
    Notif[Notifications]:::entity

    %% ================= RELATIONSHIPS =================
    R_HasWorker{Has}:::relationship
    R_HasClient{Has}:::relationship
    R_Provides{Provides}:::relationship
    R_Places{Places}:::relationship
    R_Receives{Receives}:::relationship
    R_ForService{Includes}:::relationship
    R_HasReview{Gets}:::relationship
    R_HasChat{Discusses}:::relationship
    R_HasMsg{Contains}:::relationship
    R_Sends{Sends}:::relationship
    R_Notifies{Notifies}:::relationship

    %% ================= CONNECTIONS (Relationships) =================
    User --- R_HasWorker --- Worker
    User --- R_HasClient --- Client
    
    Worker --- R_Provides --- Service
    
    Client --- R_Places --- Order
    Worker --- R_Receives --- Order
    Service --- R_ForService --- Order
    
    Order --- R_HasReview --- Review
    Order --- R_HasChat --- Chat
    
    Chat --- R_HasMsg --- Message
    User --- R_Sends --- Message
    
    User --- R_Notifies --- Notif

    %% ================= ATTRIBUTES =================
    
    %% User Attributes
    U_ID([ID]):::attribute
    U_Name([Name]):::attribute
    U_Email([Email]):::attribute
    U_Role([Role]):::attribute
    U_Status([Status]):::attribute
    User --- U_ID
    User --- U_Name
    User --- U_Email
    User --- U_Role
    User --- U_Status

    %% Worker Attributes
    W_Bio([Bio]):::attribute
    W_Exp([Experience_Years]):::attribute
    W_Rating([Avg_Rating]):::attribute
    W_Gov([Governorate]):::attribute
    Worker --- W_Bio
    Worker --- W_Exp
    Worker --- W_Rating
    Worker --- W_Gov

    %% Client Attributes
    C_Gov([Def_Governorate]):::attribute
    C_City([Def_City]):::attribute
    C_Addr([Def_Address]):::attribute
    Client --- C_Gov
    Client --- C_City
    Client --- C_Addr

    %% Service Attributes
    S_ID([ID]):::attribute
    S_Name([Name]):::attribute
    S_Cat([Category]):::attribute
    S_Active([Is_Active]):::attribute
    Service --- S_ID
    Service --- S_Name
    Service --- S_Cat
    Service --- S_Active

    %% Order Attributes
    O_ID([ID]):::attribute
    O_No([Order_No]):::attribute
    O_Status([Status]):::attribute
    O_Price([Final_Price]):::attribute
    O_Start([Scheduled_Start]):::attribute
    Order --- O_ID
    Order --- O_No
    Order --- O_Status
    Order --- O_Price
    Order --- O_Start

    %% Review Attributes
    Rev_ID([ID]):::attribute
    Rev_Rating([Rating]):::attribute
    Rev_Comment([Comment]):::attribute
    Review --- Rev_ID
    Review --- Rev_Rating
    Review --- Rev_Comment

    %% Message Attributes
    M_ID([ID]):::attribute
    M_Body([Body]):::attribute
    M_Type([Type]):::attribute
    Message --- M_ID
    Message --- M_Body
    Message --- M_Type

    %% Notification Attributes
    N_ID([ID]):::attribute
    N_Title([Title]):::attribute
    N_Body([Body]):::attribute
    Notif --- N_ID
    Notif --- N_Title
    Notif --- N_Body
```
