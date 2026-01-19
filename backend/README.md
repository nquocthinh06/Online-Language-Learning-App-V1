# Language Learning API

REST API server for the Language Learning App built with Node.js + Express + MySQL.

## Quick Start

```bash
# 1. Install dependencies
npm install

# 2. Configure database
# Edit .env file with your MySQL credentials

# 3. Run MySQL schema
# Open database/schema.sql in MySQL Workbench and execute

# 4. Start server
npm start
```

Server runs at: `http://localhost:3000`

---

## API Endpoints

### Authentication
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/auth/register` | Register new user |
| POST | `/api/auth/login` | Login |
| GET | `/api/auth/profile` | Get profile (auth required) |

### Courses
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/courses` | List all courses |
| GET | `/api/courses/:id` | Get course detail |
| POST | `/api/courses/:id/enroll` | Enroll in course |

### Lessons
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/lessons/course/:courseId` | Get lessons by course |
| GET | `/api/lessons/:id` | Get lesson with contents |
| GET | `/api/lessons/quiz/:courseId` | Get quiz questions |

### Progress
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/progress` | Get user progress |
| GET | `/api/progress/courses` | Get enrolled courses |
| POST | `/api/progress/xp` | Add XP |
| POST | `/api/progress/activity` | Log activity |

---

## Example Requests

### Register
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"123456","displayName":"Test User"}'
```

### Login
```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"123456"}'
```

### Get Courses
```bash
curl http://localhost:3000/api/courses
```
