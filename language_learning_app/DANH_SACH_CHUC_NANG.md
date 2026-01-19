# 📋 DANH SÁCH ĐẦY ĐỦ CÁC CHỨC NĂNG CỦA ỨNG DỤNG HỌC NGÔN NGỮ

## 🔐 1. XÁC THỰC VÀ TÀI KHOẢN (Authentication)

### 1.1. Đăng nhập (Login)
- Đăng nhập bằng email và mật khẩu
- Đăng nhập bằng Google (Google Sign In)
- Hiển thị/ẩn mật khẩu
- Validation form đăng nhập
- Xử lý lỗi đăng nhập
- Link đến trang đăng ký

### 1.2. Đăng ký (Register)
- Đăng ký tài khoản mới với email
- Đăng nhập bằng Google (tự động đăng ký nếu chưa có tài khoản)
- Nhập thông tin: Họ tên, Email, Mật khẩu, Xác nhận mật khẩu
- Validation form đăng ký (email hợp lệ, mật khẩu tối thiểu 6 ký tự, mật khẩu khớp)
- Checkbox đồng ý điều khoản sử dụng
- Tự động tạo profile người dùng khi đăng ký thành công

### 1.3. Quản lý tài khoản
- Đăng xuất
- Xem thông tin profile
- Avatar người dùng (từ Google nếu đăng nhập bằng Google)
- Hiển thị vai trò (Học viên, Giáo viên, Quản trị viên)

---

## 🏠 2. TRANG CHỦ (Home Screen)

### 2.1. Dashboard cá nhân
- Chào hỏi người dùng với tên
- Avatar người dùng với notification badge
- Pull to refresh

### 2.2. Mục tiêu hàng ngày (Daily Goal)
- Hiển thị mục tiêu học tập hàng ngày (mặc định 15 phút)
- Progress bar tiến độ hoàn thành mục tiêu
- Hiển thị số phút đã học / mục tiêu
- Streak hiện tại (số ngày học liên tiếp)
- Icon lửa 🔥 cho streak

### 2.3. Thống kê nhanh (Quick Stats)
- Số từ đã học
- Tổng thời gian học (hiển thị giờ hoặc phút)
- Tổng điểm XP đã tích lũy

### 2.4. Danh sách khóa học
- Hiển thị tất cả khóa học đã đăng ký
- Thông tin khóa học: Tên, Giáo viên, Đánh giá (rating), Icon/Emoji
- Progress bar tiến độ học của từng khóa học
- Click vào khóa học để xem chi tiết
- Nút "Xem tất cả"

---

## 📚 3. KHÓA HỌC VÀ BÀI HỌC (Courses & Lessons)

### 3.1. Chi tiết khóa học (Course Detail)
- Header với gradient và icon khóa học
- Thông tin khóa học:
  - Cấp độ (Beginner, Intermediate, Advanced)
  - Số lượng bài học
  - Số học viên đã đăng ký
  - Mô tả khóa học
- Thông tin giáo viên:
  - Tên giáo viên
  - Môn học giảng dạy
  - Nút "Nhắn tin" để chat với giáo viên
- Tiến độ học tập:
  - Progress bar phần trăm hoàn thành
  - Số bài học đã hoàn thành / tổng số bài học
- Danh sách bài học:
  - Hiển thị tất cả bài học trong khóa học
  - Trạng thái bài học (Hoàn thành ✓, Đang học, Khóa 🔒)
  - Thời lượng mỗi bài học
  - Loại bài học (Từ vựng, Ngữ pháp, Nghe, Nói)
  - Icon tương ứng với loại bài học
- Nút "Tiếp tục học" để bắt đầu bài học tiếp theo

### 3.2. Danh sách bài học (Lesson Screen)
- Filter theo loại bài học:
  - Tất cả
  - Từ vựng
  - Ngữ pháp
  - Nghe
  - Nói
- Hiển thị danh sách bài học với thông tin:
  - Tiêu đề bài học
  - Mô tả bài học
  - Số từ trong bài học
  - Loại bài học (badge màu)
  - Icon tương ứng loại bài học

### 3.3. Chi tiết bài học (Lesson Detail)
- Progress bar tiến độ trong bài học
- Số thứ tự từ hiện tại / tổng số từ
- Flashcard từ vựng:
  - Hiển thị từ (word)
  - Pronunciation (phiên âm)
  - Nhấn để xem nghĩa (translation)
  - Ví dụ sử dụng từ (example) - hiển thị sau khi flip
  - Animation flip card
- Nút phát âm (Audio)
- Nút bookmark để lưu từ
- Navigation:
  - Nút "Trước" để quay lại từ trước
  - Nút "Tiếp" để chuyển từ tiếp theo
  - Nút "Hoàn thành" khi học xong tất cả từ
