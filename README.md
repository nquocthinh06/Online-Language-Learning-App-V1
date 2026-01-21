# 📚 Language Learning App

Ứng dụng học ngôn ngữ trực tuyến với **Flutter Mobile App** + **Node.js Backend** + **MySQL Database** + **UI/UX Web Prototype (Vite)**.

---

## 📦 Cấu Trúc Dự Án (Gọn & Đúng Thực Tế)

```
language_learning_app/
├── backend/                      # Node.js + Express + MySQL Backend
│   ├── config/                   # DB config
│   ├── middleware/               # Auth & guards
│   ├── routes/                   # API endpoints
│   ├── scripts/                  # Seed/admin tools
│   ├── server.js                 # Express server
│   └── README.md                 # Backend notes
│
├── database/                     # MySQL scripts
│   ├── schema.sql                # Table schema
│   ├── add_quiz_attempts.sql     # Quiz attempts tables
│   ├── fix_permissions.sql       # Fix permissions
│   └── reset_progress.sql        # Reset học tập
│
├── language_learning_app/        # Flutter Mobile App
│   ├── assets/                   # Images/Audio
│   ├── lib/
│   │   ├── data/                 # Sample data
│   │   ├── models/               # Data models
│   │   ├── screens/              # UI screens
│   │   │   ├── admin/            # Admin dashboard
│   │   │   ├── auth/             # Login/Register
│   │   │   ├── chat/             # Chat & messaging
│   │   │   ├── course/           # Course details
│   │   │   ├── exercises/        # Flashcards, Quiz, etc.
│   │   │   ├── schedule/         # Learning schedule
│   │   │   └── settings/         # App settings
│   │   └── services/             # API services
│   ├── android/                  # Android config
│   ├── web/                      # Flutter web assets
│   └── pubspec.yaml
│
├── UI_UX Learning App/           # UI/UX web prototype (Vite)
│   └── README.md
│
├── SPEC_ALIGNMENT.md             # Đối chiếu đặc tả và hiện trạng
├── Đặc tả hệ thống demo1.docx    # Tài liệu đặc tả
└── README.md
```

Ghi chú: Các thư mục sinh tự động như `node_modules/`, `build/`, `.iml` không liệt kê trong cây trên.

---

## 🚀 Hướng Dẫn Chạy Dự Án

### Yêu Cầu Môi Trường

| Công cụ | Phiên bản |
|---------|-----------|
| Flutter | 3.38.5+ |
| Node.js | 18+ |
| MySQL | 8.0+ |
| Android SDK | 33+ |
| Java JDK | 17+ |

---

### Bước 1: Cài Đặt MySQL Database

```powershell
# Mở MySQL Workbench hoặc MySQL CLI
CREATE DATABASE language_learning_db;

# Chạy schema
# File: database/schema.sql
```

---

### Bước 2: Chạy Backend Server

```powershell
cd backend
npm install

# Cấu hình database trong file .env
# DB_HOST=localhost
# DB_PORT=3306
# DB_USER=root
# DB_PASSWORD=your_password
# DB_NAME=language_learning_db

npm run dev
```

✅ Server chạy tại: `http://localhost:3000`

### Tài khoản mẫu (Admin/Teacher)

Sử dụng script `backend/scripts/seed_admin_teacher.js` để tạo tài khoản mẫu.

| Vai trò | Email | Mật khẩu |
|--------|-------|----------|
| Admin | admin@languageapp.com | admin123 |
| Teacher | teacher@languageapp.com | teacher123 |

---

### Bước 3: Tạo Android Emulator

**Khuyến nghị:** Pixel 4a API 33

```powershell
# Android Studio > Device Manager > Create Device
# Chọn: Pixel 4a > API 33 (Android 13)
```

---

### Bước 4: Chạy Flutter App

```powershell
cd language_learning_app
flutter pub get
flutter run
```

---

### Bước 5 (Tuỳ chọn): Chạy UI/UX Web Prototype

```powershell
cd "UI_UX Learning App"
npm install
npm run dev
```

