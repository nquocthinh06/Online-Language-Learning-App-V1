# Hướng dẫn Vẽ Sơ đồ ERD - Language Learning App

## 1. Tổng quan các Thực thể (Entities)

### Sơ đồ ERD có **6 thực thể chính** và **8 thực thể phụ**:

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                          SƠ ĐỒ ERD TỔNG QUAN                                │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│   ┌───────────┐        ┌─────────────┐        ┌───────────────┐            │
│   │   USERS   │◄──────►│   COURSES   │◄──────►│   LESSONS     │            │
│   └───────────┘        └─────────────┘        └───────────────┘            │
│        │ │                   │                      │ │                    │
│        │ │                   │                      │ │                    │
│        │ └───────────────────┼──────────────────────┘ │                    │
│        │                     │                        │                    │
│        ▼                     ▼                        ▼                    │
│   ┌───────────┐        ┌─────────────┐        ┌───────────────┐            │
│   │  PROGRESS │        │QUIZ_QUESTIONS│       │LESSON_CONTENTS│            │
│   └───────────┘        └─────────────┘        └───────────────┘            │
│        │                                                                    │
│        ▼                                                                    │
│   ┌───────────┐                                                            │
│   │   CHAT    │                                                            │
│   │ MESSAGES  │                                                            │
│   └───────────┘                                                            │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 2. Chi tiết từng Thực thể với Thuộc tính Tổng quan

### 2.1 USERS (Người dùng) - Thực thể trung tâm

```
┌──────────────────────────────────────┐
│              USERS                   │
├──────────────────────────────────────┤
│ PK  id              VARCHAR(36)      │
├──────────────────────────────────────┤
│     email           VARCHAR(255) UQ  │
│     password_hash   VARCHAR(255)     │
│     display_name    VARCHAR(100)     │
│     role            ENUM             │
│        └─ 'student'/'teacher'/'admin'│
│     photo_url       TEXT             │
│     is_locked       BOOLEAN          │
│     created_at      TIMESTAMP        │
└──────────────────────────────────────┘
```

**Ký hiệu vai trò:** Đánh dấu `role` là quan trọng vì nó quyết định phân quyền toàn hệ thống.

---

### 2.2 COURSES (Khóa học)

```
┌──────────────────────────────────────┐
│             COURSES                  │
├──────────────────────────────────────┤
│ PK  id              VARCHAR(36)      │
│ FK  teacher_id      VARCHAR(36)      │
├──────────────────────────────────────┤
│     title           VARCHAR(255)     │
│     description     TEXT             │
│     language        VARCHAR(50)      │
│     level           ENUM             │
│        └─ 'beginner'/'intermediate'/ │
│           'advanced'                 │
│     total_lessons   INT              │
│     enrolled_count  INT              │
│     rating          DECIMAL(3,2)     │
│     is_published    BOOLEAN          │
│     created_at      TIMESTAMP        │
└──────────────────────────────────────┘
```

---

### 2.3 LESSONS (Bài học)

```
┌──────────────────────────────────────┐
│             LESSONS                  │
├──────────────────────────────────────┤
│ PK  id              VARCHAR(36)      │
│ FK  course_id       VARCHAR(36)      │
├──────────────────────────────────────┤
│     title           VARCHAR(255)     │
│     description     TEXT             │
│     type            ENUM             │
│        └─ 'vocabulary'/'grammar'/    │
│           'listening'/'speaking'/    │
│           'reading'                  │
│     order_index     INT              │
│     duration_minutes INT             │
│     is_published    BOOLEAN          │
│     created_at      TIMESTAMP        │
└──────────────────────────────────────┘
```

---

### 2.4 QUIZ_QUESTIONS (Câu hỏi kiểm tra)

```
┌──────────────────────────────────────┐
│         QUIZ_QUESTIONS               │
├──────────────────────────────────────┤
│ PK  id              VARCHAR(36)      │
│ FK  course_id       VARCHAR(36)      │
│ FK  lesson_id       VARCHAR(36)      │
├──────────────────────────────────────┤
│     question        TEXT             │
│     options         JSON             │
│     correct_index   INT              │
│     type            ENUM             │
│        └─ 'multiple_choice'/         │
│           'true_false'/'matching'    │
│     difficulty      ENUM             │
│        └─ 'easy'/'medium'/'hard'     │
│     is_published    BOOLEAN          │
└──────────────────────────────────────┘
```