- Dialog hoàn thành bài học:
  - Hiển thị số XP nhận được
  - Số từ đã học
  - Nút "Làm bài tập" để chuyển sang phần luyện tập
  - Nút "Hoàn thành" để quay lại
- Tự động lưu tiến độ và tính XP khi hoàn thành

---

## ✏️ 4. BÀI TẬP VÀ LUYỆN TẬP (Exercises)

### 4.1. Menu bài tập (Exercise Screen)
- Danh sách các loại bài tập:
  1. **Flashcards** - Luyện nhớ từ vựng với thẻ ghi nhớ
  2. **Trắc nghiệm** - Chọn đáp án đúng
  3. **Điền từ** - Điền từ còn thiếu vào chỗ trống
  4. **Nghe & Trả lời** - Nghe audio và chọn đáp án
  5. **Luyện nói** - Ghi âm và so sánh phát âm

### 4.2. Flashcards
- Hiển thị thẻ từ vựng
- Animation flip card 3D
- Mặt trước: Từ và pronunciation
- Mặt sau: Nghĩa và ví dụ
- Progress bar tiến độ
- Đánh dấu từ:
  - "Đã thuộc" (màu xanh)
  - "Chưa thuộc" (màu đỏ)
- Kết quả sau khi học xong:
  - Số từ đã thuộc
  - Số từ cần ôn tập
  - Nút "Học lại" hoặc "Hoàn thành"

### 4.3. Điền từ (Fill in the Blank)
- Hiển thị câu có chỗ trống
- Nhập đáp án vào ô trống
- Gợi ý (hint) cho mỗi câu
- Kiểm tra đáp án:
  - Đúng: Highlight màu xanh, icon check
  - Sai: Highlight màu đỏ, hiển thị đáp án đúng
- Tính điểm (10 điểm mỗi câu đúng)
- Hiển thị tiến độ và điểm số
- Dialog kết quả cuối cùng với emoji và thông điệp

### 4.4. Nghe & Trả lời (Listening)
- Phát audio (simulated)
- Nút play/pause audio
- Câu hỏi dựa trên nội dung audio
- 4 đáp án trắc nghiệm
- Hiển thị transcript sau khi trả lời
- Kiểm tra đáp án:
  - Đúng: Highlight màu xanh
  - Sai: Highlight màu đỏ
- Tính điểm (10 điểm mỗi câu đúng)
- Dialog kết quả cuối cùng

### 4.5. Trắc nghiệm (Quiz)
- Danh sách câu hỏi trắc nghiệm
- Progress bar tiến độ
- Hiển thị số câu hiện tại / tổng số câu
- Hiển thị điểm hiện tại
- 4 đáp án cho mỗi câu
- Giải thích (explanation) sau khi trả lời
- Tính điểm (10 điểm mỗi câu đúng)
- Màn hình kết quả:
  - Tổng điểm / điểm tối đa
  - Phần trăm chính xác
  - Emoji và thông điệp dựa trên kết quả
  - Số XP nhận được
  - Nút "Làm lại" hoặc "Quay lại"
- Tự động lưu kết quả và tính XP vào MySQL

---

## 💬 5. CHAT VỚI GIÁO VIÊN (Chat)

### 5.1. Danh sách chat (Chat List)
- Danh sách giáo viên có thể chat
- Thông tin mỗi giáo viên:
  - Avatar
  - Tên giáo viên
  - Môn học
  - Tin nhắn cuối cùng
  - Thời gian tin nhắn cuối
  - Số tin nhắn chưa đọc (badge)
  - Trạng thái online (chấm xanh)
- Nút tìm kiếm
- Click vào giáo viên để mở màn hình chat

### 5.2. Màn hình chat (Chat Screen)
- Header:
  - Avatar và tên giáo viên
  - Trạng thái "Đang hoạt động"
  - Nút gọi video
  - Nút gọi thoại
- Danh sách tin nhắn:
  - Tin nhắn của mình (align right, màu primary)
  - Tin nhắn của giáo viên (align left, màu xám)
  - Thời gian gửi tin nhắn
  - Hỗ trợ tin nhắn text
  - Hỗ trợ tin nhắn audio (voice message)
- Input area:
  - Nút đính kèm file
  - Nút gửi ảnh
  - Ô nhập text
  - Nút gửi tin nhắn / nút ghi âm (long press)
  - Hiển thị trạng thái "Đang ghi âm..."
- Auto scroll xuống tin nhắn mới nhất
- Simulated response từ giáo viên

---

## 📊 6. KIỂM TRA (Quiz Screen)

### 6.1. Làm bài kiểm tra
- Danh sách câu hỏi trắc nghiệm
- Progress bar tiến độ
- Số câu hỏi hiện tại / tổng số câu
- Hiển thị điểm số
- Câu hỏi và 4 đáp án
- Chọn đáp án và hiển thị kết quả ngay lập tức:
  - Đáp án đúng: màu xanh
  - Đáp án sai: màu đỏ
