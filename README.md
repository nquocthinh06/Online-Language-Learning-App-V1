<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.38.5-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Node.js-18+-339933?style=for-the-badge&logo=nodedotjs&logoColor=white" alt="Node.js"/>
  <img src="https://img.shields.io/badge/MySQL-8.0-4479A1?style=for-the-badge&logo=mysql&logoColor=white" alt="MySQL"/>
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android"/>
</p>

<h1 align="center">🎓 Language Learning App</h1>

<p align="center">
  <strong>Ứng dụng học ngôn ngữ trực tuyến đầy đủ tính năng</strong><br/>
  Xây dựng với Flutter, Node.js và MySQL
</p>

<p align="center">
  <em>UTH - Dự án Công nghệ phần mềm 2026</em>
</p>

---

## 📋 Mục lục

- [Tổng quan](#-tổng-quan)
- [Kiến trúc hệ thống](#-kiến-trúc-hệ-thống)
- [Công nghệ sử dụng](#-công-nghệ-sử-dụng)
- [Cấu trúc dự án](#-cấu-trúc-dự-án)
- [Hướng dẫn cài đặt](#-hướng-dẫn-cài-đặt)
- [API Documentation](#-api-documentation)
- [Tính năng chính](#-tính-năng-chính)
- [Bảo mật](#-bảo-mật)
- [Xử lý sự cố](#-xử-lý-sự-cố)

---

## 📖 Tổng quan

**Language Learning App** là ứng dụng di động full-stack được thiết kế để hỗ trợ học ngôn ngữ trực tuyến. Nền tảng hỗ trợ nhiều vai trò người dùng (Student, Teacher, Admin) với các tính năng như khóa học tương tác, bài kiểm tra đa dạng, theo dõi tiến độ và quản lý nội dung.

### Điểm nổi bật

| Tính năng | Mô tả |
|-----------|-------|
| **Phân quyền theo vai trò** | Giao diện riêng biệt cho Student, Teacher và Admin |
| **Học tập tương tác** | Nhiều loại câu hỏi: Trắc nghiệm, Điền từ, Dịch thuật |
| **Theo dõi tiến độ** | Phân tích học tập real-time và theo dõi streak |
| **Quản lý nội dung** | Teacher tạo và quản lý khóa học, bài học, câu hỏi quiz |
| **Dashboard Admin** | Quản lý người dùng, kiểm duyệt nội dung, thống kê hệ thống |
| **Chat** | Nhắn tin trực tiếp giữa học viên và giáo viên |

> ⚠️ **Lưu ý**: Dự án này được phát triển và test trên **Android Emulator**

---

## 🏗 Kiến trúc hệ thống

```
┌─────────────────┐      ┌─────────────────┐      ┌─────────────────┐
│   Flutter App   │────▶│  Node.js API    │────▶│     MySQL       │
│   (Android)     │◀────│   (Backend)     │◀────│   (Database)    │
└─────────────────┘     └─────────────────┘      └─────────────────┘
        │                       │
        │              ┌────────┴────────┐
        │              │  JWT Auth       │
        │              │  Middleware     │
        └──────────────┴─────────────────┘
```

---

## 🛠 Công nghệ sử dụng

| Layer | Công nghệ | Phiên bản |
|-------|-----------|-----------|
| **Frontend** | Flutter + Dart | 3.38.5 |
| **State Management** | Provider | 6.1.2 |
| **Backend** | Node.js + Express | 18+ |
| **Database** | MySQL | 8.0+ |
| **Authentication** | JWT (jsonwebtoken) | 9.0.2 |
| **Password Hashing** | bcryptjs | 2.4.3 |

### Flutter Dependencies
- `http` - HTTP client cho API calls
- `shared_preferences` - Local storage
- `audioplayers` - Phát audio
- `fl_chart` - Biểu đồ và phân tích
- `cached_network_image` - Caching hình ảnh

### Backend Dependencies
- `cors` - Cross-Origin Resource Sharing
- `mysql2` - MySQL driver với Promise support
- `uuid` - Tạo unique identifier
- `dotenv` - Quản lý environment variables
- `express-validator` - Validation

---

## 📂 Cấu trúc dự án

```
language_learning_app/
│
├── backend/                          # Node.js REST API Server
│   ├── config/
│   │   └── database.js               # Cấu hình kết nối MySQL
│   ├── middleware/
│   │   └── auth.js                   # JWT authentication & authorization
│   ├── routes/
│   │   ├── admin.js                  # Admin management endpoints
│   │   ├── auth.js                   # Authentication endpoints
│   │   ├── chat.js                   # Chat messaging endpoints
│   │   ├── courses.js                # Course management endpoints
│   │   ├── lessons.js                # Lesson & quiz endpoints
│   │   └── progress.js               # Progress tracking endpoints
│   ├── scripts/
│   │   └── seed_admin_teacher.js     # Database seeding script
│   ├── server.js                     # Express server entry point
│   └── package.json
│
├── database/                         # Database Scripts
│   ├── schema.sql                    # Main database schema
│   ├── add_quiz_attempts.sql         # Quiz attempts table
│   ├── fix_permissions.sql           # Permission fixes
│   ├── patch_course_approval_and_activity_type.sql
│   └── reset_progress.sql            # Progress reset utility
│
├── language_learning_app/            # Flutter Mobile Application
│   ├── lib/
│   │   ├── data/                     # Sample/mock data
│   │   ├── models/                   # Data models
│   │   │   ├── course.dart
│   │   │   ├── user_model.dart
│   │   │   ├── chat_contact.dart
│   │   │   └── chat_message.dart
│   │   ├── screens/                  # UI Screens
│   │   │   ├── admin/                # Admin dashboard screens
│   │   │   ├── auth/                 # Login, Register, Reset Password
│   │   │   ├── chat/                 # Chat messaging screens
│   │   │   ├── course/               # Course detail screens
│   │   │   ├── exercises/            # Exercise & quiz screens
│   │   │   ├── profile/              # User profile screens
│   │   │   ├── schedule/             # Learning schedule
│   │   │   └── settings/             # App settings
│   │   ├── services/                 # API Service Layer
│   │   │   ├── api_service.dart      # Base API client
│   │   │   ├── auth_service.dart     # Authentication service
│   │   │   ├── course_service.dart   # Course operations
│   │   │   ├── progress_service.dart # Progress tracking
│   │   │   └── admin_service.dart    # Admin operations
│   │   └── main.dart                 # App entry point
│   ├── assets/                       # Images & audio files
│   ├── android/                      # Android configuration
│   └── pubspec.yaml                  # Flutter dependencies
│
├── ERD.md                            # Database ERD documentation
└── README.md                         # This file
```

---

## 🚀 Hướng dẫn cài đặt

### Yêu cầu hệ thống

| Công cụ | Phiên bản | Download |
|---------|-----------|----------|
| Flutter SDK | 3.38.5+ | [flutter.dev](https://flutter.dev/docs/get-started/install) |
| Node.js | 18+ | [nodejs.org](https://nodejs.org/) |
| MySQL Server | 8.0+ | [mysql.com](https://dev.mysql.com/downloads/) |
| Android Studio | Latest | [developer.android.com](https://developer.android.com/studio) |
| Java JDK | 17+ | [adoptium.net](https://adoptium.net/) |

### Bước 1: Cài đặt Database

1. **Tạo database:**

```sql
CREATE DATABASE language_learning_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

2. **Import schema:**

```bash
mysql -u root -p language_learning_db < database/schema.sql
```

3. **Áp dụng các patches (nếu cần):**

```bash
mysql -u root -p language_learning_db < database/add_quiz_attempts.sql
mysql -u root -p language_learning_db < database/patch_course_approval_and_activity_type.sql
```

### Bước 2: Cài đặt Backend

1. **Di chuyển vào thư mục backend:**

```bash
cd backend
```

2. **Cài đặt dependencies:**

```bash
npm install
```

3. **Cấu hình environment variables:**

Tạo file `.env` trong thư mục `backend/`:

```env
# Server Configuration
PORT=3000
NODE_ENV=development

# Database Configuration
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=your_password
DB_NAME=language_learning_db

# JWT Configuration
JWT_SECRET=your_secure_secret_key_here
JWT_EXPIRES_IN=7d
```

4. **Seed dữ liệu mẫu (tùy chọn):**

```bash
node scripts/seed_admin_teacher.js
```

Tài khoản được tạo:

| Vai trò | Email | Password |
|---------|-------|----------|
| Admin | admin@languageapp.com | admin123 |
| Teacher | teacher@languageapp.com | teacher123 |

5. **Khởi động server:**

```bash
# Development mode (có hot reload)
npm run dev

# Production mode
npm start
```

Server chạy tại: `http://localhost:3000`

### Bước 3: Cài đặt Flutter App (Android)

1. **Di chuyển vào thư mục Flutter:**

```bash
cd language_learning_app
```

2. **Cài đặt Flutter dependencies:**

```bash
flutter pub get
```

3. **Tạo Android emulator:**

Mở Android Studio → Device Manager → Create Device → Chọn `Pixel 4a` với API 33 (Android 13)

4. **Chạy ứng dụng:**

```bash
flutter run
```

### Cấu hình API Base URL

Trong file `lib/services/api_service.dart`, cấu hình URL như sau:

| Môi trường | Base URL |
|------------|----------|
| **Android Emulator** | `http://10.0.2.2:3000/api` |
| **Thiết bị vật lý** | `http://YOUR_IP:3000/api` |

> **Lưu ý**: Android Emulator sử dụng `10.0.2.2` để truy cập localhost của máy host.

---

## 📡 API Documentation

### Authentication Endpoints

| Method | Endpoint | Mô tả |
|--------|----------|-------|
| `POST` | `/api/auth/register` | Đăng ký tài khoản mới |
| `POST` | `/api/auth/login` | Đăng nhập |
| `GET` | `/api/auth/profile` | Lấy thông tin profile |
| `PUT` | `/api/auth/profile` | Cập nhật profile |
| `POST` | `/api/auth/reset-password-request` | Yêu cầu reset mật khẩu |
| `POST` | `/api/auth/reset-password` | Reset mật khẩu với token |

### Course Endpoints

| Method | Endpoint | Mô tả |
|--------|----------|-------|
| `GET` | `/api/courses` | Danh sách khóa học (có phân trang) |
| `GET` | `/api/courses/:id` | Chi tiết khóa học |
| `POST` | `/api/courses` | Tạo khóa học (Teacher) |
| `PUT` | `/api/courses/:id` | Cập nhật khóa học |
| `DELETE` | `/api/courses/:id` | Xóa khóa học |
| `POST` | `/api/courses/:id/enroll` | Đăng ký khóa học |

### Lesson & Quiz Endpoints

| Method | Endpoint | Mô tả |
|--------|----------|-------|
| `GET` | `/api/lessons/course/:courseId` | Bài học theo khóa học |
| `GET` | `/api/lessons/:id` | Chi tiết bài học |
| `POST` | `/api/lessons` | Tạo bài học (Teacher) |
| `GET` | `/api/lessons/quiz/:courseId` | Lấy câu hỏi quiz |
| `POST` | `/api/lessons/quiz-start` | Bắt đầu làm quiz |
| `POST` | `/api/lessons/quiz-submit` | Nộp bài quiz |

### Admin Endpoints

| Method | Endpoint | Mô tả |
|--------|----------|-------|
| `GET` | `/api/admin/users` | Danh sách người dùng |
| `POST` | `/api/admin/users` | Tạo người dùng |
| `PUT` | `/api/admin/users/:id` | Cập nhật/Khóa tài khoản |
| `DELETE` | `/api/admin/users/:id` | Xóa người dùng |
| `GET` | `/api/admin/content/pending` | Nội dung chờ duyệt |
| `POST` | `/api/admin/content/approve` | Phê duyệt nội dung |

### Progress Endpoints

| Method | Endpoint | Mô tả |
|--------|----------|-------|
| `GET` | `/api/progress/summary` | Tổng quan tiến độ học |
| `POST` | `/api/progress/add-xp` | Thêm điểm kinh nghiệm |
| `POST` | `/api/progress/log-activity` | Ghi nhận hoạt động |

---

## ✨ Tính năng chính

### Cho Học viên (Student)
- Duyệt và đăng ký khóa học
- Làm bài kiểm tra tương tác (MCQ, Điền từ, Dịch thuật)
- Theo dõi tiến độ học tập và streak
- Chat với giáo viên
- Quản lý thông tin cá nhân

### Cho Giáo viên (Teacher)
- Tạo và quản lý khóa học
- Xây dựng bài học có cấu trúc
- Tạo câu hỏi quiz đa dạng
- Gửi nội dung để Admin phê duyệt

### Cho Quản trị viên (Admin)
- Quản lý tài khoản người dùng (CRUD)
- Khóa/mở khóa tài khoản
- Kiểm duyệt và phê duyệt nội dung
- Xem thống kê hệ thống

### Tính năng bổ sung
- Hệ thống chat giữa Student và Teacher
- Lịch học và nhắc nhở
- Chế độ Dark Mode
- Flashcards học từ vựng
- Bài tập nghe

---

## 🔐 Bảo mật

### Authentication & Authorization
- **JWT Tokens**: Xác thực dựa trên token với thời hạn 7 ngày
- **Password Hashing**: bcrypt với 10 salt rounds
- **Role-based Access**: Middleware bảo vệ routes theo vai trò

### Bảo vệ dữ liệu
- **SQL Injection Prevention**: Parameterized queries
- **Input Validation**: express-validator trên tất cả endpoints
- **CORS Configuration**: Kiểm soát truy cập cross-origin

### Chống gian lận Quiz
- **Quiz Time Tracking**: Ghi nhận thời gian bắt đầu và kết thúc
- **Single Submission**: Ngăn nộp lại quiz đã hoàn thành
- **Answer Logging**: Lưu trữ câu trả lời để review

---

## 🔧 Xử lý sự cố

| Vấn đề | Giải pháp |
|--------|-----------|
| Không kết nối được MySQL | Kiểm tra MySQL đang chạy: `net start mysql80` |
| Port 3000 đã được sử dụng | Tắt process: `taskkill /F /IM node.exe` |
| Flutter build failed | Clean và rebuild: `flutter clean && flutter pub get` |
| Không có emulator | Tạo emulator trong Android Studio Device Manager |
| API connection timeout | Kiểm tra firewall và cấu hình API base URL |
| JWT token expired | Đăng nhập lại để lấy token mới |

### Các lệnh hữu ích

```bash
# Kiểm tra môi trường Flutter
flutter doctor

# Liệt kê thiết bị kết nối
flutter devices

# Hot reload (khi app đang chạy)
r

# Hot restart (khi app đang chạy)
R

# Kiểm tra backend health
curl http://localhost:3000/api/health
```

---

## 📊 Database ERD

Xem chi tiết thiết kế database tại [ERD.md](./ERD.md)

---

## 🧪 Testing

### Test API với cURL

```bash
# Health check
curl http://localhost:3000/api/health

# Đăng ký người dùng mới
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "password123",
    "displayName": "Test User",
    "dateOfBirth": "2000-01-01",
    "gender": "male",
    "primaryLanguage": "English"
  }'

# Đăng nhập
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email": "test@example.com", "password": "password123"}'

# Lấy danh sách khóa học (có auth token)
curl -H "Authorization: Bearer YOUR_TOKEN" \
  http://localhost:3000/api/courses
```

---

## 👥 Thành viên nhóm

Dự án được phát triển như một phần của môn học Công nghệ phần mềm tại Trường Đại học UTH.

---

## 📄 License

Dự án này được phát triển cho mục đích học tập trong môn Công nghệ phần mềm tại Đại học UTH.

---

<p align="center">
  <strong>Language Learning App</strong><br/>
  <em>UTH - Dự án Công nghệ phần mềm 2026</em>
</p>