---

### 2.5 USER_PROGRESS (Tiến độ học tập)

```
┌──────────────────────────────────────┐
│          USER_PROGRESS               │
├──────────────────────────────────────┤
│ PK  id              INT AUTO_INC     │
│ FK  user_id         VARCHAR(36) UQ   │
├──────────────────────────────────────┤
│     total_xp        INT              │
│     current_streak  INT              │
│     words_learned   INT              │
│     lessons_completed INT            │
│     quizzes_taken   INT              │
│     average_score   DECIMAL(5,2)     │
│     last_active_date DATE            │
└──────────────────────────────────────┘
```

---

### 2.6 CHAT_MESSAGES (Tin nhắn)

```
┌──────────────────────────────────────┐
│         CHAT_MESSAGES                │
├──────────────────────────────────────┤
│ PK  id              VARCHAR(36)      │
│ FK  sender_id       VARCHAR(36)      │
│ FK  receiver_id     VARCHAR(36)      │
├──────────────────────────────────────┤
│     content         TEXT             │
│     type            ENUM             │
│        └─ 'text'/'audio'/'image'     │
│     is_read         BOOLEAN          │
│     created_at      TIMESTAMP        │
└──────────────────────────────────────┘
```

---

## 3. Mối quan hệ (Relationships)

### 3.1 Bảng tổng hợp các mối quan hệ

| Quan hệ | Loại | Mô tả |
|---------|------|-------|
| `USERS` → `COURSES` | 1:N | Một giáo viên tạo nhiều khóa học |
| `COURSES` → `LESSONS` | 1:N | Một khóa học có nhiều bài học |
| `LESSONS` → `LESSON_CONTENTS` | 1:N | Một bài học có nhiều nội dung từ vựng |
| `COURSES` → `QUIZ_QUESTIONS` | 1:N | Một khóa học có nhiều câu hỏi quiz |
| `USERS` → `USER_PROGRESS` | 1:1 | Mỗi user có 1 bản ghi tiến độ |
| `USERS` → `USER_COURSE_PROGRESS` | 1:N | User đăng ký nhiều khóa học |
| `USERS` → `CHAT_MESSAGES` | 1:N | User gửi/nhận nhiều tin nhắn |

---

### 3.2 Sơ đồ quan hệ chi tiết

```
                           ┌─────────────────────┐
                           │  PASSWORD_RESET_    │
                           │      TOKENS         │
                           └─────────┬───────────┘
                                     │ N:1
                                     │
┌──────────────┐    1:1    ┌────────▼────────┐    1:N    ┌──────────────────┐
│ USER_SETTINGS│◄──────────│      USERS      │──────────►│    COURSES       │
└──────────────┘           └─────────────────┘           └────────┬─────────┘
                                  │ │ │                           │
                           ┌──────┘ │ └──────┐                    │ 1:N
                           │        │        │                    │
                    1:1    │   1:N  │   1:N  │                    ▼
            ┌──────────────┘        │        └─────────┐ ┌────────────────┐
            ▼                       │                  ▼ │    LESSONS     │
    ┌───────────────┐               │         ┌────────┐ └────────┬───────┘
    │ USER_PROGRESS │               │         │  CHAT  │          │
    └───────────────┘               │         │MESSAGES│          │ 1:N
                                    │         └────────┘          │
                              1:N   │                             ▼
                                    │                    ┌────────────────┐
                                    ▼                    │LESSON_CONTENTS │
                           ┌────────────────┐            └────────────────┘
                           │ USER_COURSE_   │                     │
                           │   PROGRESS     │                     │
                           └────────┬───────┘            ┌────────┴────────┐
                                    │                    ▼                 ▼
                              N:1   │           ┌───────────────┐  ┌───────────────┐
                                    └──────────►│QUIZ_QUESTIONS │  │   EXERCISES   │
                                                └───────────────┘  └───────────────┘
```

---

## 4. Hướng dẫn Vẽ ERD

### 4.1 Ký hiệu sử dụng (Notation)

Sử dụng **Crow's Foot Notation** (phổ biến nhất):

```
─────────────┤├  1:1 (Một-Một)
─────────────┤<  1:N (Một-Nhiều)  
>────────────<  N:N (Nhiều-Nhiều) - cần bảng trung gian
```

