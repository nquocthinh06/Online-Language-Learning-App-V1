<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.38.5-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Node.js-18+-339933?style=for-the-badge&logo=nodedotjs&logoColor=white" alt="Node.js"/>
  <img src="https://img.shields.io/badge/MySQL-8.0-4479A1?style=for-the-badge&logo=mysql&logoColor=white" alt="MySQL"/>
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android"/>
</p>

<h1 align="center">🎓 Language Learning App</h1>

<p align="center">
  <strong>Ứng dụng học ngôn ngữ trực tuyến đa nền tảng</strong><br/>
  Xây dựng với Flutter, Node.js và MySQL
</p>

<p align="center">
  <em>UTH - Dự án Công nghệ phần mềm 2026</em>
</p>

---

## 📋 Mục lục

- [Tổng quan](#-tổng-quan)
- [Tính năng chính](#-tính-năng-chính)
- [Đặc tả Use Cases (UC)](#-đặc-tả-use-cases-uc)
- [Kiến trúc hệ thống](#-kiến-trúc-hệ-thống)
- [Công nghệ sử dụng](#-công-nghệ-sử-dụng)
- [Cấu trúc dự án](#-cấu-trúc-dự-án)
- [Hướng dẫn cài đặt](#-hướng-dẫn-cài-đặt)
- [API Documentation](#-api-documentation)
- [Database Schema](#-database-schema)
- [Bảo mật](#-bảo-mật)
- [Xử lý sự cố](#-xử-lý-sự-cố)

---

## 📖 Tổng quan

### Giới thiệu

**Language Learning App** là ứng dụng di động full-stack được thiết kế để hỗ trợ học ngôn ngữ trực tuyến. Nền tảng hỗ trợ nhiều vai trò người dùng (Student, Teacher, Admin) với các tính năng học tập tương tác, kiểm tra đánh giá, theo dõi tiến độ và quản lý nội dung toàn diện.

### Mục tiêu dự án

1. **Cung cấp nền tảng học ngôn ngữ hiệu quả** với nhiều loại bài học và bài tập đa dạng
2. **Hỗ trợ đa vai trò** cho học viên, giáo viên và quản trị viên
3. **Theo dõi và phân tích tiến độ học tập** giúp người học cải thiện hiệu quả
4. **Quản lý nội dung linh hoạt** cho phép giáo viên tạo và quản lý khóa học
5. **Đảm bảo chất lượng nội dung** thông qua quy trình kiểm duyệt

### Đối tượng sử dụng

| Vai trò | Mô tả |
|---------|-------|
| **Student (Học viên)** | Người học ngôn ngữ, đăng ký khóa học, làm bài tập và theo dõi tiến độ |
| **Teacher (Giáo viên)** | Tạo khóa học, quản lý bài học, câu hỏi quiz và tương tác với học viên |
| **Admin (Quản trị viên)** | Quản lý toàn hệ thống, kiểm duyệt nội dung, quản lý người dùng |

### Điểm nổi bật

| Tính năng | Mô tả |
|-----------|-------|
| **Phân quyền theo vai trò** | Giao diện và chức năng riêng biệt cho Student, Teacher và Admin |
| **Học tập đa dạng** | Từ vựng, ngữ pháp, nghe, nói, đọc với Flashcard, Quiz tương tác |
| **Kiểm tra đánh giá** | Trắc nghiệm (MCQ), Điền từ, Đúng/Sai, Matching |
| **Theo dõi tiến độ** | XP, Streak, thống kê học tập chi tiết theo thời gian |
| **Quản lý nội dung** | Teacher tạo khóa học, bài học, câu hỏi quiz với quy trình duyệt |
| **Dashboard Admin** | Quản lý người dùng, kiểm duyệt nội dung, thống kê hệ thống |
| **Chat realtime** | Nhắn tin trực tiếp giữa học viên và giáo viên |
| **Lịch học** | Lên kế hoạch và nhắc nhở học tập |

> ⚠️ **Lưu ý**: Dự án được phát triển và test trên **Android Emulator**

---

## ✨ Tính năng chính

### 1. Chức năng cho Học viên (Student)

| STT | Chức năng | Mô tả chi tiết |
|-----|-----------|----------------|
| 1 | **Đăng ký/Đăng nhập** | Tạo tài khoản mới, đăng nhập với email/password, đặt lại mật khẩu |
| 2 | **Quản lý hồ sơ cá nhân** | Cập nhật thông tin, avatar, ngôn ngữ học tập |
| 3 | **Duyệt khóa học** | Xem danh sách khóa học, tìm kiếm, lọc theo ngôn ngữ/cấp độ |
| 4 | **Đăng ký khóa học** | Enroll vào khóa học, xem chi tiết khóa học |
| 5 | **Học bài học** | Xem nội dung bài học (từ vựng, ngữ pháp, audio) |
| 6 | **Làm bài tập** | Flashcard, Fill-in-the-blank, Listening exercises |
| 7 | **Làm Quiz** | Bài kiểm tra trắc nghiệm với nhiều loại câu hỏi |
| 8 | **Xem tiến độ** | Thống kê XP, streak, bài học hoàn thành, điểm trung bình |
| 9 | **Chat với giáo viên** | Nhắn tin trực tiếp với giáo viên của khóa học |
| 10 | **Lịch học** | Xem và quản lý lịch học tập cá nhân |
| 11 | **Cài đặt ứng dụng** | Dark mode, thông báo, ngôn ngữ giao diện |

### 2. Chức năng cho Giáo viên (Teacher)

| STT | Chức năng | Mô tả chi tiết |
|-----|-----------|----------------|
| 1 | **Tạo khóa học** | Tạo khóa học mới với tiêu đề, mô tả, ngôn ngữ, cấp độ |
| 2 | **Quản lý bài học** | Thêm, sửa, xóa bài học trong khóa học |
| 3 | **Tạo nội dung từ vựng** | Thêm từ vựng với phát âm, ví dụ, audio |
| 4 | **Tạo câu hỏi Quiz** | Tạo câu hỏi MCQ, True/False, Fill-blank với giải thích |
| 5 | **Gửi yêu cầu phê duyệt** | Submit khóa học/bài học để Admin duyệt |
| 6 | **Xem thống kê** | Thống kê học viên đăng ký, tiến độ học tập |
| 7 | **Chat với học viên** | Hỗ trợ và trả lời thắc mắc của học viên |

### 3. Chức năng cho Quản trị viên (Admin)

| STT | Chức năng | Mô tả chi tiết |
|-----|-----------|----------------|
| 1 | **Quản lý người dùng** | CRUD người dùng, phân vai trò, khóa/mở khóa tài khoản |
| 2 | **Kiểm duyệt nội dung** | Duyệt/Từ chối khóa học, bài học, câu hỏi quiz |
| 3 | **Quản lý khóa học** | Xem, sửa, xóa tất cả khóa học trong hệ thống |
| 4 | **Dashboard thống kê** | Tổng quan số liệu: user, course, lesson, hoạt động |
| 5 | **Phân tích học viên** | Thống kê chi tiết hoạt động học tập |
| 6 | **Quản lý hệ thống** | Cấu hình chung, bảo trì hệ thống |

### 4. Chức năng hệ thống

| STT | Chức năng | Mô tả chi tiết |
|-----|-----------|----------------|
| 1 | **Xác thực JWT** | Token-based authentication với refresh token |
| 2 | **Phân quyền RBAC** | Role-based access control cho API |
| 3 | **Mã hóa mật khẩu** | Bcrypt hashing với salt rounds |
| 4 | **Reset mật khẩu** | Token-based password recovery qua email |
| 5 | **Theo dõi hoạt động** | Log learning activities và thời gian học |

---

## 📊 Đặc tả Use Cases (UC)

### Sơ đồ Use Case tổng quan

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                            LANGUAGE LEARNING APP                                │
│                                                                                 │
│  ┌──────────┐                                              ┌──────────┐        │
│  │ Student  │                                              │ Teacher  │        │
│  └────┬─────┘                                              └────┬─────┘        │
│       │                                                         │              │
│       ├── UC01: Đăng ký tài khoản                               │              │
│       ├── UC02: Đăng nhập hệ thống ◄────────────────────────────┤              │
│       ├── UC03: Quản lý hồ sơ cá nhân ◄─────────────────────────┤              │
│       ├── UC04: Duyệt và đăng ký khóa học                       │              │
│       ├── UC05: Học bài học                                     │              │
│       ├── UC06: Làm bài kiểm tra Quiz                           │              │
│       ├── UC07: Xem tiến độ học tập                             │              │
│       ├── UC08: Chat với giáo viên ◄────────────────────────────┤              │
│       │                                                         │              │
│       │                                  ┌── UC09: Tạo khóa học ┘              │
│       │                                  ├── UC10: Quản lý bài học             │
│       │                                  ├── UC11: Tạo câu hỏi Quiz            │
│       │                                  └── UC12: Gửi yêu cầu duyệt nội dung  │
│       │                                                         │              │
│       │                                              ┌──────────┘              │
│       │                                              │                         │
│       │                                        ┌─────▼─────┐                   │
│       │                                        │   Admin   │                   │
│       │                                        └─────┬─────┘                   │
│       │                                              │                         │
│       └──────────────────────────────────────────────┼── UC02: Đăng nhập       │
│                                                      ├── UC13: Quản lý user    │
│                                                      ├── UC14: Kiểm duyệt ND   │
│                                                      └── UC15: Xem thống kê    │
│                                                                                 │
└─────────────────────────────────────────────────────────────────────────────────┘
```

---

### UC01: Đăng ký tài khoản

| Mục | Chi tiết |
|-----|----------|
| **Mã UC** | UC01 |
| **Tên UC** | Đăng ký tài khoản |
| **Tác nhân** | Student (Guest) |
| **Mô tả** | Người dùng mới tạo tài khoản để sử dụng hệ thống |
| **Điều kiện tiên quyết** | Người dùng chưa có tài khoản trong hệ thống |
| **Luồng chính** | 1. Người dùng mở ứng dụng và chọn "Đăng ký"<br/>2. Hệ thống hiển thị form đăng ký<br/>3. Người dùng nhập: Email, Mật khẩu, Họ tên, Ngày sinh, Giới tính, Ngôn ngữ mẹ đẻ<br/>4. Người dùng nhấn "Đăng ký"<br/>5. Hệ thống validate dữ liệu<br/>6. Hệ thống tạo tài khoản và khởi tạo dữ liệu mặc định (settings, progress)<br/>7. Hệ thống chuyển đến màn hình đăng nhập với thông báo thành công |
| **Luồng thay thế** | 5a. Email đã tồn tại → Hiển thị lỗi "Email đã được sử dụng"<br/>5b. Dữ liệu không hợp lệ → Hiển thị lỗi validation |
| **Điều kiện kết thúc** | Tài khoản được tạo thành công trong database |
| **Yêu cầu đặc biệt** | - Password tối thiểu 6 ký tự<br/>- Email phải đúng định dạng |

---

### UC02: Đăng nhập hệ thống

| Mục | Chi tiết |
|-----|----------|
| **Mã UC** | UC02 |
| **Tên UC** | Đăng nhập hệ thống |
| **Tác nhân** | Student, Teacher, Admin |
| **Mô tả** | Người dùng đăng nhập vào hệ thống để sử dụng các chức năng |
| **Điều kiện tiên quyết** | Người dùng đã có tài khoản |
| **Luồng chính** | 1. Người dùng mở ứng dụng<br/>2. Hệ thống hiển thị form đăng nhập<br/>3. Người dùng nhập Email và Mật khẩu<br/>4. Người dùng nhấn "Đăng nhập"<br/>5. Hệ thống xác thực thông tin<br/>6. Hệ thống tạo JWT token và lưu vào local storage<br/>7. Hệ thống điều hướng đến màn hình chính theo vai trò:<br/>   - Student → Home Screen<br/>   - Teacher → Dashboard<br/>   - Admin → Admin Dashboard |
| **Luồng thay thế** | 5a. Sai email/mật khẩu → Hiển thị lỗi "Thông tin đăng nhập không chính xác"<br/>5b. Tài khoản bị khóa → Hiển thị lỗi "Tài khoản đã bị khóa"<br/>3a. Người dùng chọn "Quên mật khẩu" → Chuyển đến UC đặt lại mật khẩu |
| **Điều kiện kết thúc** | Người dùng được xác thực và có thể sử dụng hệ thống |
| **Yêu cầu đặc biệt** | - JWT token có thời hạn 7 ngày<br/>- Hỗ trợ remember login |

---

### UC03: Quản lý hồ sơ cá nhân

| Mục | Chi tiết |
|-----|----------|
| **Mã UC** | UC03 |
| **Tên UC** | Quản lý hồ sơ cá nhân |
| **Tác nhân** | Student, Teacher, Admin |
| **Mô tả** | Người dùng xem và cập nhật thông tin cá nhân |
| **Điều kiện tiên quyết** | Người dùng đã đăng nhập |
| **Luồng chính** | 1. Người dùng chọn tab "Hồ sơ" hoặc icon profile<br/>2. Hệ thống hiển thị thông tin hồ sơ: Avatar, Họ tên, Email, Số điện thoại, Vị trí, Thống kê học tập<br/>3. Người dùng chọn "Chỉnh sửa"<br/>4. Hệ thống hiển thị form chỉnh sửa<br/>5. Người dùng cập nhật thông tin (Tên, SĐT, Vị trí, Avatar URL)<br/>6. Người dùng nhấn "Lưu"<br/>7. Hệ thống cập nhật và hiển thị thông báo thành công |
| **Luồng thay thế** | 6a. Dữ liệu không hợp lệ → Hiển thị lỗi validation<br/>7a. Lỗi mạng → Hiển thị thông báo lỗi |
| **Điều kiện kết thúc** | Thông tin hồ sơ được cập nhật thành công |
| **Yêu cầu đặc biệt** | - Email không thể thay đổi<br/>- Avatar hỗ trợ URL hoặc upload |

---

### UC04: Duyệt và đăng ký khóa học

| Mục | Chi tiết |
|-----|----------|
| **Mã UC** | UC04 |
| **Tên UC** | Duyệt và đăng ký khóa học |
| **Tác nhân** | Student |
| **Mô tả** | Học viên xem danh sách khóa học và đăng ký tham gia |
| **Điều kiện tiên quyết** | Người dùng đã đăng nhập với vai trò Student |
| **Luồng chính** | 1. Học viên vào màn hình Home<br/>2. Hệ thống hiển thị danh sách khóa học (có phân trang)<br/>3. Học viên có thể:<br/>   - Tìm kiếm theo tên khóa học<br/>   - Lọc theo ngôn ngữ (English, Japanese, Korean...)<br/>   - Lọc theo cấp độ (Beginner, Intermediate, Advanced)<br/>4. Học viên chọn một khóa học<br/>5. Hệ thống hiển thị chi tiết: Tên, Mô tả, Giáo viên, Rating, Số bài học, Danh sách bài học<br/>6. Học viên nhấn "Đăng ký"<br/>7. Hệ thống ghi nhận enrollment và cập nhật enrolled_count<br/>8. Học viên có thể bắt đầu học |
| **Luồng thay thế** | 6a. Học viên đã đăng ký → Hiển thị "Tiếp tục học"<br/>5a. Khóa học chưa có bài học → Hiển thị thông báo "Sắp ra mắt" |
| **Điều kiện kết thúc** | Học viên được enroll vào khóa học |
| **Yêu cầu đặc biệt** | - Hiển thị progress nếu đã đăng ký<br/>- Sắp xếp theo rating/mới nhất |

---

### UC05: Học bài học

| Mục | Chi tiết |
|-----|----------|
| **Mã UC** | UC05 |
| **Tên UC** | Học bài học |
| **Tác nhân** | Student |
| **Mô tả** | Học viên xem nội dung bài học và làm bài tập |
| **Điều kiện tiên quyết** | Học viên đã đăng ký khóa học chứa bài học |
| **Luồng chính** | 1. Học viên chọn bài học từ khóa học<br/>2. Hệ thống hiển thị chi tiết bài học: Tiêu đề, Mô tả, Loại bài học, Thời lượng<br/>3. Với bài học Vocabulary:<br/>   - Hiển thị danh sách từ vựng với: Từ, Nghĩa, Phát âm, Ví dụ<br/>   - Có nút phát audio (nếu có)<br/>4. Học viên có thể chọn làm bài tập:<br/>   - **Flashcard**: Lật thẻ học từ vựng<br/>   - **Fill-in-blank**: Điền từ vào chỗ trống<br/>   - **Listening**: Nghe và chọn đáp án<br/>5. Hệ thống ghi nhận hoạt động học tập<br/>6. Sau khi hoàn thành, hệ thống cập nhật tiến độ |
| **Luồng thay thế** | 3a. Bài học Grammar → Hiển thị nội dung ngữ pháp<br/>3b. Bài học Listening → Hiển thị audio player<br/>4a. Học viên chưa hoàn thành bài học trước → Cảnh báo (optional) |
| **Điều kiện kết thúc** | Hoạt động học được ghi nhận vào learning_activities |
| **Yêu cầu đặc biệt** | - Tracking time spent<br/>- Cập nhật words_learned khi hoàn thành vocabulary |

---

### UC06: Làm bài kiểm tra Quiz

| Mục | Chi tiết |
|-----|----------|
| **Mã UC** | UC06 |
| **Tên UC** | Làm bài kiểm tra Quiz |
| **Tác nhân** | Student |
| **Mô tả** | Học viên làm bài kiểm tra trắc nghiệm để đánh giá kiến thức |
| **Điều kiện tiên quyết** | Học viên đã đăng ký khóa học có quiz |
| **Luồng chính** | 1. Học viên chọn "Làm Quiz" từ khóa học hoặc bài học<br/>2. Hệ thống tạo quiz attempt và ghi nhận thời gian bắt đầu<br/>3. Hệ thống hiển thị lần lượt các câu hỏi:<br/>   - Câu hỏi trắc nghiệm (MCQ)<br/>   - Câu hỏi Đúng/Sai<br/>   - Câu hỏi điền từ<br/>4. Học viên chọn/nhập câu trả lời cho mỗi câu<br/>5. Học viên nhấn "Nộp bài" sau câu cuối<br/>6. Hệ thống chấm điểm và hiển thị kết quả:<br/>   - Số câu đúng/tổng số câu<br/>   - Điểm số (phần trăm)<br/>   - Giải thích cho từng câu sai<br/>7. Hệ thống cập nhật progress (XP, quizzes_taken, average_score) |
| **Luồng thay thế** | 5a. Hết thời gian → Tự động nộp bài<br/>4a. Học viên thoát giữa chừng → Lưu trạng thái (optional) |
| **Điều kiện kết thúc** | Quiz attempt được lưu với điểm số |
| **Yêu cầu đặc biệt** | - Random thứ tự câu hỏi (optional)<br/>- Không cho phép làm lại cùng một attempt<br/>- XP = score * 10 |

---

### UC07: Xem tiến độ học tập

| Mục | Chi tiết |
|-----|----------|
| **Mã UC** | UC07 |
| **Tên UC** | Xem tiến độ học tập |
| **Tác nhân** | Student |
| **Mô tả** | Học viên xem thống kê và tiến độ học tập cá nhân |
| **Điều kiện tiên quyết** | Học viên đã đăng nhập |
| **Luồng chính** | 1. Học viên vào màn hình Home hoặc Profile<br/>2. Hệ thống hiển thị tổng quan tiến độ:<br/>   - **Total XP**: Tổng điểm kinh nghiệm<br/>   - **Current Streak**: Số ngày học liên tiếp<br/>   - **Words Learned**: Số từ vựng đã học<br/>   - **Lessons Completed**: Số bài học hoàn thành<br/>   - **Quizzes Taken**: Số bài quiz đã làm<br/>   - **Average Score**: Điểm trung bình quiz<br/>3. Học viên có thể xem chi tiết:<br/>   - Biểu đồ hoạt động theo tuần/tháng<br/>   - Tiến độ từng khóa học đã đăng ký<br/>   - Lịch sử hoạt động gần đây |
| **Luồng thay thế** | 2a. Chưa có hoạt động → Hiển thị message khuyến khích học |
| **Điều kiện kết thúc** | Hiển thị thống kê chính xác từ database |
| **Yêu cầu đặc biệt** | - Streak reset nếu không học 1 ngày<br/>- Biểu đồ sử dụng fl_chart |

---

### UC08: Chat với giáo viên

| Mục | Chi tiết |
|-----|----------|
| **Mã UC** | UC08 |
| **Tên UC** | Chat với giáo viên |
| **Tác nhân** | Student, Teacher |
| **Mô tả** | Học viên và giáo viên trao đổi thông tin qua tin nhắn |
| **Điều kiện tiên quyết** | Cả hai đã đăng nhập, Student đã đăng ký khóa học của Teacher |
| **Luồng chính** | 1. Người dùng vào tab "Chat"<br/>2. Hệ thống hiển thị danh sách liên hệ (conversations)<br/>3. Người dùng chọn một liên hệ<br/>4. Hệ thống hiển thị lịch sử tin nhắn<br/>5. Người dùng nhập tin nhắn và gửi<br/>6. Hệ thống lưu tin nhắn và hiển thị realtime<br/>7. Người nhận thấy tin nhắn mới |
| **Luồng thay thế** | 2a. Chưa có conversation → Hiển thị message "Không có cuộc trò chuyện"<br/>5a. Gửi thất bại → Hiển thị lỗi và cho retry |
| **Điều kiện kết thúc** | Tin nhắn được lưu và hiển thị cho cả hai bên |
| **Yêu cầu đặc biệt** | - Hỗ trợ text, audio, image<br/>- Đánh dấu đã đọc (is_read) |

---

### UC09: Tạo khóa học (Teacher)

| Mục | Chi tiết |
|-----|----------|
| **Mã UC** | UC09 |
| **Tên UC** | Tạo khóa học |
| **Tác nhân** | Teacher |
| **Mô tả** | Giáo viên tạo khóa học mới trong hệ thống |
| **Điều kiện tiên quyết** | Người dùng đăng nhập với vai trò Teacher |
| **Luồng chính** | 1. Teacher vào Dashboard và chọn "Quản lý khóa học"<br/>2. Teacher nhấn "Tạo khóa học mới"<br/>3. Hệ thống hiển thị form với các trường:<br/>   - Tiêu đề khóa học (*)<br/>   - Mô tả<br/>   - Ngôn ngữ (*) (English, Japanese, Korean, Chinese, French...)<br/>   - Cấp độ (*) (Beginner, Intermediate, Advanced)<br/>   - Hình ảnh URL<br/>   - Tags<br/>4. Teacher nhập thông tin và nhấn "Tạo"<br/>5. Hệ thống validate và lưu khóa học với is_published = FALSE<br/>6. Hệ thống tạo course_approval_request với status = pending<br/>7. Teacher có thể tiếp tục thêm bài học |
| **Luồng thay thế** | 5a. Dữ liệu không hợp lệ → Hiển thị lỗi validation<br/>4a. Teacher hủy → Quay về danh sách |
| **Điều kiện kết thúc** | Khóa học được tạo và chờ phê duyệt |
| **Yêu cầu đặc biệt** | - Khóa học mới tạo chưa được publish<br/>- Cần Admin duyệt để hiển thị cho Student |

---

### UC10: Quản lý bài học (Teacher)

| Mục | Chi tiết |
|-----|----------|
| **Mã UC** | UC10 |
| **Tên UC** | Quản lý bài học |
| **Tác nhân** | Teacher |
| **Mô tả** | Giáo viên thêm, sửa, xóa bài học trong khóa học |
| **Điều kiện tiên quyết** | Teacher đã tạo khóa học |
| **Luồng chính** | 1. Teacher chọn khóa học từ danh sách<br/>2. Teacher chọn "Quản lý bài học"<br/>3. Hệ thống hiển thị danh sách bài học hiện có<br/>4. **Thêm bài học mới:**<br/>   - Nhấn "Thêm bài học"<br/>   - Nhập: Tiêu đề, Mô tả, Loại (Vocabulary/Grammar/Listening/Speaking/Reading), Thứ tự, Thời lượng<br/>   - Nhấn "Lưu"<br/>5. **Thêm nội dung từ vựng:**<br/>   - Chọn bài học vocabulary<br/>   - Thêm từ: Word, Translation, Pronunciation, Example, Audio URL<br/>6. **Sửa bài học:** Chọn bài học → Sửa thông tin → Lưu<br/>7. **Xóa bài học:** Chọn → Xác nhận xóa |
| **Luồng thay thế** | 7a. Bài học có học viên đang học → Cảnh báo trước khi xóa |
| **Điều kiện kết thúc** | Bài học được cập nhật trong database |
| **Yêu cầu đặc biệt** | - Tự động cập nhật total_lessons của course<br/>- Order_index dùng để sắp xếp thứ tự |

---

### UC11: Tạo câu hỏi Quiz (Teacher)

| Mục | Chi tiết |
|-----|----------|
| **Mã UC** | UC11 |
| **Tên UC** | Tạo câu hỏi Quiz |
| **Tác nhân** | Teacher |
| **Mô tả** | Giáo viên tạo câu hỏi kiểm tra cho khóa học/bài học |
| **Điều kiện tiên quyết** | Teacher đã tạo khóa học |
| **Luồng chính** | 1. Teacher vào "Quản lý câu hỏi Quiz"<br/>2. Teacher chọn khóa học và (tùy chọn) bài học<br/>3. Teacher nhấn "Thêm câu hỏi"<br/>4. Hệ thống hiển thị form:<br/>   - Nội dung câu hỏi (*)<br/>   - Loại câu hỏi (*): Multiple Choice, True/False, Fill-blank, Matching<br/>   - Các đáp án (JSON array)<br/>   - Index đáp án đúng (*)<br/>   - Giải thích (optional)<br/>   - Độ khó: Easy, Medium, Hard<br/>   - Audio URL (optional)<br/>5. Teacher nhập và nhấn "Lưu"<br/>6. Câu hỏi được lưu với is_published = FALSE<br/>7. Teacher có thể gửi yêu cầu duyệt |
| **Luồng thay thế** | 5a. Đáp án đúng không hợp lệ → Hiển thị lỗi |
| **Điều kiện kết thúc** | Câu hỏi quiz được tạo và chờ duyệt |
| **Yêu cầu đặc biệt** | - Options lưu dạng JSON ["A", "B", "C", "D"]<br/>- correct_index là vị trí trong mảng (0-based) |

---

### UC12: Gửi yêu cầu phê duyệt nội dung (Teacher)

| Mục | Chi tiết |
|-----|----------|
| **Mã UC** | UC12 |
| **Tên UC** | Gửi yêu cầu phê duyệt nội dung |
| **Tác nhân** | Teacher |
| **Mô tả** | Giáo viên gửi khóa học/bài học/câu hỏi để Admin kiểm duyệt |
| **Điều kiện tiên quyết** | Teacher đã tạo nội dung chưa được publish |
| **Luồng chính** | 1. Teacher xem danh sách nội dung của mình<br/>2. Teacher chọn nội dung chưa publish<br/>3. Teacher nhấn "Gửi yêu cầu duyệt"<br/>4. Hệ thống tạo/cập nhật approval_request với status = pending<br/>5. Hiển thị thông báo "Đã gửi yêu cầu, vui lòng chờ Admin duyệt"<br/>6. Admin nhận được notification về nội dung mới cần duyệt |
| **Luồng thay thế** | 3a. Nội dung đã có request pending → Hiển thị "Đang chờ duyệt" |
| **Điều kiện kết thúc** | Request được tạo trong course_approval_requests |
| **Yêu cầu đặc biệt** | - Mỗi course chỉ có 1 pending request tại một thời điểm<br/>- Teacher có thể hủy request |

---

### UC13: Quản lý người dùng (Admin)

| Mục | Chi tiết |
|-----|----------|
| **Mã UC** | UC13 |
| **Tên UC** | Quản lý người dùng |
| **Tác nhân** | Admin |
| **Mô tả** | Admin quản lý tất cả tài khoản trong hệ thống |
| **Điều kiện tiên quyết** | Người dùng đăng nhập với vai trò Admin |
| **Luồng chính** | 1. Admin vào "Quản lý người dùng" từ Dashboard<br/>2. Hệ thống hiển thị danh sách người dùng với phân trang<br/>3. Admin có thể:<br/>   - **Tìm kiếm** theo tên/email<br/>   - **Lọc** theo vai trò (Student, Teacher, Admin)<br/>   - **Xem chi tiết** người dùng<br/>4. **Tạo người dùng mới:**<br/>   - Nhấn "Thêm người dùng"<br/>   - Nhập: Email, Mật khẩu, Họ tên, Vai trò<br/>   - Nhấn "Tạo"<br/>5. **Sửa thông tin:** Chọn user → Edit → Cập nhật role/thông tin → Lưu<br/>6. **Khóa/Mở khóa:** Toggle is_locked → User bị khóa không thể đăng nhập<br/>7. **Xóa người dùng:** Chọn → Xác nhận xóa → Cascade delete data liên quan |
| **Luồng thay thế** | 4a. Email đã tồn tại → Hiển thị lỗi<br/>7a. Xóa admin cuối cùng → Từ chối xóa |
| **Điều kiện kết thúc** | Thao tác quản lý được thực hiện thành công |
| **Yêu cầu đặc biệt** | - Admin không thể xóa chính mình<br/>- Log các thao tác quản lý |

---

### UC14: Kiểm duyệt nội dung (Admin)

| Mục | Chi tiết |
|-----|----------|
| **Mã UC** | UC14 |
| **Tên UC** | Kiểm duyệt nội dung |
| **Tác nhân** | Admin |
| **Mô tả** | Admin xem xét và phê duyệt/từ chối nội dung từ Teacher |
| **Điều kiện tiên quyết** | Có nội dung đang chờ duyệt trong hệ thống |
| **Luồng chính** | 1. Admin vào "Kiểm duyệt nội dung" từ Dashboard<br/>2. Hệ thống hiển thị danh sách nội dung chờ duyệt:<br/>   - Khóa học pending<br/>   - Bài học pending<br/>   - Câu hỏi quiz pending<br/>3. Admin chọn một nội dung để review<br/>4. Hệ thống hiển thị chi tiết nội dung và thông tin Teacher<br/>5. Admin đánh giá nội dung<br/>6. **Phê duyệt:**<br/>   - Nhấn "Phê duyệt"<br/>   - Hệ thống cập nhật is_published = TRUE<br/>   - Cập nhật approval_request: status = approved, reviewed_by, reviewed_at<br/>7. **Từ chối:**<br/>   - Nhấn "Từ chối"<br/>   - Nhập lý do từ chối<br/>   - Cập nhật approval_request: status = rejected, note |
| **Luồng thay thế** | 5a. Cần chỉnh sửa → Yêu cầu Teacher sửa lại (reject với ghi chú) |
| **Điều kiện kết thúc** | Nội dung được approve hoặc reject |
| **Yêu cầu đặc biệt** | - Notify Teacher về kết quả duyệt<br/>- Giữ lịch sử duyệt |

---

### UC15: Xem thống kê hệ thống (Admin)

| Mục | Chi tiết |
|-----|----------|
| **Mã UC** | UC15 |
| **Tên UC** | Xem thống kê hệ thống |
| **Tác nhân** | Admin |
| **Mô tả** | Admin xem tổng quan số liệu và phân tích hệ thống |
| **Điều kiện tiên quyết** | Người dùng đăng nhập với vai trò Admin |
| **Luồng chính** | 1. Admin vào Admin Dashboard<br/>2. Hệ thống hiển thị các thống kê tổng quan:<br/>   - **Tổng số người dùng** (phân theo role)<br/>   - **Tổng số khóa học** (active/pending)<br/>   - **Tổng số bài học**<br/>   - **Số nội dung chờ duyệt**<br/>3. Admin có thể xem "Phân tích học viên":<br/>   - Học viên active theo ngày/tuần/tháng<br/>   - Top học viên theo XP<br/>   - Khóa học được đăng ký nhiều nhất<br/>   - Tỷ lệ hoàn thành khóa học<br/>4. Admin có thể export báo cáo (optional) |
| **Luồng thay thế** | 3a. Chưa có dữ liệu → Hiển thị "Chưa có dữ liệu thống kê" |
| **Điều kiện kết thúc** | Thống kê được hiển thị chính xác |
| **Yêu cầu đặc biệt** | - Cache thống kê để tối ưu performance<br/>- Refresh khi cần dữ liệu mới nhất |

---

## 🏗 Kiến trúc hệ thống

### Sơ đồ kiến trúc tổng quan

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                              CLIENT LAYER                                       │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                     Flutter Mobile Application                           │   │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐     │   │
│  │  │   Screens   │  │   Models    │  │  Services   │  │  Providers  │     │   │
│  │  │  (UI Layer) │  │(Data Layer) │  │ (API Layer) │  │(State Mgmt) │     │   │
│  │  └─────────────┘  └─────────────┘  └─────────────┘  └─────────────┘     │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────────────┘
                                        │
                                        │ HTTP/REST API
                                        ▼
┌─────────────────────────────────────────────────────────────────────────────────┐
│                              SERVER LAYER                                       │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                      Node.js Express Server                              │   │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐     │   │
│  │  │   Routes    │  │ Middleware  │  │  Controllers│  │   Config    │     │   │
│  │  │ (Endpoints) │  │ (Auth/RBAC) │  │(Biz Logic)  │  │(DB/JWT/ENV) │     │   │
│  │  └─────────────┘  └─────────────┘  └─────────────┘  └─────────────┘     │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────────────┘
                                        │
                                        │ MySQL Protocol
                                        ▼
┌─────────────────────────────────────────────────────────────────────────────────┐
│                              DATA LAYER                                         │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                         MySQL Database                                   │   │
│  │  ┌───────────┐ ┌───────────┐ ┌───────────┐ ┌───────────┐ ┌───────────┐  │   │
│  │  │   Users   │ │  Courses  │ │  Lessons  │ │   Quiz    │ │  Progress │  │   │
│  │  │           │ │           │ │           │ │ Questions │ │           │  │   │
│  │  └───────────┘ └───────────┘ └───────────┘ └───────────┘ └───────────┘  │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────────────┘
```

### Luồng xử lý Request

```
┌──────────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐
│  Client  │───►│  Routes  │───►│  Auth    │───►│Controller│───►│ Database │
│ (Flutter)│    │(Express) │    │Middleware│    │ (Logic)  │    │ (MySQL)  │
└──────────┘    └──────────┘    └──────────┘    └──────────┘    └──────────┘
     │                                                               │
     │◄──────────────────── Response (JSON) ─────────────────────────┤
```

---

## 🛠 Công nghệ sử dụng

### Tech Stack

| Layer | Công nghệ | Phiên bản | Mục đích |
|-------|-----------|-----------|----------|
| **Mobile App** | Flutter + Dart | 3.38.5 | Cross-platform mobile development |
| **State Management** | Provider | 6.1.2 | Quản lý state ứng dụng |
| **Backend** | Node.js + Express | 18+ | REST API Server |
| **Database** | MySQL | 8.0+ | Relational database |
| **Authentication** | JWT (jsonwebtoken) | 9.0.2 | Token-based auth |
| **Password Hashing** | bcryptjs | 2.4.3 | Secure password storage |
| **API Client** | http (dart) | 1.2.0 | HTTP requests |
| **Charts** | fl_chart | 0.68.0 | Data visualization |

### Flutter Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.2           # State management
  http: ^1.2.0               # HTTP client
  shared_preferences: ^2.2.2 # Local storage
  audioplayers: ^6.0.0       # Audio playback
  fl_chart: ^0.68.0          # Charts
  cached_network_image: ^3.3.1 # Image caching
  intl: ^0.19.0              # Internationalization
```

### Backend Dependencies

```json
{
  "dependencies": {
    "express": "^4.18.2",
    "cors": "^2.8.5",
    "mysql2": "^3.6.5",
    "jsonwebtoken": "^9.0.2",
    "bcryptjs": "^2.4.3",
    "uuid": "^9.0.0",
    "dotenv": "^16.3.1",
    "express-validator": "^7.0.1"
  }
}
```

---

## 📂 Cấu trúc dự án

```
language_learning_app/
│
├── backend/                          # Node.js REST API Server
│   ├── config/
│   │   └── database.js               # MySQL connection pool configuration
│   ├── middleware/
│   │   └── auth.js                   # JWT authentication & role-based authorization
│   ├── routes/
│   │   ├── admin.js                  # Admin management endpoints (CRUD users, content moderation)
│   │   ├── auth.js                   # Authentication (register, login, profile, reset password)
│   │   ├── chat.js                   # Chat messaging endpoints
│   │   ├── courses.js                # Course CRUD & enrollment
│   │   ├── lessons.js                # Lesson CRUD & quiz management
│   │   └── progress.js               # Progress tracking & statistics
│   ├── scripts/
│   │   └── seed_admin_teacher.js     # Database seeding script
│   ├── server.js                     # Express server entry point
│   ├── package.json
│   └── .env.example                  # Environment variables template
│
├── database/                         # Database Scripts
│   ├── schema.sql                    # Main database schema (14 tables)
│   ├── add_quiz_attempts.sql         # Quiz attempts tracking
│   ├── add_profile_fields.sql        # User profile extensions
│   ├── fix_permissions.sql           # Permission fixes
│   ├── patch_course_approval_and_activity_type.sql
│   ├── reset_progress.sql            # Progress reset utility
│   └── update_quiz_type.sql          # Quiz type updates
│
├── language_learning_app/            # Flutter Mobile Application
│   ├── lib/
│   │   ├── main.dart                 # App entry point & MaterialApp configuration
│   │   │
│   │   ├── data/                     # Sample/mock data
│   │   │   └── sample_data.dart
│   │   │
│   │   ├── models/                   # Data models (Dart classes)
│   │   │   ├── course.dart           # Course, Lesson, QuizQuestion models
│   │   │   ├── user_model.dart       # User model
│   │   │   ├── chat_contact.dart     # Chat contact model
│   │   │   └── chat_message.dart     # Chat message model
│   │   │
│   │   ├── screens/                  # UI Screens (organized by feature)
│   │   │   ├── auth/                 # Authentication screens
│   │   │   │   ├── login_screen.dart
│   │   │   │   ├── register_screen.dart
│   │   │   │   └── reset_password_screen.dart
│   │   │   │
│   │   │   ├── admin/                # Admin dashboard & management
│   │   │   │   ├── admin_dashboard.dart
│   │   │   │   ├── user_management_screen.dart
│   │   │   │   ├── course_management_screen.dart
│   │   │   │   ├── lesson_management_screen.dart
│   │   │   │   ├── quiz_question_management_screen.dart
│   │   │   │   ├── content_moderation_screen.dart
│   │   │   │   └── student_analytics_screen.dart
│   │   │   │
│   │   │   ├── course/               # Course browsing & details
│   │   │   │   └── course_detail_screen.dart
│   │   │   │
│   │   │   ├── chat/                 # Chat messaging
│   │   │   │   ├── chat_list_screen.dart
│   │   │   │   └── chat_screen.dart
│   │   │   │
│   │   │   ├── exercises/            # Learning exercises
│   │   │   │   ├── exercise_screen.dart
│   │   │   │   ├── flashcard_screen.dart
│   │   │   │   ├── fill_blank_screen.dart
│   │   │   │   └── listening_screen.dart
│   │   │   │
│   │   │   ├── profile/              # User profile management
│   │   │   │   └── edit_profile_screen.dart
│   │   │   │
│   │   │   ├── schedule/             # Learning schedule
│   │   │   │   └── schedule_screen.dart
│   │   │   │
│   │   │   ├── settings/             # App settings
│   │   │   │   └── settings_screen.dart
│   │   │   │
│   │   │   ├── home_screen.dart      # Main home for students
│   │   │   ├── main_navigation.dart  # Bottom navigation
│   │   │   ├── profile_screen.dart   # Profile overview
│   │   │   ├── lesson_screen.dart    # Lesson list
│   │   │   ├── lesson_detail_screen.dart
│   │   │   └── quiz_screen.dart      # Quiz taking
│   │   │
│   │   └── services/                 # API Service Layer
│   │       ├── api_service.dart      # Base HTTP client & interceptors
│   │       ├── auth_service.dart     # Authentication operations
│   │       ├── course_service.dart   # Course CRUD operations
│   │       ├── progress_service.dart # Progress tracking
│   │       ├── admin_service.dart    # Admin operations
│   │       ├── chat_service.dart     # Chat messaging
│   │       └── notification_service.dart
│   │
│   ├── assets/                       # Static assets
│   │   ├── images/
│   │   └── audio/
│   │
│   ├── android/                      # Android configuration
│   ├── pubspec.yaml                  # Flutter dependencies
│   └── pubspec.lock
│
├── docker-compose.yml                # Docker development setup
├── docker-compose.prod.yml           # Docker production setup
├── DOCKER.md                         # Docker documentation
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

### Bước 1: Clone Repository

```bash
git clone https://github.com/your-username/language_learning_app.git
cd language_learning_app
```

### Bước 2: Cài đặt Database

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

### Bước 3: Cài đặt Backend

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

**Tài khoản được tạo:**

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

### Bước 4: Cài đặt Flutter App

1. **Di chuyển vào thư mục Flutter:**

```bash
cd language_learning_app
```

2. **Cài đặt dependencies:**

```bash
flutter pub get
```

3. **Cấu hình API Base URL:**

Trong file `lib/services/api_service.dart`:

| Môi trường | Base URL |
|------------|----------|
| **Android Emulator** | `http://10.0.2.2:3000/api` |
| **Thiết bị vật lý** | `http://YOUR_IP:3000/api` |

4. **Chạy ứng dụng:**

```bash
flutter run
```

---

## 📡 API Documentation

### Base URL

```
Development: http://localhost:3000/api
Production: https://your-domain.com/api
```

### Authentication

Tất cả các protected endpoints yêu cầu JWT token trong header:

```
Authorization: Bearer <your_jwt_token>
```

### API Endpoints

#### Authentication (`/api/auth`)

| Method | Endpoint | Mô tả | Auth |
|--------|----------|-------|------|
| `POST` | `/register` | Đăng ký tài khoản mới | ❌ |
| `POST` | `/login` | Đăng nhập | ❌ |
| `GET` | `/profile` | Lấy thông tin profile | ✅ |
| `PUT` | `/profile` | Cập nhật profile | ✅ |
| `POST` | `/reset-password-request` | Yêu cầu reset mật khẩu | ❌ |
| `POST` | `/reset-password` | Reset mật khẩu với token | ❌ |

#### Courses (`/api/courses`)

| Method | Endpoint | Mô tả | Auth | Role |
|--------|----------|-------|------|------|
| `GET` | `/` | Danh sách khóa học (có phân trang, filter) | ✅ | All |
| `GET` | `/:id` | Chi tiết khóa học | ✅ | All |
| `POST` | `/` | Tạo khóa học mới | ✅ | Teacher |
| `PUT` | `/:id` | Cập nhật khóa học | ✅ | Teacher/Admin |
| `DELETE` | `/:id` | Xóa khóa học | ✅ | Teacher/Admin |
| `POST` | `/:id/enroll` | Đăng ký khóa học | ✅ | Student |
| `GET` | `/enrolled` | Khóa học đã đăng ký | ✅ | Student |

#### Lessons (`/api/lessons`)

| Method | Endpoint | Mô tả | Auth | Role |
|--------|----------|-------|------|------|
| `GET` | `/course/:courseId` | Bài học theo khóa học | ✅ | All |
| `GET` | `/:id` | Chi tiết bài học | ✅ | All |
| `POST` | `/` | Tạo bài học | ✅ | Teacher |
| `PUT` | `/:id` | Cập nhật bài học | ✅ | Teacher |
| `DELETE` | `/:id` | Xóa bài học | ✅ | Teacher |
| `GET` | `/quiz/:courseId` | Lấy câu hỏi quiz | ✅ | Student |
| `POST` | `/quiz-start` | Bắt đầu làm quiz | ✅ | Student |
| `POST` | `/quiz-submit` | Nộp bài quiz | ✅ | Student |

#### Admin (`/api/admin`)

| Method | Endpoint | Mô tả | Auth | Role |
|--------|----------|-------|------|------|
| `GET` | `/stats` | Dashboard statistics | ✅ | Admin |
| `GET` | `/users` | Danh sách người dùng | ✅ | Admin |
| `POST` | `/users` | Tạo người dùng | ✅ | Admin |
| `PUT` | `/users/:id` | Cập nhật người dùng | ✅ | Admin |
| `DELETE` | `/users/:id` | Xóa người dùng | ✅ | Admin |
| `GET` | `/content/pending` | Nội dung chờ duyệt | ✅ | Admin |
| `POST` | `/content/approve` | Phê duyệt nội dung | ✅ | Admin |
| `POST` | `/content/reject` | Từ chối nội dung | ✅ | Admin |

#### Progress (`/api/progress`)

| Method | Endpoint | Mô tả | Auth |
|--------|----------|-------|------|
| `GET` | `/summary` | Tổng quan tiến độ học | ✅ |
| `POST` | `/add-xp` | Thêm điểm kinh nghiệm | ✅ |
| `POST` | `/log-activity` | Ghi nhận hoạt động | ✅ |
| `GET` | `/course/:courseId` | Tiến độ khóa học | ✅ |

#### Chat (`/api/chat`)

| Method | Endpoint | Mô tả | Auth |
|--------|----------|-------|------|
| `GET` | `/contacts` | Danh sách liên hệ | ✅ |
| `GET` | `/messages/:contactId` | Lịch sử tin nhắn | ✅ |
| `POST` | `/messages` | Gửi tin nhắn | ✅ |
| `PUT` | `/messages/:id/read` | Đánh dấu đã đọc | ✅ |

---

## 📊 Database Schema

### Entity Relationship Diagram

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                                                                                 │
│   ┌──────────┐         ┌──────────┐         ┌──────────┐                       │
│   │  USERS   │─────1:N─│ COURSES  │─────1:N─│ LESSONS  │                       │
│   │          │         │          │         │          │                       │
│   │ - id(PK) │         │ - id(PK) │         │ - id(PK) │                       │
│   │ - email  │         │ - title  │         │ - title  │                       │
│   │ - role   │◄────────│-teacher_ │         │-course_id│                       │
│   └──────────┘   FK    │   id(FK) │         │   (FK)   │                       │
│        │               └──────────┘         └──────────┘                       │
│        │                    │                    │                             │
│        │ 1:1                │ 1:N                │ 1:N                         │
│        ▼                    ▼                    ▼                             │
│   ┌──────────┐         ┌──────────┐         ┌──────────┐                       │
│   │ PROGRESS │         │   QUIZ   │         │ CONTENTS │                       │
│   │          │         │QUESTIONS │         │          │                       │
│   │ - id(PK) │         │ - id(PK) │         │ - id(PK) │                       │
│   │ - user_id│         │-course_id│         │-lesson_id│                       │
│   │   (FK)   │         │   (FK)   │         │   (FK)   │                       │
│   └──────────┘         └──────────┘         └──────────┘                       │
│                                                                                 │
└─────────────────────────────────────────────────────────────────────────────────┘
```

### Danh sách các bảng

| STT | Tên bảng | Mô tả |
|-----|----------|-------|
| 1 | `users` | Thông tin người dùng (Student, Teacher, Admin) |
| 2 | `password_reset_tokens` | Token reset mật khẩu |
| 3 | `user_settings` | Cài đặt người dùng |
| 4 | `user_progress` | Tiến độ học tập tổng thể |
| 5 | `courses` | Khóa học |
| 6 | `course_approval_requests` | Yêu cầu phê duyệt khóa học |
| 7 | `course_tags` | Tags của khóa học |
| 8 | `lessons` | Bài học |
| 9 | `lesson_contents` | Nội dung từ vựng của bài học |
| 10 | `exercises` | Bài tập |
| 11 | `quiz_questions` | Câu hỏi quiz |
| 12 | `user_course_progress` | Tiến độ học từng khóa học |
| 13 | `learning_activities` | Log hoạt động học tập |
| 14 | `study_schedules` | Lịch học |
| 15 | `chat_messages` | Tin nhắn chat |

Chi tiết schema: Xem file [database/schema.sql](./database/schema.sql) và [ERD.md](./ERD.md)

---

## 🔐 Bảo mật

### Authentication & Authorization

| Tính năng | Mô tả |
|-----------|-------|
| **JWT Tokens** | Token-based authentication với thời hạn 7 ngày |
| **Password Hashing** | bcrypt với 10 salt rounds |
| **Role-based Access** | Middleware kiểm tra role cho từng endpoint |
| **Account Locking** | Khóa tài khoản vi phạm qua `is_locked` flag |

### Bảo vệ dữ liệu

| Tính năng | Mô tả |
|-----------|-------|
| **SQL Injection Prevention** | Parameterized queries với mysql2 |
| **Input Validation** | express-validator cho tất cả endpoints |
| **CORS Configuration** | Kiểm soát cross-origin requests |
| **Password Policy** | Tối thiểu 6 ký tự |

### Quiz Anti-cheating

| Tính năng | Mô tả |
|-----------|-------|
| **Quiz Time Tracking** | Ghi nhận thời gian bắt đầu/kết thúc |
| **Single Submission** | Ngăn nộp lại quiz đã hoàn thành |
| **Answer Logging** | Lưu trữ câu trả lời để review |

---

## 🔧 Xử lý sự cố

### Các vấn đề thường gặp

| Vấn đề | Giải pháp |
|--------|-----------|
| Không kết nối được MySQL | Kiểm tra MySQL đang chạy: `net start mysql80` (Windows) |
| Port 3000 đã được sử dụng | Tắt process: `taskkill /F /IM node.exe` (Windows) hoặc `killall node` (Mac/Linux) |
| Flutter build failed | Clean và rebuild: `flutter clean && flutter pub get` |
| Không có emulator | Tạo emulator trong Android Studio Device Manager |
| API connection timeout | Kiểm tra firewall và cấu hình API base URL |
| JWT token expired | Đăng nhập lại để lấy token mới |
| Database connection error | Kiểm tra credentials trong `.env` file |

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

# Xem logs backend
npm run dev

# Reset database (CẢNH BÁO: Xóa hết dữ liệu)
mysql -u root -p language_learning_db < database/schema.sql
```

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
    "primaryLanguage": "Vietnamese"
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

Dự án được phát triển như một phần của môn học **Công nghệ phần mềm** tại **Trường Đại học Giao thông Vận tải TP.HCM (UTH)**.

| STT | Họ tên | MSSV | Vai trò |
|-----|--------|------|---------|
| 1 | [Tên thành viên 1] | [MSSV] | [Vai trò] |
| 2 | [Tên thành viên 2] | [MSSV] | [Vai trò] |
| 3 | [Tên thành viên 3] | [MSSV] | [Vai trò] |
| 4 | [Tên thành viên 4] | [MSSV] | [Vai trò] |

---

## 📄 License

Dự án này được phát triển cho mục đích học tập trong môn Công nghệ phần mềm tại Đại học UTH.

---

<p align="center">
  <strong>Language Learning App</strong><br/>
  <em>UTH - Dự án Công nghệ phần mềm 2026</em>
</p>
