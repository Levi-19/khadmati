# DFD Level 0 (Context Diagram)

This document contains the Data Flow Diagram (DFD) Level 0, also known as a Context Diagram, for the Tasker application. It illustrates the system as a whole and its interactions with external entities.

```mermaid
graph TD
    %% External Entities (Rectangles)
    Client[العميل - Client]
    Worker[مقدم الخدمة - Worker]
    Admin[المسؤول - Admin]

    %% Central System (Circle)
    System((نظام Tasker))

    %% Data flows between External Entities and the System
    Client -- "يسجل، يتصفح الخدمات،\nيطلب خدمة، يرسل رسائل، يقيم" --> System
    System -- "حالة الطلب، الردود، الإشعارات" --> Client

    Worker -- "يسجل، يدير معرض أعماله،\nيقبل/يرفض الطلبات، يرسل رسائل" --> System
    System -- "طلبات جديدة، رسائل العملاء، إشعارات" --> Worker

    Admin -- "يدير النظام، يعتمد مقدمي الخدمة،\nيتابع الطلبات والشكاوى" --> System
    System -- "تقارير النظام، بيانات المستخدمين" --> Admin
```