**Ký hiệu thuộc tính:**
- **PK** = Primary Key (khóa chính) - gạch chân
- **FK** = Foreign Key (khóa ngoại) - in nghiêng
- **UQ** = Unique (duy nhất)
- **NN** = Not Null (bắt buộc)

---

### 4.2 Thứ tự vẽ đề xuất

1. **Bước 1:** Vẽ thực thể `USERS` ở trung tâm (vì là thực thể có nhiều quan hệ nhất)

2. **Bước 2:** Vẽ các thực thể liên quan trực tiếp:
   - `USER_SETTINGS` (bên trái)
   - `USER_PROGRESS` (bên dưới)
   - `COURSES` (bên phải)
   - `CHAT_MESSAGES` (phía dưới)

3. **Bước 3:** Vẽ các thực thể cấp 2:
   - `LESSONS` (từ COURSES)
   - `QUIZ_QUESTIONS` (từ COURSES/LESSONS)
   - `USER_COURSE_PROGRESS` (giữa USERS và COURSES)

4. **Bước 4:** Vẽ các thực thể cấp 3:
   - `LESSON_CONTENTS` (từ LESSONS)
   - `EXERCISES` (từ LESSONS)

5. **Bước 5:** Vẽ các đường quan hệ với ký hiệu phù hợp

---

### 4.3 Công cụ vẽ ERD khuyến nghị

| Công cụ | Loại | Ưu điểm |
|---------|------|---------|
| **draw.io** | Online miễn phí | Dễ sử dụng, export nhiều format |
| **Lucidchart** | Online | Chuyên nghiệp, team collaboration |
| **MySQL Workbench** | Desktop | Tự động generate từ database |
| **dbdiagram.io** | Online | Viết code để vẽ ERD |

---

## 5. ERD Đơn giản hóa (Chỉ các thực thể chính)

Nếu chỉ cần sơ đồ tổng quan nhất:

```
┌─────────────────────────────────────────────────────────────────────────┐
│                                                                         │
│   ┌──────────┐         ┌──────────┐         ┌──────────┐               │
│   │  USERS   │─────1:N─│ COURSES  │─────1:N─│ LESSONS  │               │
│   │          │         │          │         │          │               │
│   │ - id(PK) │         │ - id(PK) │         │ - id(PK) │               │
│   │ - email  │         │ - title  │         │ - title  │               │
│   │ - role   │◄────────│-teacher_ │         │-course_id│               │
│   └──────────┘   FK    │   id(FK) │         │   (FK)   │               │
│        │               └──────────┘         └──────────┘               │
│        │                    │                    │                     │
│        │ 1:1                │ 1:N                │ 1:N                 │
│        ▼                    ▼                    ▼                     │
│   ┌──────────┐         ┌──────────┐         ┌──────────┐               │
│   │ PROGRESS │         │   QUIZ   │         │ CONTENTS │               │
│   │          │         │QUESTIONS │         │          │               │
│   │ - id(PK) │         │ - id(PK) │         │ - id(PK) │               │
│   │ - user_id│         │-course_id│         │-lesson_id│               │
│   │   (FK)   │         │   (FK)   │         │   (FK)   │               │
│   │ - xp     │         │-question │         │ - word   │               │
│   │ - streak │         │- options │         │-translate│               │
│   └──────────┘         └──────────┘         └──────────┘               │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘

Chú thích:
─────1:N─  = Quan hệ 1-Nhiều
─────1:1─  = Quan hệ 1-1
PK = Primary Key
FK = Foreign Key
```

---

## 6. Tóm tắt

### Các thực thể chính cần vẽ (6):
1. **USERS** - Trung tâm, quản lý người dùng
2. **COURSES** - Khóa học
3. **LESSONS** - Bài học
4. **QUIZ_QUESTIONS** - Câu hỏi kiểm tra
5. **USER_PROGRESS** - Tiến độ học tập
6. **CHAT_MESSAGES** - Tin nhắn

### Quan hệ quan trọng nhất:
- `USERS` ↔ `COURSES` (Teacher tạo Course)
- `COURSES` ↔ `LESSONS` (Course chứa Lessons)
- `LESSONS` ↔ `QUIZ_QUESTIONS` (Lesson có Quiz)
- `USERS` ↔ `USER_PROGRESS` (User có Progress)

---

*Tài liệu được tạo: 24/01/2026*  
*Dự án: Language Learning App - UTH Software Engineering 2026*