---

## 📝 Environment Variables

File: `backend/.env`

```env
PORT=3000
NODE_ENV=development
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=your_password
DB_NAME=language_learning_db
JWT_SECRET=your_secret_key
JWT_EXPIRES_IN=7d
```

---

## 🔌 API (Chi Tiết)

Base URL:
- Android Emulator: `http://10.0.2.2:3000/api`
- iOS Simulator / Web: `http://localhost:3000/api`

### Auth (`/api/auth`)
| Method | Endpoint | Mô tả |
|--------|----------|-------|
| POST | `/register` | Đăng ký (email, password, displayName, dateOfBirth, gender, primaryLanguage) |
| POST | `/login` | Đăng nhập |
| GET | `/profile` | Lấy thông tin profile (cần token) |
| PUT | `/profile` | Cập nhật profile |
| POST | `/reset-password-request` | Yêu cầu reset mật khẩu (gửi email) |
| POST | `/reset-password` | Đặt lại mật khẩu bằng token |

### Courses (`/api/courses`)
| Method | Endpoint | Mô tả |
|--------|----------|-------|
| GET | `/` | Danh sách khóa học (`?search=&sort=&page=&limit=20`) |
| GET | `/:id` | Chi tiết khóa học |
| POST | `/` | Tạo khóa học (Teacher) |
| PUT | `/:id` | Cập nhật khóa học |
| DELETE | `/:id` | Xóa khóa học |
| POST | `/:id/enroll` | Đăng ký khóa học |
| POST | `/:id/request-approval` | Yêu cầu duyệt khóa học |

### Lessons (`/api/lessons`)
| Method | Endpoint | Mô tả |
|--------|----------|-------|
| GET | `/course/:courseId` | Danh sách bài học theo khóa |
| GET | `/:id` | Chi tiết bài học |
| POST | `/` | Tạo bài học (Teacher) |
| PUT | `/:id` | Cập nhật bài học |
| DELETE | `/:id` | Xóa bài học |
| GET | `/quiz/:courseId` | Lấy quiz questions |
| GET | `/quiz-questions?courseId=` | Danh sách câu hỏi (Teacher) |
| POST | `/quiz-questions` | Tạo câu hỏi |
| PUT | `/quiz-questions/:id` | Cập nhật câu hỏi |
| DELETE | `/quiz-questions/:id` | Xóa câu hỏi |
| POST | `/quiz-start` | Bắt đầu quiz (time tracking) |
| POST | `/quiz-submit` | Nộp quiz (lưu score, time) |

### Admin (`/api/admin`) - Yêu cầu role Admin
| Method | Endpoint | Mô tả |
|--------|----------|-------|
| GET | `/users` | Danh sách users |
| POST | `/users` | Tạo user |
| PUT | `/users/:id` | Cập nhật user (bao gồm `isLocked` khóa/mở khóa) |
| DELETE | `/users/:id` | Xóa user |
| GET | `/content/pending` | Nội dung chờ duyệt |
| POST | `/content/approve` | Duyệt nội dung (course/lesson/question) |
| GET | `/stats` | Thống kê hệ thống |

### Progress (`/api/progress`)
| Method | Endpoint | Mô tả |
|--------|----------|-------|
| GET | `/summary` | Tổng quan tiến độ |
| POST | `/add-xp` | Cộng XP |
| POST | `/log-activity` | Ghi log hoạt động |

---

## ✨ Tính Năng Chính

### 📱 Mobile App
- 🔐 **Đăng nhập/Đăng ký** (Email, Google Sign In) + khôi phục mật khẩu qua email
- 🏠 **Dashboard** với thống kê học tập và streak
- 📚 **Khóa học** đa ngôn ngữ (tìm kiếm, sắp xếp, phân trang)
- ✏️ **Bài tập:** Trắc nghiệm (MCQ), Điền từ (Fill blank), Dịch câu (Translation)
- 👨‍🏫 **Teacher:** Quản lý khóa học, bài học, câu hỏi quiz
- 👨‍💼 **Admin:** Quản lý users, duyệt nội dung, xem thống kê
- 👤 **Profile** + cập nhật thông tin + thành tích

