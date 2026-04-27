# Spider Diagram ERD

This diagram represents the database schema using a Mindmap (Spider Diagram) format. It places the database at the center, tables as branches, and attributes as sub-branches.

```mermaid
mindmap
  root((قاعدة بيانات<br/>Tasker))
    [المستخدمين<br/>Users]
      (المعرف - id)
      (الاسم - name)
      (البريد - email)
      (الدور - role)
      (الحالة - status)
    [ملفات العمال<br/>Worker Profiles]
      (معرف المستخدم)
      (النبذة - bio)
      (الخبرة - experience)
      (التقييم - rating)
    [ملفات العملاء<br/>Client Profiles]
      (معرف المستخدم)
      (المدينة - city)
      (العنوان - address)
    [الخدمات<br/>Services]
      (المعرف - id)
      (الاسم - name)
      (التصنيف - category)
    [الطلبات<br/>Orders]
      (المعرف - id)
      (رقم الطلب - order_no)
      (الحالة - status)
      (السعر - price)
      (الموعد - schedule)
    [التقييمات<br/>Reviews]
      (المعرف - id)
      (التقييم - rating)
      (التعليق - comment)
    [المحادثات<br/>Conversations]
      (المعرف - id)
      (النوع - type)
      [الرسائل<br/>Messages]
        (المعرف - id)
        (النص - body)
    [الإشعارات<br/>Notifications]
      (المعرف - id)
      (العنوان - title)
      (المحتوى - body)
```
