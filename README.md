# Online-Language-Learning-App-V1

# 📚 Language Learning App

Ứng dụng học ngôn ngữ trực tuyến với **Flutter Mobile App** + **Node.js Backend** + **MySQL Database** + **UI/UX Web Prototype (Vite)**.

---

## 📦 Cấu Trúc Dự Án

```
language_learning_app/
├── backend/                      # Node.js + Express + MySQL Backend
│   ├── config/database.js        # MySQL connection pool
│   ├── middleware/auth.js        # JWT authentication
│   ├── routes/                   # API endpoints
│   │   ├── auth.js              # Đăng ký, đăng nhập
│   │   ├── courses.js           # CRUD khóa học
│   │   ├── lessons.js           # CRUD bài học
│   │   ├── progress.js          # Tiến độ học tập
│   │   └── admin.js             # Quản trị hệ thống
│   └── server.js                # Express server
│
├── database/                     # Database schema
│   ├── schema.sql               # MySQL tables
│   └── reset_progress.sql       # Reset tiến độ học
│
├── language_learning_app/        # Flutter Mobile App
│   ├── lib/
│   │   ├── data/                # Sample data
│   │   ├── models/              # Data models
│   │   ├── screens/             # UI screens
│   │   │   ├── admin/           # Admin dashboard
│   │   │   ├── auth/            # Login/Register
│   │   │   ├── chat/            # Chat & messaging
│   │   │   ├── course/          # Course details
│   │   │   ├── exercises/       # Flashcards, Quiz, etc.
│   │   │   ├── schedule/        # Learning schedule
│   │   │   └── settings/        # App settings
│   │   └── services/            # API services
│   └── android/                 # Android config
│
├── UI_UX Learning App/           # UI/UX web prototype (Vite)
├── SPEC_ALIGNMENT.md             # Đối chiếu đặc tả và hiện trạng
└── Đặc tả hệ thống demo1.docx    # Tài liệu đặc tả
```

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
# Tạo database
CREATE DATABASE language_learning_db;

# Chạy schema (nếu có)
# File: database/schema.sql
```

---

### Bước 2: Chạy Backend Server

```powershell
# Di chuyển vào thư mục backend
cd backend

# Cài đặt dependencies
npm install

# Cấu hình database trong file .env
# DB_HOST=localhost
# DB_PORT=3306
# DB_USER=root
# DB_PASSWORD=your_password
# DB_NAME=language_learning_db

# Chạy server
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

**Khuyến nghị:** Pixel 4a API 33 (nhẹ, phù hợp 16GB RAM)

```powershell
# Hoặc dùng Android Studio > Device Manager > Create Device
# Chọn: Pixel 4a > API 33 (Android 13)
```

---

### Bước 4: Chạy Flutter App

```powershell
# Di chuyển vào thư mục Flutter app
cd language_learning_app

# Cài dependencies
flutter pub get

# Khởi động emulator và chạy app
flutter run
```

---

### Bước 5 (Tuỳ chọn): Chạy UI/UX Web Prototype

```powershell
# Di chuyển vào thư mục UI/UX
cd "UI_UX Learning App"

# Cài dependencies
npm install

# Chạy dev server
npm run dev
```

---

## 🔌 API (Tóm Tắt)

Base URL:
- Android Emulator: `http://10.0.2.2:3000/api`
- iOS Simulator / Web: `http://localhost:3000/api`

- `auth`: register, login, profile
- `courses`: list, detail, enroll
- `lessons`: by course, detail, quiz
- `progress`: summary, add xp, log activity

Chi tiết đầy đủ xem trong `backend/routes/`.

---

## ✨ Tính Năng Chính

### 📱 Mobile App
- 🔐 **Đăng nhập/Đăng ký** (Email, Google Sign In) + quên mật khẩu
- 🏠 **Dashboard** với thống kê học tập và streak
- 📚 **Khóa học** đa ngôn ngữ, chi tiết bài học
- ✏️ **Bài tập:** Flashcards, Quiz, Điền từ, Nghe nói
- 💬 **Chat** với giáo viên
- 👤 **Profile** + cập nhật thông tin + thành tích
- ⚙️ **Cài đặt:** Dark mode, thông báo, mục tiêu học

### 🖥 Backend
- 🔑 **JWT Authentication** + reset password (dev)
- 📊 **MySQL Database** + auto seed mẫu
- 🔄 **RESTful API** cho học viên/giáo viên/admin
- 🛡️ **Middleware** bảo mật & phân quyền

---

## 📄 Tài Liệu & Đối Chiếu

- Danh sách chức năng chi tiết: `language_learning_app/DANH_SACH_CHUC_NANG.md`
- Đối chiếu đặc tả: `SPEC_ALIGNMENT.md`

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
  -d '{"email":"test@test.com","password":"123456","displayName":"Test"}'

# Đăng nhập
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"123456"}'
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

## 🐛 Troubleshooting

| Lỗi | Giải pháp |
|-----|-----------|
| MySQL connection failed | Kiểm tra MySQL service đang chạy |
| No emulators available | Tạo emulator trong Android Studio |
| Gradle build failed | `flutter clean && flutter pub get` |
| Port 3000 in use | Kill process: `taskkill /F /IM node.exe` |

---

*Language Learning App - UTH Project CNPM 2026*