### 🖥 Backend
- 🔑 **JWT Authentication** + reset password qua token
- 📊 **MySQL Database** + auto seed mẫu
- 🔄 **RESTful API** cho học viên/giáo viên/admin
- 🛡️ **Middleware** bảo mật & phân quyền

---

## 🎯 Quiz Format (Theo Đặc Tả)

**Bắt buộc:**
- ✅ Trắc nghiệm (Multiple Choice - MCQ)
- ✅ Điền từ (Fill in the blank)
- ✅ Dịch câu (Translation)

**Mở rộng (ngoài đặc tả):**
- Flashcards
- Nghe nói (Listening/Speaking)

**Anti-Cheat & Time Tracking:**
- Ghi nhận thời gian bắt đầu/kết thúc quiz
- Không cho phép nộp lại quiz đã hoàn thành
- Lưu trữ câu trả lời để kiểm tra

---

## 🛡️ Security & Performance

### Bảo mật
- **Password hashing:** bcrypt với salt rounds 10
- **JWT Authentication:** Token expires trong 7 ngày
- **Input validation:** express-validator cho tất cả endpoints
- **SQL Injection:** Sử dụng prepared statements
- **Authorization:** Middleware phân quyền (student/teacher/admin)
- **Account lockout:** Admin có thể khóa/mở tài khoản

### Hiệu năng
- **Pagination:** API courses hỗ trợ phân trang (limit mặc định 20)
- **Database indexes:** Đã đánh index cho các fields thường query
- **Connection pooling:** MySQL connection pool

### Độ tin cậy
- **Error handling:** Tất cả APIs có try-catch và error logging
- **Data validation:** Kiểm tra dữ liệu đầu vào

---

## 📌 Ngoài Phạm Vi Đặc Tả (Tính Năng Mở Rộng)

Các tính năng sau **không nằm trong đặc tả** nhưng đã được triển khai:

- 💬 **Chat Teacher** - Nhắn tin với giáo viên
- 📅 **Schedule** - Lịch học tập
- 🌙 **Dark Mode** - Chế độ tối
- 🔔 **Notifications** - Thông báo học tập
- 📝 **Flashcards** - Học từ vựng
- 🎧 **Listening** - Bài tập nghe

---

## 📄 Tài Liệu & Đối Chiếu

- Danh sách chức năng chi tiết: `language_learning_app/DANH_SACH_CHUC_NANG.md`
- Đối chiếu đặc tả: `SPEC_ALIGNMENT.md`
- Backend notes: `backend/README.md`
- UI/UX prototype: `UI_UX Learning App/README.md`

---

## 🛠 Tech Stack

| Layer | Technology |
|-------|------------|
| **Mobile** | Flutter 3.38.5 + Dart |
| **State** | Provider |
| **Backend** | Node.js + Express |
| **Database** | MySQL 8.0 |
| **Auth** | JWT |

---

## 🧪 Test API

```bash
# Health check
curl http://localhost:3000/api/health

# Đăng ký
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"123456","displayName":"Test","dateOfBirth":"2000-01-01","gender":"male","primaryLanguage":"English"}'

# Đăng nhập
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"123456"}'

# Admin stats (với token)
curl -H "Authorization: Bearer <token>" http://localhost:3000/api/admin/stats
```

---

## 🔧 Hot Commands

Khi Flutter app đang chạy:
| Key | Action |
|-----|--------|
| `r` | Hot Reload |
| `R` | Hot Restart |
| `q` | Quit |

---

## 🐛 Troubleshooting

| Lỗi | Giải pháp |
|-----|-----------|
| MySQL connection failed | Kiểm tra MySQL service đang chạy |
| No emulators available | Tạo emulator trong Android Studio |
| Gradle build failed | `flutter clean && flutter pub get` |
| Port 3000 in use | Kill process: `taskkill /F /IM node.exe` |

---

*Language Learning App - UTH Project CNPM 2026*