- Giải thích đáp án sau khi trả lời
- Nút "Câu tiếp theo" hoặc "Xem kết quả"

### 6.2. Kết quả kiểm tra
- Emoji và thông điệp dựa trên điểm số:
  - ≥80%: 🏆 Xuất sắc!
  - ≥60%: 👏 Tốt lắm!
  - ≥40%: 💪 Cố gắng thêm!
  - <40%: 📚 Hãy ôn tập lại!
- Tổng điểm / điểm tối đa
- Phần trăm chính xác
- Số XP nhận được
- Nút "Làm lại"
- Nút "Quay lại"
- Tự động lưu kết quả và cập nhật XP

---

## 👤 7. HỒ SƠ (Profile)

### 7.1. Thông tin cá nhân
- Avatar người dùng
- Tên người dùng
- Email
- Badge vai trò (Học viên, Giáo viên, Quản trị viên)

### 7.2. Thống kê cá nhân
- Ngày streak (số ngày học liên tiếp) 🔥
- Số từ đã học 📚
- Độ chính xác (average score) 🎯

### 7.3. Thành tích (Achievements)
- Danh sách thành tích với emoji
- Trạng thái mở khóa/khóa:
  - 🌟 Người mới (unlocked)
  - 📖 100 từ (unlocked)
  - 🏆 Tuần hoàn hảo (locked)
  - 💎 Chuyên gia (locked)

### 7.4. Menu tính năng
- **Lịch học**: Quản lý lịch học và nhắc nhở
- **Từ đã lưu**: Xem lại các từ đã đánh dấu
- **Lịch sử học**: Xem lại các bài đã học
- **Bảng xếp hạng**: So sánh với người học khác

### 7.5. Menu quản trị (chỉ dành cho Admin/Teacher)
- **Bảng điều khiển**: Quản lý khóa học và học viên

### 7.6. Các chức năng khác
- Nút cài đặt (icon settings)
- Nút đăng xuất

---

## ⚙️ 8. CÀI ĐẶT (Settings)

### 8.1. Học tập
- Mục tiêu hàng ngày:
  - Slider điều chỉnh (5-60 phút)
  - Hiển thị giá trị hiện tại

### 8.2. Thông báo
- Bật/tắt thông báo (Toggle)
- Bật/tắt âm thanh (Toggle)

### 8.3. Giao diện
- Bật/tắt chế độ tối (Dark Mode)
- Ngôn ngữ ứng dụng:
  - Tiếng Việt
  - English
  - 日本語
  - 한국어

### 8.4. Tài khoản
- Đổi mật khẩu
- Xóa tài khoản (màu đỏ, cảnh báo)

### 8.5. Thông tin
- Điều khoản sử dụng
- Chính sách bảo mật
- Phiên bản ứng dụng (1.0.0)

---

## 📅 9. LỊCH HỌC (Schedule)

### 9.1. Nhắc nhở hàng ngày
- Toggle bật/tắt nhắc nhở
- Chọn thời gian nhắc nhở (Time picker)

### 9.2. Lịch học
- Calendar chọn ngày (7 ngày)
- Highlight ngày hiện tại
- Highlight ngày được chọn
- Danh sách lịch học theo ngày
- Thông tin mỗi lịch:
  - Tiêu đề
  - Thời gian
  - Checkbox đánh dấu hoàn thành
  - Strikethrough khi hoàn thành
- Tổng số lịch đã hoàn thành / tổng số lịch

### 9.3. Quản lý lịch học
- Nút thêm lịch học mới
- Dialog thêm lịch:
  - Nhập tiêu đề
  - Chọn thời gian
- Menu chỉnh sửa/xóa lịch học
- Empty state khi chưa có lịch học

---

## 👨‍💼 10. QUẢN TRỊ (Admin Dashboard)

### 10.1. Dashboard tổng quan
- Thống kê tổng quan:
  - Số học viên
  - Số khóa học
  - Số bài học
  - Tỷ lệ hoàn thành (%)

### 10.2. Quản lý khóa học (Course Management)
- Danh sách tất cả khóa học
- Thông tin khóa học:
  - Tên khóa học
  - Ngôn ngữ và cấp độ
  - Số học viên đã đăng ký
  - Rating (sao)
- Thêm khóa học mới:
  - Nhập tên khóa học
  - Nhập mô tả
  - Chọn ngôn ngữ (English, Japanese, Korean, Chinese)
  - Chọn cấp độ (Beginner, Intermediate, Advanced)
- Chỉnh sửa khóa học:
  - Sửa tên khóa học
  - Sửa mô tả
- Xóa khóa học (có xác nhận)
- Quản lý bài học trong khóa học

