<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.38.5-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Node.js-18+-339933?style=for-the-badge&logo=nodedotjs&logoColor=white" alt="Node.js"/>
  <img src="https://img.shields.io/badge/MySQL-8.0-4479A1?style=for-the-badge&logo=mysql&logoColor=white" alt="MySQL"/>
  <img src="https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge" alt="License"/>
</p>

<h1 align="center">Language Learning App</h1>

<p align="center">
  <strong>A comprehensive mobile application for online language learning</strong><br/>
  Built with Flutter, Node.js, and MySQL
</p>

<p align="center">
  <em>UTH - Software Engineering Project 2026</em>
</p>

---

## Overview

**Language Learning App** is a full-stack mobile application designed to facilitate online language learning. The platform supports multiple user roles (Student, Teacher, Admin) and provides features such as interactive courses, quizzes with multiple question types, progress tracking, and content management.

### Key Highlights

- **Multi-platform Support**: Flutter-based mobile app for Android/iOS
- **Role-based Access Control**: Separate interfaces for Students, Teachers, and Admins
- **Interactive Learning**: Multiple quiz types including MCQ, Fill-in-the-blank, and Translation
- **Progress Tracking**: Real-time learning analytics and streak tracking
- **Content Management**: Teachers can create and manage courses, lessons, and quiz questions
- **Admin Dashboard**: User management, content moderation, and system statistics

---

## Table of Contents

