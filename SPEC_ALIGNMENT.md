## Mục tiêu
Tài liệu này đối chiếu `Đặc tả hệ thống demo1.docx` với hiện trạng dự án để đảm bảo bám sát yêu cầu.

## Trạng thái bám sát theo đặc tả

### Các tính năng bắt buộc (đã hoàn thành)
- **Xem & chọn khóa học**: ✅ Có danh sách, chi tiết, tìm kiếm, sắp xếp, phân trang (page/limit params)
- **Thực hiện bài học/Quiz**: ✅ Có Lesson + Quiz UI, MCQ/Fill blank/Translation
- **Hiển thị kết quả**: ✅ Có màn hình kết quả, lưu score và time vào quiz_attempts
- **Đăng ký/Đăng nhập**: ✅ Đầy đủ với các trường hồ sơ (ngày sinh, giới tính, ngôn ngữ)
- **Cập nhật tài khoản**: ✅ Có UI + API cập nhật hồ sơ
- **Khôi phục mật khẩu qua email**: ✅ Có reset-password-request + reset-password endpoint với token
- **Theo dõi tiến độ học tập**: ✅ Có API progress + log activity
- **Teacher quản lý nội dung**: ✅ Quản lý khóa học, bài học, câu hỏi quiz (CRUD đầy đủ)
- **Admin quản trị hệ thống**: ✅ Quản lý users (CRUD + lock/unlock), duyệt nội dung, thống kê hệ thống

### Quiz Time Tracking + Anti-Cheat
- **Ghi nhận thời gian**: ✅ Có quiz_attempts table với started_at, ended_at, time_spent_seconds
- **Chống cheat**: ✅ Backend không cho phép nộp lại quiz đã hoàn thành

### Security & Performance
- **Password hashing**: ✅ bcrypt với salt rounds 10
- **SQL Injection**: ✅ Prepared statements
- **Pagination**: ✅ Courses API hỗ trợ page/limit

## Ghi chú
Các tính năng mở rộng (chat, lịch học, settings nâng cao, flashcards, listening) không nằm trong đặc tả nhưng đã được triển khai và ghi chú rõ trong README.
