# Tài liệu Chức năng và Phân quyền - Language Learning App

## Mục lục

1. [Tổng quan hệ thống](#1-tổng-quan-hệ-thống)
2. [Phân quyền người dùng](#2-phân-quyền-người-dùng)
3. [Chức năng chi tiết theo Module](#3-chức-năng-chi-tiết-theo-module)
4. [Ma trận phân quyền](#4-ma-trận-phân-quyền)
5. [API Endpoints](#5-api-endpoints)
6. [Cấu trúc dữ liệu](#6-cấu-trúc-dữ-liệu)

---

## 1. Tổng quan hệ thống

### 1.1 Mô tả
**Language Learning App** là ứng dụng học ngôn ngữ trực tuyến với kiến trúc client-server:
- **Frontend**: Flutter (Android/iOS)
- **Backend**: Node.js + Express
- **Database**: MySQL 8.0+

### 1.2 Các vai trò người dùng
| Vai trò | Mã | Mô tả |
|---------|-----|-------|
| **Student** | `student` | Học viên - người dùng cơ bản, học tập và làm bài kiểm tra |
| **Teacher** | `teacher` | Giáo viên - tạo và quản lý nội dung khóa học |
| **Admin** | `admin` | Quản trị viên - quản lý toàn bộ hệ thống |

---

## 2. Phân quyền người dùng

### 2.1 Student (Học viên)

#### Quyền hạn:
- ✅ Đăng ký tài khoản mới
- ✅ Đăng nhập/Đăng xuất
- ✅ Xem và cập nhật thông tin cá nhân
- ✅ Đặt lại mật khẩu
- ✅ Xem danh sách khóa học đã xuất bản (`is_published = true`)
- ✅ Xem chi tiết khóa học và bài học
- ✅ Đăng ký khóa học
- ✅ Làm bài kiểm tra (Quiz)
- ✅ Xem tiến độ học tập cá nhân
- ✅ Nhắn tin với giáo viên (Chat)
- ✅ Cài đặt ứng dụng (thông báo, ngôn ngữ, dark mode...)

#### Hạn chế:
- ❌ Không thể tạo/sửa/xóa khóa học
- ❌ Không thể tạo/sửa/xóa bài học
- ❌ Không thể tạo câu hỏi quiz
- ❌ Không thể xem nội dung chưa xuất bản
- ❌ Không thể truy cập module Admin
- ❌ Không thể nhắn tin với học viên khác (chỉ với giáo viên)

---

### 2.2 Teacher (Giáo viên)

#### Quyền hạn:
**Kế thừa toàn bộ quyền của Student, cộng thêm:**

- ✅ Tạo khóa học mới
- ✅ Chỉnh sửa khóa học của mình
- ✅ Xóa khóa học của mình
- ✅ Gửi yêu cầu phê duyệt khóa học
- ✅ Xem khóa học chưa xuất bản của mình
- ✅ Tạo bài học mới cho khóa học của mình
- ✅ Chỉnh sửa bài học của mình
- ✅ Xóa bài học của mình
- ✅ Tạo câu hỏi quiz
- ✅ Chỉnh sửa câu hỏi quiz của mình
- ✅ Xóa câu hỏi quiz của mình
- ✅ Xem danh sách câu hỏi quiz (bao gồm chưa xuất bản)
- ✅ Nhắn tin với học viên và giáo viên khác

#### Hạn chế:
- ❌ Không thể tự xuất bản khóa học (cần Admin phê duyệt)
- ❌ Không thể sửa/xóa khóa học của giáo viên khác
- ❌ Không thể truy cập quản lý người dùng
- ❌ Không thể khóa/mở khóa tài khoản

---

### 2.3 Admin (Quản trị viên)

#### Quyền hạn:
**Kế thừa toàn bộ quyền của Teacher, cộng thêm:**

- ✅ Xem danh sách tất cả người dùng
- ✅ Tạo tài khoản người dùng mới (student/teacher/admin)
- ✅ Chỉnh sửa thông tin người dùng
- ✅ Khóa/Mở khóa tài khoản người dùng
- ✅ Xóa tài khoản người dùng
- ✅ Xem danh sách nội dung chờ phê duyệt
- ✅ Phê duyệt khóa học
- ✅ Phê duyệt bài học
- ✅ Phê duyệt câu hỏi quiz
- ✅ Xuất bản trực tiếp khi tạo khóa học (không cần phê duyệt)
- ✅ Chỉnh sửa/Xóa bất kỳ khóa học nào
- ✅ Chỉnh sửa/Xóa bất kỳ bài học nào
- ✅ Chỉnh sửa/Xóa bất kỳ câu hỏi quiz nào
- ✅ Xem tất cả nội dung (bao gồm chưa xuất bản)

---

## 3. Chức năng chi tiết theo Module

### 3.1 Module Xác thực (Authentication)

| Chức năng | Mô tả | Student | Teacher | Admin |
|-----------|-------|---------|---------|-------|
| Đăng ký | Tạo tài khoản mới với thông tin cá nhân | ✅ | ✅ | ✅ |
| Đăng nhập | Xác thực email/password, nhận JWT token | ✅ | ✅ | ✅ |
| Xem hồ sơ | Xem thông tin cá nhân và thống kê | ✅ | ✅ | ✅ |
| Cập nhật hồ sơ | Sửa tên, avatar, ngày sinh, giới tính... | ✅ | ✅ | ✅ |
| Yêu cầu reset mật khẩu | Gửi yêu cầu reset qua email | ✅ | ✅ | ✅ |
| Đặt lại mật khẩu | Xác nhận reset với token | ✅ | ✅ | ✅ |

**Chi tiết thông tin người dùng:**
- Email (unique, required)
- Mật khẩu (min 6 ký tự, hashed với bcrypt)
- Tên hiển thị (min 2 ký tự)
- Ngày sinh
- Giới tính (male/female/other)
- Ngôn ngữ chính
- Ảnh đại diện (URL)
- Trạng thái khóa (is_locked)
- Vai trò (student/teacher/admin)

---

### 3.2 Module Khóa học (Courses)

| Chức năng | Mô tả | Student | Teacher | Admin |
|-----------|-------|---------|---------|-------|
| Xem danh sách khóa học | Lọc theo ngôn ngữ, cấp độ, tìm kiếm | ✅ (published) | ✅ (+ unpublished của mình) | ✅ (all) |
| Xem chi tiết khóa học | Thông tin, bài học, đánh giá | ✅ (published) | ✅ (+ unpublished của mình) | ✅ (all) |
| Tạo khóa học | Tạo mới với title, description, level... | ❌ | ✅ | ✅ |
| Sửa khóa học | Cập nhật thông tin khóa học | ❌ | ✅ (của mình) | ✅ (all) |
| Xóa khóa học | Xóa khóa học và dữ liệu liên quan | ❌ | ✅ (của mình) | ✅ (all) |
| Đăng ký khóa học | Ghi danh vào khóa học | ✅ | ✅ | ✅ |
| Gửi yêu cầu phê duyệt | Gửi khóa học cho Admin duyệt | ❌ | ✅ | ✅ |

**Thuộc tính khóa học:**
- ID (UUID)
- Tiêu đề (min 3 ký tự)
- Mô tả (min 10 ký tự)
- Ngôn ngữ (English, Japanese, Korean...)
- Cấp độ (beginner/intermediate/advanced)
- Hình ảnh (URL hoặc emoji)
- Giáo viên (teacher_id, teacher_name)
- Tổng số bài học
- Số người đăng ký
- Đánh giá (rating)
- Trạng thái xuất bản (is_published)
- Tags (nhiều)

**Bộ lọc và sắp xếp:**
- Lọc theo ngôn ngữ
- Lọc theo cấp độ
- Tìm kiếm theo tiêu đề/mô tả
- Sắp xếp: mới nhất, phổ biến nhất, đánh giá cao, số bài học, cấp độ

---

### 3.3 Module Bài học (Lessons)

| Chức năng | Mô tả | Student | Teacher | Admin |
|-----------|-------|---------|---------|-------|
| Xem danh sách bài học | Theo khóa học | ✅ (published) | ✅ (+ unpublished) | ✅ (all) |
| Xem chi tiết bài học | Nội dung, từ vựng, bài tập | ✅ | ✅ | ✅ |
| Tạo bài học | Thêm bài học vào khóa học | ❌ | ✅ (khóa học của mình) | ✅ (all) |
| Sửa bài học | Cập nhật nội dung | ❌ | ✅ (của mình) | ✅ (all) |
| Xóa bài học | Xóa bài học | ❌ | ✅ (của mình) | ✅ (all) |

**Thuộc tính bài học:**
- ID (UUID)
- Khóa học (course_id)
- Tiêu đề (min 3 ký tự)
- Mô tả (min 5 ký tự)
- Loại (vocabulary/grammar/listening/speaking/reading)
- Thứ tự (order_index)
- Thời lượng (phút)
- Video URL
- Audio URL
- Trạng thái xuất bản (is_published)

**Nội dung bài học (Lesson Contents - Từ vựng):**
- Từ/cụm từ
- Bản dịch
- Phiên âm
- Câu ví dụ
- Dịch câu ví dụ
- Audio URL
- Hình ảnh URL

---

### 3.4 Module Bài tập & Quiz (Exercises & Quiz)

| Chức năng | Mô tả | Student | Teacher | Admin |
|-----------|-------|---------|---------|-------|
| Làm bài kiểm tra | Trả lời câu hỏi quiz | ✅ | ✅ | ✅ |
| Xem kết quả quiz | Điểm số, thời gian, chi tiết | ✅ | ✅ | ✅ |
| Xem danh sách câu hỏi | Quản lý câu hỏi theo khóa học | ❌ | ✅ (khóa học của mình) | ✅ (all) |
| Tạo câu hỏi quiz | Thêm câu hỏi mới | ❌ | ✅ | ✅ |
| Sửa câu hỏi quiz | Cập nhật nội dung | ❌ | ✅ (của mình) | ✅ (all) |
| Xóa câu hỏi quiz | Xóa câu hỏi | ❌ | ✅ (của mình) | ✅ (all) |
| Bắt đầu quiz | Ghi nhận thời gian bắt đầu | ✅ | ✅ | ✅ |
| Nộp quiz | Tính điểm và ghi nhận | ✅ | ✅ | ✅ |

**Loại câu hỏi (Question Types):**
| Loại | Mã | Mô tả |
|------|-----|-------|
| Trắc nghiệm | `multiple_choice` | Chọn 1 đáp án đúng từ nhiều lựa chọn |
| Đúng/Sai | `true_false` | Xác định câu đúng hay sai |
| Ghép nối | `matching` | Ghép các cặp tương ứng |
| Điền chỗ trống | `fill_blank` | Điền từ/cụm từ còn thiếu |

**Độ khó (Difficulty):**
- Easy (Dễ)
- Medium (Trung bình)
- Hard (Khó)

**Thuộc tính câu hỏi:**
- ID (UUID)
- Khóa học (course_id)
- Bài học (lesson_id - optional)
- Nội dung câu hỏi (min 5 ký tự)
- Các lựa chọn (JSON array)
- Index đáp án đúng
- Giải thích
- Audio URL
- Loại câu hỏi
- Độ khó
- Trạng thái xuất bản

---

### 3.5 Module Tiến độ học tập (Progress)

| Chức năng | Mô tả | Student | Teacher | Admin |
|-----------|-------|---------|---------|-------|
| Xem tiến độ tổng | XP, streak, từ đã học, bài đã hoàn thành | ✅ | ✅ | ✅ |
| Xem tiến độ khóa học | % hoàn thành từng khóa | ✅ | ✅ | ✅ |
| Ghi nhận hoạt động | Log lesson, quiz, exercise... | ✅ | ✅ | ✅ |
| Thêm XP | Cộng điểm kinh nghiệm | ✅ | ✅ | ✅ |

**Thống kê tiến độ:**
- Tổng XP (điểm kinh nghiệm)
- Streak hiện tại (ngày liên tiếp học)
- Streak dài nhất
- Số từ đã học
- Số bài học đã hoàn thành
- Số quiz đã làm
- Điểm trung bình
- Tổng thời gian học (phút)
- Ngày hoạt động gần nhất

**Loại hoạt động (Activity Types):**
- `lesson` - Hoàn thành bài học
- `quiz` - Làm bài kiểm tra
- `exercise` - Làm bài tập
- `flashcard` - Học flashcard
- `app` - Hoạt động trong app

---

### 3.6 Module Nhắn tin (Chat)

| Chức năng | Mô tả | Student | Teacher | Admin |
|-----------|-------|---------|---------|-------|
| Xem danh sách giáo viên | Để bắt đầu chat | ✅ | ✅ | ✅ |
| Xem contacts | Danh sách người đã chat | ✅ | ✅ | ✅ |
| Xem tin nhắn | Lịch sử chat với 1 người | ✅ | ✅ | ✅ |
| Gửi tin nhắn | Gửi text/audio/image | ✅ (chỉ với teacher) | ✅ (all) | ✅ (all) |
| Đánh dấu đã đọc | Mark messages as read | ✅ | ✅ | ✅ |

**Quy tắc chat:**
- Student chỉ có thể chat với Teacher hoặc Admin
- Teacher có thể chat với Student và Teacher khác
- Admin có thể chat với tất cả

**Loại tin nhắn:**
- `text` - Văn bản
- `audio` - Tin nhắn thoại
- `image` - Hình ảnh

**Thuộc tính tin nhắn:**
- ID (UUID)
- Người gửi (sender_id)
- Người nhận (receiver_id)
- Nội dung
- Loại
- Media URL
- Trạng thái đọc (is_read)
- Thời gian tạo

---

### 3.7 Module Quản trị (Admin)

| Chức năng | Mô tả | Student | Teacher | Admin |
|-----------|-------|---------|---------|-------|
| **Quản lý người dùng** ||||
| Xem danh sách người dùng | Tất cả users | ❌ | ❌ | ✅ |
| Tạo tài khoản | Student/Teacher/Admin | ❌ | ❌ | ✅ |
| Sửa tài khoản | Tên, vai trò, khóa/mở | ❌ | ❌ | ✅ |
| Xóa tài khoản | Xóa vĩnh viễn | ❌ | ❌ | ✅ |
| Khóa/Mở khóa | Lock/Unlock account | ❌ | ❌ | ✅ |
| **Kiểm duyệt nội dung** ||||
| Xem nội dung chờ duyệt | Courses, lessons, questions | ❌ | ❌ | ✅ |
| Phê duyệt khóa học | Approve course | ❌ | ❌ | ✅ |
| Phê duyệt bài học | Approve lesson | ❌ | ❌ | ✅ |
| Phê duyệt câu hỏi | Approve quiz question | ❌ | ❌ | ✅ |

---

### 3.8 Module Cài đặt (Settings)

| Chức năng | Mô tả | Student | Teacher | Admin |
|-----------|-------|---------|---------|-------|
| Mục tiêu học hàng ngày | Đặt số phút/ngày | ✅ | ✅ | ✅ |
| Thông báo | Bật/tắt notifications | ✅ | ✅ | ✅ |
| Giờ nhắc nhở | Đặt giờ reminder | ✅ | ✅ | ✅ |
| Ngôn ngữ app | Đổi language | ✅ | ✅ | ✅ |
| Dark mode | Bật/tắt chế độ tối | ✅ | ✅ | ✅ |
| Âm thanh | Bật/tắt sound | ✅ | ✅ | ✅ |

---

## 4. Ma trận phân quyền

### 4.1 Tổng quan quyền theo Middleware

| Middleware | Yêu cầu | Áp dụng cho |
|------------|---------|-------------|
| `authenticateToken` | Phải đăng nhập (có JWT token hợp lệ) | Hầu hết các routes |
| `optionalAuth` | Đăng nhập không bắt buộc | Xem courses, lessons công khai |
| `requireTeacher` | Phải là Teacher hoặc Admin | Tạo/sửa/xóa content |
| `requireAdmin` | Phải là Admin | Quản lý users, phê duyệt |

### 4.2 Chi tiết ma trận quyền

```
┌─────────────────────────────────┬─────────┬─────────┬─────────┐
│ Chức năng                       │ Student │ Teacher │  Admin  │
├─────────────────────────────────┼─────────┼─────────┼─────────┤
│ AUTHENTICATION                  │         │         │         │
├─────────────────────────────────┼─────────┼─────────┼─────────┤
│ Đăng ký/Đăng nhập               │    ✅    │    ✅    │    ✅    │
│ Xem/Sửa profile cá nhân         │    ✅    │    ✅    │    ✅    │
│ Reset mật khẩu                  │    ✅    │    ✅    │    ✅    │
├─────────────────────────────────┼─────────┼─────────┼─────────┤
│ COURSES                         │         │         │         │
├─────────────────────────────────┼─────────┼─────────┼─────────┤
│ Xem khóa học published          │    ✅    │    ✅    │    ✅    │
│ Xem khóa học unpublished        │    ❌    │ ✅(own) │    ✅    │
│ Tạo khóa học                    │    ❌    │    ✅    │    ✅    │
│ Sửa khóa học của mình           │    ❌    │    ✅    │    ✅    │
│ Sửa khóa học người khác         │    ❌    │    ❌    │    ✅    │
│ Xóa khóa học của mình           │    ❌    │    ✅    │    ✅    │
│ Xóa khóa học người khác         │    ❌    │    ❌    │    ✅    │
│ Đăng ký khóa học                │    ✅    │    ✅    │    ✅    │
│ Yêu cầu phê duyệt               │    ❌    │    ✅    │    ✅    │
│ Tự động publish khi tạo         │    ❌    │    ❌    │    ✅    │
├─────────────────────────────────┼─────────┼─────────┼─────────┤
│ LESSONS                         │         │         │         │
├─────────────────────────────────┼─────────┼─────────┼─────────┤
│ Xem bài học published           │    ✅    │    ✅    │    ✅    │
│ Xem bài học unpublished         │    ❌    │    ✅    │    ✅    │
│ Tạo bài học                     │    ❌    │ ✅(own) │    ✅    │
│ Sửa bài học của mình            │    ❌    │    ✅    │    ✅    │
│ Sửa bài học người khác          │    ❌    │    ❌    │    ✅    │
│ Xóa bài học của mình            │    ❌    │    ✅    │    ✅    │
│ Xóa bài học người khác          │    ❌    │    ❌    │    ✅    │
├─────────────────────────────────┼─────────┼─────────┼─────────┤
│ QUIZ                            │         │         │         │
├─────────────────────────────────┼─────────┼─────────┼─────────┤
│ Làm quiz                        │    ✅    │    ✅    │    ✅    │
│ Xem danh sách câu hỏi           │    ❌    │ ✅(own) │    ✅    │
│ Tạo câu hỏi                     │    ❌    │    ✅    │    ✅    │
│ Sửa câu hỏi của mình            │    ❌    │    ✅    │    ✅    │
│ Sửa câu hỏi người khác          │    ❌    │    ❌    │    ✅    │
│ Xóa câu hỏi của mình            │    ❌    │    ✅    │    ✅    │
│ Xóa câu hỏi người khác          │    ❌    │    ❌    │    ✅    │
├─────────────────────────────────┼─────────┼─────────┼─────────┤
│ PROGRESS                        │         │         │         │
├─────────────────────────────────┼─────────┼─────────┼─────────┤
│ Xem tiến độ cá nhân             │    ✅    │    ✅    │    ✅    │
│ Ghi nhận hoạt động              │    ✅    │    ✅    │    ✅    │
├─────────────────────────────────┼─────────┼─────────┼─────────┤
│ CHAT                            │         │         │         │
├─────────────────────────────────┼─────────┼─────────┼─────────┤
│ Xem danh sách giáo viên         │    ✅    │    ✅    │    ✅    │
│ Chat với Teacher                │    ✅    │    ✅    │    ✅    │
│ Chat với Student                │    ❌    │    ✅    │    ✅    │
│ Chat với Student khác           │    ❌    │    ❌    │    ❌    │
├─────────────────────────────────┼─────────┼─────────┼─────────┤
│ ADMIN                           │         │         │         │
├─────────────────────────────────┼─────────┼─────────┼─────────┤
│ Xem danh sách users             │    ❌    │    ❌    │    ✅    │
│ Tạo tài khoản                   │    ❌    │    ❌    │    ✅    │
│ Sửa tài khoản                   │    ❌    │    ❌    │    ✅    │
│ Xóa tài khoản                   │    ❌    │    ❌    │    ✅    │
│ Khóa/Mở khóa tài khoản          │    ❌    │    ❌    │    ✅    │
│ Xem nội dung chờ duyệt          │    ❌    │    ❌    │    ✅    │
│ Phê duyệt nội dung              │    ❌    │    ❌    │    ✅    │
└─────────────────────────────────┴─────────┴─────────┴─────────┘
```

---

## 5. API Endpoints

### 5.1 Authentication (`/api/auth`)

| Method | Endpoint | Mô tả | Auth |
|--------|----------|-------|------|
| `POST` | `/register` | Đăng ký tài khoản | Không |
| `POST` | `/login` | Đăng nhập | Không |
| `GET` | `/profile` | Lấy thông tin profile | ✅ |
| `PUT` | `/profile` | Cập nhật profile | ✅ |
| `POST` | `/reset-password-request` | Yêu cầu reset password | Không |
| `POST` | `/reset-password` | Xác nhận reset password | Không |

### 5.2 Courses (`/api/courses`)

| Method | Endpoint | Mô tả | Auth |
|--------|----------|-------|------|
| `GET` | `/` | Danh sách khóa học | Optional |
| `GET` | `/:id` | Chi tiết khóa học | Optional |
| `POST` | `/` | Tạo khóa học mới | Teacher+ |
| `PUT` | `/:id` | Cập nhật khóa học | Teacher+ |
| `DELETE` | `/:id` | Xóa khóa học | Teacher+ |
| `POST` | `/:id/enroll` | Đăng ký khóa học | ✅ |
| `POST` | `/:id/request-approval` | Gửi yêu cầu phê duyệt | Teacher+ |

### 5.3 Lessons (`/api/lessons`)

| Method | Endpoint | Mô tả | Auth |
|--------|----------|-------|------|
| `GET` | `/course/:courseId` | Bài học theo khóa học | Optional |
| `GET` | `/:id` | Chi tiết bài học | Optional |
| `POST` | `/` | Tạo bài học | Teacher+ |
| `PUT` | `/:id` | Cập nhật bài học | Teacher+ |
| `DELETE` | `/:id` | Xóa bài học | Teacher+ |
| `GET` | `/quiz/:courseId` | Câu hỏi quiz (random) | Optional |
| `GET` | `/quiz-questions` | Danh sách câu hỏi (manage) | Teacher+ |
| `POST` | `/quiz-questions` | Tạo câu hỏi | Teacher+ |
| `PUT` | `/quiz-questions/:id` | Sửa câu hỏi | Teacher+ |
| `DELETE` | `/quiz-questions/:id` | Xóa câu hỏi | Teacher+ |
| `POST` | `/quiz-start` | Bắt đầu làm quiz | ✅ |
| `POST` | `/quiz-submit` | Nộp bài quiz | ✅ |

### 5.4 Progress (`/api/progress`)

| Method | Endpoint | Mô tả | Auth |
|--------|----------|-------|------|
| `GET` | `/` | Tiến độ tổng | ✅ |
| `GET` | `/courses` | Tiến độ theo khóa học | ✅ |
| `POST` | `/xp` | Thêm XP | ✅ |
| `POST` | `/activity` | Ghi nhận hoạt động | ✅ |

### 5.5 Chat (`/api/chat`)

| Method | Endpoint | Mô tả | Auth |
|--------|----------|-------|------|
| `GET` | `/teachers` | Danh sách giáo viên | ✅ |
| `GET` | `/contacts` | Danh sách contacts | ✅ |
| `GET` | `/messages/:partnerId` | Tin nhắn với 1 người | ✅ |
| `POST` | `/messages` | Gửi tin nhắn | ✅ |
| `POST` | `/messages/:partnerId/read` | Đánh dấu đã đọc | ✅ |

### 5.6 Admin (`/api/admin`)

| Method | Endpoint | Mô tả | Auth |
|--------|----------|-------|------|
| `GET` | `/users` | Danh sách người dùng | Admin |
| `POST` | `/users` | Tạo người dùng | Admin |
| `PUT` | `/users/:id` | Cập nhật người dùng | Admin |
| `DELETE` | `/users/:id` | Xóa người dùng | Admin |
| `GET` | `/content/pending` | Nội dung chờ duyệt | Admin |
| `POST` | `/content/approve` | Phê duyệt nội dung | Admin |

---

## 6. Cấu trúc dữ liệu

### 6.1 Sơ đồ các bảng chính

```
┌─────────────┐     ┌─────────────────┐     ┌─────────────┐
│   users     │────<│  user_settings  │     │   courses   │
└─────────────┘     └─────────────────┘     └─────────────┘
      │                                           │
      │         ┌─────────────────┐               │
      └────────<│  user_progress  │               │
                └─────────────────┘               │
                                                  │
                ┌─────────────────┐               │
                │course_approval_ │>──────────────┘
                │    requests     │
                └─────────────────┘
                                                  │
      ┌─────────────────────────────────────────<┘
      │
      ▼
┌─────────────┐     ┌─────────────────┐     ┌─────────────┐
│   lessons   │────<│ lesson_contents │     │ exercises   │
└─────────────┘     └─────────────────┘     └─────────────┘
      │
      │         ┌─────────────────┐
      └────────<│ quiz_questions  │
                └─────────────────┘
```

### 6.2 Chi tiết các bảng

| Bảng | Mô tả | Quan hệ |
|------|-------|---------|
| `users` | Người dùng | 1-1 với settings, progress |
| `user_settings` | Cài đặt người dùng | N-1 với users |
| `user_progress` | Tiến độ học tập | N-1 với users |
| `password_reset_tokens` | Token reset mật khẩu | N-1 với users |
| `courses` | Khóa học | 1-N với lessons, N-1 với users (teacher) |
| `course_tags` | Tags của khóa học | N-1 với courses |
| `course_approval_requests` | Yêu cầu phê duyệt | N-1 với courses, users |
| `lessons` | Bài học | N-1 với courses |
| `lesson_contents` | Nội dung bài học (từ vựng) | N-1 với lessons |
| `exercises` | Bài tập | N-1 với lessons |
| `quiz_questions` | Câu hỏi quiz | N-1 với courses, lessons |
| `quiz_attempts` | Lượt làm quiz | N-1 với users, courses, lessons |
| `user_course_progress` | Tiến độ theo khóa | N-1 với users, courses |
| `learning_activities` | Lịch sử hoạt động | N-1 với users, courses, lessons |
| `study_schedules` | Lịch học | N-1 với users, courses, lessons |
| `chat_messages` | Tin nhắn chat | N-1 với users (sender, receiver) |

---

## Ghi chú

- **✅** = Có quyền
- **❌** = Không có quyền  
- **✅ (own)** = Chỉ có quyền với dữ liệu của mình
- **Teacher+** = Teacher hoặc Admin
- **Admin** = Chỉ Admin
- **Optional** = Có thể xem không cần đăng nhập (chỉ dữ liệu published)

---

*Tài liệu được tạo: 23/01/2026*  
*Dự án: Language Learning App - UTH Software Engineering 2026*