### 10.3. Thống kê học viên (Student Analytics)
- Filter theo thời gian:
  - Hôm nay
  - 7 ngày
  - 30 ngày
  - Tất cả
- Thống kê:
  - Học viên mới (+% so với kỳ trước)
  - Hoạt động (+% so với kỳ trước)
  - Bài học hoàn thành (+% so với kỳ trước)
  - Thời gian học trung bình (+% so với kỳ trước)
- Biểu đồ hoạt động (placeholder)
- Khóa học phổ biến:
  - Tên khóa học
  - Số học viên
  - Tỷ lệ hoàn thành (%)
  - Progress bar
- Hoạt động gần đây:
  - Tên học viên
  - Hoạt động (hoàn thành bài học, đăng ký khóa học, điểm số, streak)
  - Thời gian
  - Icon tương ứng
- Nút xuất báo cáo

### 10.4. Các chức năng quản trị khác
- Quản lý người dùng (placeholder)
- Gửi thông báo (placeholder)
- Cài đặt hệ thống (placeholder)

---

## 📈 11. THEO DÕI TIẾN ĐỘ VÀ XP (Progress Tracking)

### 11.1. Thống kê tiến độ
- Tổng XP đã tích lũy
- Streak (số ngày học liên tiếp)
- Số từ đã học
- Số bài học đã hoàn thành
- Số bài kiểm tra đã làm
- Điểm trung bình
- Tổng thời gian học (phút)

### 11.2. Cách tích lũy XP
- Hoàn thành bài học: +5 XP mỗi từ
- Làm bài kiểm tra: +10 XP mỗi câu đúng
- Hoàn thành bài tập: Tùy loại bài tập

### 11.3. Tiến độ theo khóa học
- Progress bar cho mỗi khóa học
- Phần trăm hoàn thành
- Số bài học đã hoàn thành / tổng số bài học

---

## 🔔 12. THÔNG BÁO (Notifications)

### 12.1. Cài đặt thông báo
- Bật/tắt thông báo trong Settings
- Thiết lập thời gian nhắc nhở học tập
- Notification badge trên avatar

---

## 🎨 13. GIAO DIỆN VÀ UX

### 13.1. Thiết kế
- Material Design 3
- Color scheme tự động (seed color: #6366F1)
- Theme support (Light/Dark mode)
- Responsive design
- Smooth animations và transitions

### 13.2. Navigation
- Bottom navigation bar với 5 tab:
  1. Trang chủ
  2. Bài học
  3. Kiểm tra
  4. Chat
  5. Hồ sơ
- IndexedStack để giữ state giữa các màn hình

### 13.3. Components chung
- Progress bars
- Loading indicators
- Cards với elevation
- Dialogs và Alerts
- Snackbars cho thông báo
- Empty states
- Pull to refresh

---

## 🗄️ 14. MYSQL BACKEND

### 14.1. Authentication
- JWT Authentication
- Email/Password authentication
- Token-based session management

### 14.2. Database
- MySQL để lưu:
  - User profiles
  - Courses
  - Lessons
  - User progress
  - Learning activities
- Auto seed sample data khi database trống

### 14.3. Services
- AuthService: Quản lý authentication với JWT
- CourseService: Quản lý khóa học và bài học
- APIService: Kết nối với Node.js backend

---

## 📱 15. TECHNICAL FEATURES

### 15.1. State Management
- Provider pattern cho state management
- ChangeNotifier cho reactive updates

### 15.2. Data Models
- Course model
- Lesson model
- User model
- UserProgress model

### 15.3. Sample Data
- Dữ liệu mẫu cho khóa học
- Dữ liệu mẫu cho bài học
- Dữ liệu mẫu cho bài kiểm tra

---

## 📝 TỔNG KẾT

### Tổng số màn hình chính: 20+
1. Login Screen
2. Register Screen
3. Home Screen
4. Course Detail Screen
5. Lesson Screen
6. Lesson Detail Screen
7. Exercise Screen
8. Flashcard Screen
9. Fill Blank Screen
10. Listening Screen
11. Quiz Screen
12. Chat List Screen
13. Chat Screen
14. Profile Screen
15. Settings Screen
16. Schedule Screen
17. Admin Dashboard
18. Course Management Screen
19. Student Analytics Screen

### Tổng số tính năng chính: 100+
- Xác thực và tài khoản: 10+ tính năng
- Học tập và bài học: 30+ tính năng
- Bài tập và luyện tập: 20+ tính năng
- Chat và giao tiếp: 15+ tính năng
- Quản trị: 20+ tính năng
- Theo dõi và thống kê: 10+ tính năng
- Cài đặt và tùy chỉnh: 10+ tính năng

---

*Tài liệu này liệt kê đầy đủ tất cả các chức năng có trong ứng dụng học ngôn ngữ tính đến thời điểm hiện tại.*