- [Architecture](#architecture)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [Database Setup](#database-setup)
  - [Backend Setup](#backend-setup)
  - [Mobile App Setup](#mobile-app-setup)
- [API Documentation](#api-documentation)
- [Features](#features)
- [Security](#security)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)
- [License](#license)

---

## Architecture

```
┌─────────────────┐      ┌─────────────────┐      ┌─────────────────┐
│   Flutter App   │────▶│  Node.js API    │────▶│     MySQL       │
│   (Frontend)    │◀────│   (Backend)     │◀────│   (Database)    │
└─────────────────┘     └─────────────────┘      └─────────────────┘
        │                       │
        │              ┌────────┴────────┐
        │              │  JWT Auth       │
        │              │  Middleware     │
        └──────────────┴─────────────────┘
```

---

## Tech Stack

| Layer | Technology | Version |
|-------|------------|---------|
| **Frontend** | Flutter + Dart | 3.38.5 |
| **State Management** | Provider | 6.1.2 |
| **Backend** | Node.js + Express | 18+ |
| **Database** | MySQL | 8.0+ |
| **Authentication** | JWT (jsonwebtoken) | 9.0.2 |
| **Password Hashing** | bcryptjs | 2.4.3 |
| **Validation** | express-validator | 7.0.1 |

### Additional Libraries

**Flutter Dependencies:**
- `http` - HTTP client for API calls
- `shared_preferences` - Local storage
- `audioplayers` - Audio playback
- `fl_chart` - Charts and analytics visualization
- `cached_network_image` - Image caching

**Backend Dependencies:**
- `cors` - Cross-Origin Resource Sharing
- `mysql2` - MySQL driver with Promise support
- `uuid` - Unique identifier generation
- `dotenv` - Environment variable management

---

## Project Structure

```
language_learning_app/
│
├── backend/                          # Node.js REST API Server
│   ├── config/
│   │   └── database.js               # MySQL connection configuration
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
├── UI_UX Learning App/               # UI/UX Web Prototype (Vite + React)
│   ├── src/
│   │   └── components/               # React components
│   └── package.json
│
├── SPEC_ALIGNMENT.md                 # Specification alignment document
└── README.md                         # This file
```

---

## Getting Started

### Prerequisites

Ensure you have the following installed on your development machine:

| Tool | Version | Download |
|------|---------|----------|
| Flutter SDK | 3.38.5+ | [flutter.dev](https://flutter.dev/docs/get-started/install) |
| Node.js | 18+ | [nodejs.org](https://nodejs.org/) |
| MySQL Server | 8.0+ | [mysql.com](https://dev.mysql.com/downloads/) |
| Android Studio | Latest | [developer.android.com](https://developer.android.com/studio) |
| Java JDK | 17+ | [adoptium.net](https://adoptium.net/) |

### Database Setup

1. **Create the database:**

```sql
CREATE DATABASE language_learning_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

2. **Import the schema:**

```bash
mysql -u root -p language_learning_db < database/schema.sql
```

3. **Apply additional patches (if needed):**

```bash
mysql -u root -p language_learning_db < database/add_quiz_attempts.sql
mysql -u root -p language_learning_db < database/patch_course_approval_and_activity_type.sql
```

### Backend Setup

1. **Navigate to the backend directory:**

```bash
cd backend
```

2. **Install dependencies:**

```bash
npm install
```

3. **Configure environment variables:**

Create a `.env` file in the `backend/` directory:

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

4. **Seed default accounts (optional):**

```bash
node scripts/seed_admin_teacher.js
```

This creates the following test accounts:

| Role | Email | Password |
|------|-------|----------|
| Admin | admin@languageapp.com | admin123 |
| Teacher | teacher@languageapp.com | teacher123 |

5. **Start the server:**

```bash
# Development mode (with hot reload)
npm run dev

# Production mode
npm start
```

The server will be available at `http://localhost:3000`

### Mobile App Setup

1. **Navigate to the Flutter app directory:**

```bash
cd language_learning_app
```

2. **Install Flutter dependencies:**

```bash
flutter pub get
```

3. **Create an Android emulator:**

Open Android Studio → Device Manager → Create Device → Select `Pixel 4a` with API 33 (Android 13)

4. **Run the application:**

```bash
flutter run
```

### API Base URL Configuration

Configure the API base URL in the app based on your environment:

| Environment | Base URL |
|-------------|----------|
| Android Emulator | `http://10.0.2.2:3000/api` |
| iOS Simulator | `http://localhost:3000/api` |
| Physical Device | `http://YOUR_IP:3000/api` |

---

## API Documentation

### Authentication Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| `POST` | `/api/auth/register` | Register a new user |
| `POST` | `/api/auth/login` | Authenticate user |
| `GET` | `/api/auth/profile` | Get current user profile |
| `PUT` | `/api/auth/profile` | Update user profile |
| `POST` | `/api/auth/reset-password-request` | Request password reset email |
| `POST` | `/api/auth/reset-password` | Reset password with token |

### Course Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| `GET` | `/api/courses` | List all courses (with pagination) |
| `GET` | `/api/courses/:id` | Get course details |
| `POST` | `/api/courses` | Create course (Teacher) |
| `PUT` | `/api/courses/:id` | Update course |
| `DELETE` | `/api/courses/:id` | Delete course |
| `POST` | `/api/courses/:id/enroll` | Enroll in course |
| `POST` | `/api/courses/:id/request-approval` | Request course approval |

### Lesson & Quiz Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| `GET` | `/api/lessons/course/:courseId` | Get lessons by course |
| `GET` | `/api/lessons/:id` | Get lesson details |
| `POST` | `/api/lessons` | Create lesson (Teacher) |
| `PUT` | `/api/lessons/:id` | Update lesson |
| `DELETE` | `/api/lessons/:id` | Delete lesson |
| `GET` | `/api/lessons/quiz/:courseId` | Get quiz questions |
| `POST` | `/api/lessons/quiz-start` | Start quiz attempt |
| `POST` | `/api/lessons/quiz-submit` | Submit quiz answers |

### Admin Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| `GET` | `/api/admin/users` | List all users |
| `POST` | `/api/admin/users` | Create user |
| `PUT` | `/api/admin/users/:id` | Update user (lock/unlock) |
| `DELETE` | `/api/admin/users/:id` | Delete user |
| `GET` | `/api/admin/content/pending` | Get pending content |
| `POST` | `/api/admin/content/approve` | Approve content |
| `GET` | `/api/admin/stats` | Get system statistics |

### Progress Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| `GET` | `/api/progress/summary` | Get learning progress summary |
| `POST` | `/api/progress/add-xp` | Add experience points |
| `POST` | `/api/progress/log-activity` | Log learning activity |

---

## Features

### Student Features

- **Course Browsing**: Search, filter, and sort courses by various criteria
- **Interactive Quizzes**: Multiple question types (MCQ, Fill-in-the-blank, Translation)
- **Progress Tracking**: View learning statistics, streaks, and achievements
- **Profile Management**: Update personal information and preferences

### Teacher Features

- **Course Management**: Create, edit, and delete courses
- **Lesson Creation**: Build structured lessons with content
- **Quiz Builder**: Create quiz questions with multiple formats
- **Content Submission**: Submit content for admin approval

### Admin Features

- **User Management**: CRUD operations on user accounts
- **Account Control**: Lock/unlock user accounts
- **Content Moderation**: Review and approve pending content
- **System Analytics**: View platform statistics and metrics

### Additional Features (Beyond Specification)

- **Chat System**: Real-time messaging with teachers
- **Learning Schedule**: Calendar-based study planning
- **Dark Mode**: Theme customization
- **Flashcards**: Vocabulary learning cards
- **Listening Exercises**: Audio-based lessons

---

## Security

### Authentication & Authorization

- **JWT Tokens**: Secure token-based authentication with 7-day expiration
- **Password Hashing**: bcrypt with 10 salt rounds
- **Role-based Access**: Middleware guards for Student/Teacher/Admin routes

### Data Protection

- **SQL Injection Prevention**: Parameterized queries throughout
- **Input Validation**: express-validator on all endpoints
- **CORS Configuration**: Controlled cross-origin access

### Anti-Cheat Measures

- **Quiz Time Tracking**: Records start and end times for each attempt
- **Single Submission**: Prevents multiple submissions for the same quiz
- **Answer Logging**: Stores user responses for review

---

## Troubleshooting

| Issue | Solution |
|-------|----------|
| MySQL connection failed | Verify MySQL service is running: `net start mysql80` |
| Port 3000 already in use | Kill existing process: `taskkill /F /IM node.exe` |
| Flutter build failed | Clean and rebuild: `flutter clean && flutter pub get` |
| No emulators available | Create emulator in Android Studio Device Manager |
| API connection timeout | Check firewall settings and API base URL configuration |
| JWT token expired | Re-login to obtain a new token |

### Useful Commands

```bash
# Check Flutter environment
flutter doctor

# List connected devices
flutter devices

# Hot reload (while app is running)
r

# Hot restart (while app is running)
R

# Backend health check
curl http://localhost:3000/api/health
```

---

## Testing

### API Testing with cURL

```bash
# Health check
curl http://localhost:3000/api/health

# Register new user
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

# Login
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email": "test@example.com", "password": "password123"}'

# Get courses (with auth token)
curl -H "Authorization: Bearer YOUR_TOKEN" \
  http://localhost:3000/api/courses
```

---

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## License

This project is developed as part of the Software Engineering course at UTH University.

---

## Documentation

- **Specification Alignment**: [SPEC_ALIGNMENT.md](./SPEC_ALIGNMENT.md)
- **Backend Documentation**: [backend/README.md](./backend/README.md)
- **UI/UX Prototype**: [UI_UX Learning App/README.md](./UI_UX%20Learning%20App/README.md)

---

<p align="center">
  <strong>Language Learning App</strong><br/>
  <em>UTH - Software Engineering Project 2026</em>
</p>
