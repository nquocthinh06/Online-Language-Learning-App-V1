# Đặc tả Use Case Chi tiết - Language Learning App

## Thông tin tài liệu

| Thông tin | Chi tiết |
|-----------|----------|
| **Dự án** | Language Learning App |
| **Phiên bản** | 1.0 |
| **Ngày tạo** | 29/01/2026 |
| **Tác giả** | Nhóm phát triển UTH |

---

## Danh sách Use Case

| UC ID | Tên Use Case | Actor |
|-------|--------------|-------|
| UC01 | Đăng ký tài khoản | Guest |
| UC02 | Đăng nhập hệ thống | Guest |
| UC03 | Quên mật khẩu | Guest |
| UC04 | Quản lý hồ sơ cá nhân | Student, Teacher, Admin |
| UC05 | Đăng ký khóa học | Student |
| UC06 | Học bài học | Student |
| UC07 | Làm bài tập | Student |
| UC08 | Làm bài kiểm tra Quiz | Student |
| UC09 | Xem tiến độ học tập | Student |
| UC10 | Chat với giáo viên | Student, Teacher |
| UC11 | Quản lý khóa học | Teacher |
| UC12 | Quản lý bài học | Teacher |
| UC13 | Tạo câu hỏi Quiz | Teacher |
| UC14 | Gửi yêu cầu phê duyệt | Teacher |
| UC15 | Quản lý người dùng | Admin |
| UC16 | Kiểm duyệt nội dung | Admin |

---

## UC01: Đăng ký tài khoản

### Thông tin chung

| Thuộc tính | Giá trị |
|------------|---------|
| **Mã UC** | UC01 |
| **Tên UC** | Đăng ký tài khoản |
| **Tác nhân chính** | Guest |
| **Tác nhân phụ** | Không có |
| **Mô tả** | Cho phép người dùng mới tạo tài khoản để sử dụng hệ thống học ngôn ngữ |
| **Độ ưu tiên** | Cao |

### Điều kiện tiên quyết (Preconditions)

1. Người dùng chưa có tài khoản trong hệ thống
2. Người dùng có kết nối Internet
3. Ứng dụng đang hoạt động bình thường

### Điều kiện kết thúc (Postconditions)

**Thành công:**
- Tài khoản mới được tạo trong database với role = 'student'
- Bản ghi user_settings được khởi tạo với giá trị mặc định
- Bản ghi user_progress được khởi tạo với giá trị = 0
- Người dùng được chuyển đến màn hình đăng nhập

**Thất bại:**
- Không có thay đổi trong database
- Hiển thị thông báo lỗi phù hợp

### Luồng sự kiện chính (Main Flow)

| Bước | Tác nhân | Hệ thống |
|------|----------|----------|
| 1 | Người dùng mở ứng dụng | Hiển thị màn hình đăng nhập |
| 2 | Người dùng nhấn "Đăng ký" | Hiển thị màn hình đăng ký với form nhập liệu |
| 3 | Người dùng nhập thông tin: <br/>- Email (*) <br/>- Mật khẩu (*) <br/>- Xác nhận mật khẩu (*) <br/>- Họ và tên (*) <br/>- Ngày sinh (*) <br/>- Giới tính (*) <br/>- Ngôn ngữ mẹ đẻ (*) | Hiển thị form với các trường input |
| 4 | Người dùng nhấn nút "Đăng ký" | Validate dữ liệu đầu vào |
| 5 | | Kiểm tra email chưa tồn tại trong hệ thống |
| 6 | | Mã hóa mật khẩu bằng bcrypt |
| 7 | | Tạo bản ghi user mới với UUID |
| 8 | | Tạo bản ghi user_settings mặc định |
| 9 | | Tạo bản ghi user_progress với giá trị khởi tạo |
| 10 | | Hiển thị thông báo "Đăng ký thành công" |
| 11 | | Chuyển đến màn hình đăng nhập |

### Luồng thay thế (Alternative Flows)

**4a. Dữ liệu không hợp lệ:**
| Bước | Mô tả |
|------|-------|
| 4a.1 | Hệ thống phát hiện lỗi validation |
| 4a.2 | Hiển thị thông báo lỗi cụ thể: <br/>- "Email không đúng định dạng" <br/>- "Mật khẩu phải có ít nhất 6 ký tự" <br/>- "Mật khẩu xác nhận không khớp" <br/>- "Họ tên phải có ít nhất 2 ký tự" |
| 4a.3 | Quay lại bước 3 |

**5a. Email đã tồn tại:**
| Bước | Mô tả |
|------|-------|
| 5a.1 | Hệ thống phát hiện email đã được đăng ký |
| 5a.2 | Hiển thị thông báo "Email đã được sử dụng" |
| 5a.3 | Quay lại bước 3 |

**7a. Lỗi kết nối database:**
| Bước | Mô tả |
|------|-------|
| 7a.1 | Hệ thống không thể kết nối database |
| 7a.2 | Hiển thị thông báo "Lỗi hệ thống, vui lòng thử lại sau" |
| 7a.3 | Quay lại bước 3 |

### Yêu cầu đặc biệt

1. **Bảo mật:** Mật khẩu được mã hóa bằng bcrypt với 10 salt rounds
2. **Validation:**
   - Email: Đúng định dạng email (RFC 5322)
   - Password: Tối thiểu 6 ký tự
   - Display name: Tối thiểu 2 ký tự
   - Date of birth: Định dạng ISO 8601 (YYYY-MM-DD)
   - Gender: Chỉ chấp nhận 'male', 'female', 'other'
3. **Performance:** Thời gian xử lý < 3 giây

### Giao diện liên quan

- `register_screen.dart`

### API liên quan

- `POST /api/auth/register`

---

## UC02: Đăng nhập hệ thống

### Thông tin chung

| Thuộc tính | Giá trị |
|------------|---------|
| **Mã UC** | UC02 |
| **Tên UC** | Đăng nhập hệ thống |
| **Tác nhân chính** | Guest |
| **Tác nhân phụ** | Không có |
| **Mô tả** | Cho phép người dùng đăng nhập vào hệ thống để sử dụng các chức năng theo vai trò |
| **Độ ưu tiên** | Cao |

### Điều kiện tiên quyết (Preconditions)

1. Người dùng đã có tài khoản trong hệ thống
2. Tài khoản không bị khóa (is_locked = false)
3. Người dùng có kết nối Internet

### Điều kiện kết thúc (Postconditions)

**Thành công:**
- JWT token được tạo và lưu vào local storage
- Thông tin user được cache trong AuthService
- Người dùng được điều hướng đến màn hình tương ứng với vai trò

**Thất bại:**
- Không có token được tạo
- Hiển thị thông báo lỗi phù hợp

### Luồng sự kiện chính (Main Flow)

| Bước | Tác nhân | Hệ thống |
|------|----------|----------|
| 1 | Người dùng mở ứng dụng | Hiển thị màn hình đăng nhập |
| 2 | Người dùng nhập Email | Hiển thị input email |
| 3 | Người dùng nhập Mật khẩu | Hiển thị input password (ẩn ký tự) |
| 4 | Người dùng nhấn "Đăng nhập" | Gửi request đến server |
| 5 | | Tìm user theo email trong database |
| 6 | | So sánh mật khẩu với hash đã lưu |
| 7 | | Kiểm tra tài khoản không bị khóa |
| 8 | | Tạo JWT token với thời hạn 7 ngày |
| 9 | | Trả về token và thông tin user |
| 10 | | Lưu token vào SharedPreferences |
| 11 | | Điều hướng theo vai trò: <br/>- Student → Home Screen <br/>- Teacher → Dashboard <br/>- Admin → Admin Dashboard |

### Luồng thay thế (Alternative Flows)

**5a. Email không tồn tại:**
| Bước | Mô tả |
|------|-------|
| 5a.1 | Hệ thống không tìm thấy user với email đã nhập |
| 5a.2 | Hiển thị thông báo "Email hoặc mật khẩu không chính xác" |
| 5a.3 | Quay lại bước 2 |

**6a. Mật khẩu sai:**
| Bước | Mô tả |
|------|-------|
| 6a.1 | Mật khẩu không khớp với hash |
| 6a.2 | Hiển thị thông báo "Email hoặc mật khẩu không chính xác" |
| 6a.3 | Quay lại bước 2 |

**7a. Tài khoản bị khóa:**
| Bước | Mô tả |
|------|-------|
| 7a.1 | Phát hiện is_locked = true |
| 7a.2 | Hiển thị thông báo "Tài khoản của bạn đã bị khóa. Vui lòng liên hệ Admin" |
| 7a.3 | Quay lại bước 2 |

**2a. Người dùng chọn "Quên mật khẩu":**
| Bước | Mô tả |
|------|-------|
| 2a.1 | Người dùng nhấn link "Quên mật khẩu" |
| 2a.2 | Chuyển đến UC03 (Quên mật khẩu) |

### Yêu cầu đặc biệt

1. **Bảo mật:**
   - Không tiết lộ email có tồn tại hay không (dùng thông báo chung)
   - JWT token có thời hạn 7 ngày
   - Token chứa: userId, email, role
2. **UX:**
   - Hỗ trợ hiển thị/ẩn mật khẩu
   - Remember login (tự động đăng nhập lần sau)
3. **Performance:** Thời gian xử lý < 2 giây

### Giao diện liên quan

- `login_screen.dart`

### API liên quan

- `POST /api/auth/login`

---

## UC03: Quên mật khẩu

### Thông tin chung

| Thuộc tính | Giá trị |
|------------|---------|
| **Mã UC** | UC03 |
| **Tên UC** | Quên mật khẩu |
| **Tác nhân chính** | Guest |
| **Tác nhân phụ** | Không có |
| **Mô tả** | Cho phép người dùng đặt lại mật khẩu khi quên thông qua token gửi qua email |
| **Độ ưu tiên** | Trung bình |

### Điều kiện tiên quyết (Preconditions)

1. Người dùng có tài khoản với email đã đăng ký
2. Người dùng có quyền truy cập email đã đăng ký

### Điều kiện kết thúc (Postconditions)

**Thành công:**
- Mật khẩu mới được cập nhật trong database
- Token reset password được đánh dấu đã sử dụng
- Người dùng có thể đăng nhập với mật khẩu mới

**Thất bại:**
- Mật khẩu không thay đổi
- Hiển thị thông báo lỗi phù hợp

### Luồng sự kiện chính (Main Flow)

| Bước | Tác nhân | Hệ thống |
|------|----------|----------|
| 1 | Từ màn hình đăng nhập, nhấn "Quên mật khẩu" | Hiển thị màn hình yêu cầu reset password |
| 2 | Nhập email đã đăng ký | Hiển thị input email |
| 3 | Nhấn "Gửi yêu cầu" | Kiểm tra email tồn tại trong hệ thống |
| 4 | | Tạo token reset (64 ký tự, unique) |
| 5 | | Lưu token vào bảng password_reset_tokens với thời hạn 1 giờ |
| 6 | | Hiển thị thông báo "Vui lòng kiểm tra email" |
| 7 | Nhập token từ email | Hiển thị form nhập token |
| 8 | Nhập mật khẩu mới và xác nhận | Hiển thị form mật khẩu mới |
| 9 | Nhấn "Đặt lại mật khẩu" | Validate token còn hiệu lực |
| 10 | | Validate mật khẩu mới |
| 11 | | Cập nhật password_hash trong bảng users |
| 12 | | Đánh dấu token đã sử dụng (used_at) |
| 13 | | Hiển thị "Đặt lại mật khẩu thành công" |
| 14 | | Chuyển về màn hình đăng nhập |

### Luồng thay thế (Alternative Flows)

**3a. Email không tồn tại:**
| Bước | Mô tả |
|------|-------|
| 3a.1 | Email không có trong hệ thống |
| 3a.2 | Vẫn hiển thị "Vui lòng kiểm tra email" (bảo mật) |

**9a. Token không hợp lệ:**
| Bước | Mô tả |
|------|-------|
| 9a.1 | Token không tồn tại hoặc đã được sử dụng |
| 9a.2 | Hiển thị "Token không hợp lệ" |
| 9a.3 | Quay lại bước 2 |

**9b. Token hết hạn:**
| Bước | Mô tả |
|------|-------|
| 9b.1 | Token đã quá thời hạn 1 giờ |
| 9b.2 | Hiển thị "Token đã hết hạn, vui lòng yêu cầu mới" |
| 9b.3 | Quay lại bước 2 |

### Yêu cầu đặc biệt

1. **Bảo mật:**
   - Token là chuỗi random 64 ký tự
   - Token chỉ có hiệu lực trong 1 giờ
   - Mỗi token chỉ sử dụng được 1 lần
   - Không tiết lộ email có tồn tại hay không
2. **Validation:** Mật khẩu mới phải có ít nhất 6 ký tự

### Giao diện liên quan

- `reset_password_screen.dart`

### API liên quan

- `POST /api/auth/reset-password-request`
- `POST /api/auth/reset-password`

---

## UC04: Quản lý hồ sơ cá nhân

### Thông tin chung

| Thuộc tính | Giá trị |
|------------|---------|
| **Mã UC** | UC04 |
| **Tên UC** | Quản lý hồ sơ cá nhân |
| **Tác nhân chính** | Student, Teacher, Admin |
| **Tác nhân phụ** | Không có |
| **Mô tả** | Cho phép người dùng xem và cập nhật thông tin cá nhân của mình |
| **Độ ưu tiên** | Cao |

### Điều kiện tiên quyết (Preconditions)

1. Người dùng đã đăng nhập vào hệ thống
2. Có JWT token hợp lệ

### Điều kiện kết thúc (Postconditions)

**Thành công:**
- Thông tin profile được cập nhật trong database
- Giao diện hiển thị thông tin mới

**Thất bại:**
- Thông tin không thay đổi
- Hiển thị thông báo lỗi

### Luồng sự kiện chính (Main Flow)

| Bước | Tác nhân | Hệ thống |
|------|----------|----------|
| 1 | Người dùng chọn tab "Hồ sơ" hoặc icon Profile | Gọi API lấy thông tin profile |
| 2 | | Hiển thị thông tin hồ sơ: <br/>- Avatar <br/>- Họ tên <br/>- Email <br/>- Số điện thoại <br/>- Vị trí <br/>- Thống kê học tập (XP, Streak, Words learned) |
| 3 | Người dùng nhấn "Chỉnh sửa" | Hiển thị màn hình chỉnh sửa hồ sơ |
| 4 | Người dùng cập nhật thông tin: <br/>- Họ tên <br/>- Số điện thoại <br/>- Vị trí <br/>- Avatar URL | Hiển thị form với giá trị hiện tại |
| 5 | Người dùng nhấn "Lưu" | Validate dữ liệu |
| 6 | | Gửi request cập nhật đến server |
| 7 | | Cập nhật bảng users |
| 8 | | Hiển thị thông báo "Cập nhật thành công" |
| 9 | | Quay lại màn hình hồ sơ với thông tin mới |

### Luồng thay thế (Alternative Flows)

**5a. Dữ liệu không hợp lệ:**
| Bước | Mô tả |
|------|-------|
| 5a.1 | Validate thất bại |
| 5a.2 | Hiển thị lỗi cụ thể cho từng trường |
| 5a.3 | Quay lại bước 4 |

**6a. Lỗi mạng:**
| Bước | Mô tả |
|------|-------|
| 6a.1 | Không thể kết nối server |
| 6a.2 | Hiển thị "Lỗi kết nối, vui lòng thử lại" |
| 6a.3 | Quay lại bước 4 |

**3a. Xem tiến độ chi tiết:**
| Bước | Mô tả |
|------|-------|
| 3a.1 | Người dùng nhấn vào phần thống kê |
| 3a.2 | Chuyển đến UC09 (Xem tiến độ học tập) |

### Yêu cầu đặc biệt

1. **Bảo mật:** Email không thể thay đổi
2. **Validation:**
   - Display name: 2-100 ký tự
   - Phone number: Định dạng số điện thoại hợp lệ
   - Photo URL: URL hợp lệ (http/https)
3. **UX:** Hiển thị preview avatar khi thay đổi URL

### Giao diện liên quan

- `profile_screen.dart`
- `edit_profile_screen.dart`

### API liên quan

- `GET /api/auth/profile`
- `PUT /api/auth/profile`

---

## UC05: Đăng ký khóa học

### Thông tin chung

| Thuộc tính | Giá trị |
|------------|---------|
| **Mã UC** | UC05 |
| **Tên UC** | Đăng ký khóa học |
| **Tác nhân chính** | Student |
| **Tác nhân phụ** | Không có |
| **Mô tả** | Cho phép học viên duyệt, tìm kiếm và đăng ký tham gia khóa học |
| **Độ ưu tiên** | Cao |

### Điều kiện tiên quyết (Preconditions)

1. Người dùng đã đăng nhập với vai trò Student
2. Khóa học đã được publish (is_published = true)

### Điều kiện kết thúc (Postconditions)

**Thành công:**
- Bản ghi user_course_progress được tạo
- enrolled_count của course tăng lên 1
- Học viên có thể truy cập nội dung khóa học

**Thất bại:**
- Không có thay đổi trong database
- Hiển thị thông báo lỗi

### Luồng sự kiện chính (Main Flow)

| Bước | Tác nhân | Hệ thống |
|------|----------|----------|
| 1 | Học viên vào màn hình Home | Gọi API lấy danh sách khóa học |
| 2 | | Hiển thị danh sách khóa học với: <br/>- Hình ảnh/Icon <br/>- Tên khóa học <br/>- Ngôn ngữ <br/>- Cấp độ <br/>- Rating <br/>- Số người đăng ký |
| 3 | Học viên có thể: <br/>- Tìm kiếm theo tên <br/>- Lọc theo ngôn ngữ <br/>- Lọc theo cấp độ | Gọi API với query parameters |
| 4 | Học viên chọn một khóa học | Gọi API lấy chi tiết khóa học |
| 5 | | Hiển thị chi tiết: <br/>- Thông tin khóa học <br/>- Giáo viên <br/>- Mô tả <br/>- Danh sách bài học <br/>- Nút "Đăng ký" |
| 6 | Học viên nhấn "Đăng ký" | Kiểm tra chưa đăng ký khóa học này |
| 7 | | Tạo bản ghi user_course_progress |
| 8 | | Tăng enrolled_count của course |
| 9 | | Hiển thị thông báo "Đăng ký thành công" |
| 10 | | Nút chuyển thành "Bắt đầu học" |

### Luồng thay thế (Alternative Flows)

**6a. Đã đăng ký:**
| Bước | Mô tả |
|------|-------|
| 6a.1 | Phát hiện học viên đã enroll khóa học |
| 6a.2 | Hiển thị nút "Tiếp tục học" thay vì "Đăng ký" |
| 6a.3 | Khi nhấn → Chuyển đến UC06 (Học bài học) |

**5a. Khóa học chưa có bài học:**
| Bước | Mô tả |
|------|-------|
| 5a.1 | total_lessons = 0 |
| 5a.2 | Hiển thị thông báo "Khóa học đang được cập nhật" |
| 5a.3 | Ẩn nút "Đăng ký" |

**3a. Không có kết quả:**
| Bước | Mô tả |
|------|-------|
| 3a.1 | Không tìm thấy khóa học phù hợp |
| 3a.2 | Hiển thị "Không tìm thấy khóa học" |

### Yêu cầu đặc biệt

1. **Filter options:**
   - Ngôn ngữ: English, Japanese, Korean, Chinese, French, Spanish
   - Cấp độ: Beginner, Intermediate, Advanced
2. **Sorting:**
   - Mặc định: Mới nhất
   - Popular: Theo enrolled_count
   - Rating: Theo điểm đánh giá
3. **Pagination:** 10 khóa học/trang

### Giao diện liên quan

- `home_screen.dart`
- `course_detail_screen.dart`

### API liên quan

- `GET /api/courses`
- `GET /api/courses/:id`
- `POST /api/courses/:id/enroll`

---

## UC06: Học bài học

### Thông tin chung

| Thuộc tính | Giá trị |
|------------|---------|
| **Mã UC** | UC06 |
| **Tên UC** | Học bài học |
| **Tác nhân chính** | Student |
| **Tác nhân phụ** | Không có |
| **Mô tả** | Cho phép học viên xem nội dung bài học và học từ vựng, ngữ pháp |
| **Độ ưu tiên** | Cao |

### Điều kiện tiên quyết (Preconditions)

1. Học viên đã đăng ký khóa học chứa bài học
2. Bài học đã được publish

### Điều kiện kết thúc (Postconditions)

**Thành công:**
- Hoạt động học được ghi nhận trong learning_activities
- words_learned được cập nhật (nếu là bài vocabulary)
- Tiến độ khóa học được cập nhật

**Thất bại:**
- Không ghi nhận hoạt động

### Luồng sự kiện chính (Main Flow)

| Bước | Tác nhân | Hệ thống |
|------|----------|----------|
| 1 | Từ chi tiết khóa học, chọn bài học | Gọi API lấy chi tiết bài học |
| 2 | | Hiển thị thông tin bài học: <br/>- Tiêu đề <br/>- Mô tả <br/>- Loại (Vocabulary/Grammar/Listening...) <br/>- Thời lượng |
| 3 | Học viên nhấn "Bắt đầu học" | Gọi API lấy nội dung bài học |
| 4 | | **Với bài Vocabulary:** <br/>Hiển thị danh sách từ vựng: <br/>- Từ gốc <br/>- Nghĩa <br/>- Phát âm <br/>- Ví dụ <br/>- Nút phát audio |
| 5 | Học viên học từng từ, có thể: <br/>- Nghe phát âm <br/>- Xem ví dụ <br/>- Đánh dấu đã học | Cập nhật UI theo tương tác |
| 6 | Học viên hoàn thành bài học | Ghi nhận vào learning_activities: <br/>- activity_type = 'lesson' <br/>- time_spent_seconds <br/>- words_learned |
| 7 | | Cập nhật user_progress: <br/>- lessons_completed++ <br/>- words_learned += số từ mới |
| 8 | | Cập nhật user_course_progress: <br/>- completed_lessons++ <br/>- progress_percent |
| 9 | | Hiển thị màn hình hoàn thành với XP earned |

### Luồng thay thế (Alternative Flows)

**4a. Bài học Grammar:**
| Bước | Mô tả |
|------|-------|
| 4a.1 | Hiển thị nội dung ngữ pháp |
| 4a.2 | Giải thích quy tắc |
| 4a.3 | Ví dụ minh họa |

**4b. Bài học Listening:**
| Bước | Mô tả |
|------|-------|
| 4b.1 | Hiển thị audio player |
| 4b.2 | Phát audio bài nghe |
| 4b.3 | Hiển thị transcript (nếu có) |

**5a. Làm bài tập:**
| Bước | Mô tả |
|------|-------|
| 5a.1 | Học viên nhấn "Làm bài tập" |
| 5a.2 | Chuyển đến UC07 (Làm bài tập) |

### Yêu cầu đặc biệt

1. **Tracking:**
   - Ghi nhận thời gian học
   - Đếm số từ đã học
2. **Audio:** Hỗ trợ phát audio với audioplayers
3. **Progress:** Tự động save progress khi thoát

### Giao diện liên quan

- `lesson_screen.dart`
- `lesson_detail_screen.dart`

### API liên quan

- `GET /api/lessons/:id`
- `GET /api/lessons/:id/contents`
- `POST /api/progress/log-activity`

---

## UC07: Làm bài tập

### Thông tin chung

| Thuộc tính | Giá trị |
|------------|---------|
| **Mã UC** | UC07 |
| **Tên UC** | Làm bài tập |
| **Tác nhân chính** | Student |
| **Tác nhân phụ** | Không có |
| **Mô tả** | Cho phép học viên luyện tập thông qua các dạng bài tập: Flashcard, Fill-in-blank, Listening |
| **Độ ưu tiên** | Cao |

### Điều kiện tiên quyết (Preconditions)

1. Học viên đã học bài học tương ứng
2. Bài học có exercises

### Điều kiện kết thúc (Postconditions)

**Thành công:**
- Điểm số được ghi nhận
- XP được cộng vào user_progress
- Hoạt động được log

**Thất bại:**
- Không ghi nhận kết quả

### Luồng sự kiện chính (Main Flow)

| Bước | Tác nhân | Hệ thống |
|------|----------|----------|
| 1 | Từ bài học, chọn loại bài tập | Hiển thị các option: <br/>- Flashcard <br/>- Fill-in-blank <br/>- Listening |
| 2 | Học viên chọn "Flashcard" | Gọi API lấy danh sách từ vựng |
| 3 | | Hiển thị thẻ flashcard với mặt trước (từ gốc) |
| 4 | Học viên tap để lật thẻ | Hiển thị mặt sau (nghĩa, phát âm, ví dụ) |
| 5 | Học viên swipe: <br/>- Phải: Đã nhớ <br/>- Trái: Chưa nhớ | Đánh dấu trạng thái và chuyển thẻ tiếp |
| 6 | Lặp lại cho đến hết | Tính điểm dựa trên số thẻ đã nhớ |
| 7 | | Hiển thị kết quả: <br/>- Số thẻ đã nhớ / tổng <br/>- XP earned |
| 8 | | Cập nhật user_progress |

### Luồng thay thế (Alternative Flows)

**2a. Chọn Fill-in-blank:**
| Bước | Mô tả |
|------|-------|
| 2a.1 | Gọi API lấy bài tập fill-blank |
| 2a.2 | Hiển thị câu với chỗ trống (___) |
| 2a.3 | Học viên nhập từ còn thiếu |
| 2a.4 | Kiểm tra đáp án |
| 2a.5 | Hiển thị đúng/sai và giải thích |

**2b. Chọn Listening:**
| Bước | Mô tả |
|------|-------|
| 2b.1 | Gọi API lấy bài tập listening |
| 2b.2 | Phát audio câu hỏi |
| 2b.3 | Hiển thị các đáp án để chọn |
| 2b.4 | Học viên chọn đáp án |
| 2b.5 | Kiểm tra và hiển thị kết quả |

### Yêu cầu đặc biệt

1. **Flashcard:**
   - Animation lật thẻ mượt mà
   - Swipe gesture detection
2. **Fill-blank:**
   - Case-insensitive comparison
   - Trim whitespace
3. **Listening:**
   - Cho phép nghe lại nhiều lần
   - Hiển thị transcript sau khi trả lời
4. **XP calculation:** 10 XP per correct answer

### Giao diện liên quan

- `exercise_screen.dart`
- `flashcard_screen.dart`
- `fill_blank_screen.dart`
- `listening_screen.dart`

### API liên quan

- `GET /api/lessons/:id/exercises`
- `POST /api/progress/log-activity`

---

## UC08: Làm bài kiểm tra Quiz

### Thông tin chung

| Thuộc tính | Giá trị |
|------------|---------|
| **Mã UC** | UC08 |
| **Tên UC** | Làm bài kiểm tra Quiz |
| **Tác nhân chính** | Student |
| **Tác nhân phụ** | Không có |
| **Mô tả** | Cho phép học viên làm bài kiểm tra trắc nghiệm để đánh giá kiến thức |
| **Độ ưu tiên** | Cao |

### Điều kiện tiên quyết (Preconditions)

1. Học viên đã đăng ký khóa học
2. Khóa học có câu hỏi quiz đã publish

### Điều kiện kết thúc (Postconditions)

**Thành công:**
- Quiz attempt được lưu với điểm số
- XP được cộng dựa trên điểm
- quizzes_taken và average_score được cập nhật

**Thất bại:**
- Không lưu kết quả

### Luồng sự kiện chính (Main Flow)

| Bước | Tác nhân | Hệ thống |
|------|----------|----------|
| 1 | Từ khóa học, chọn "Làm Quiz" | Gọi API bắt đầu quiz |
| 2 | | Tạo quiz_attempt với started_at |
| 3 | | Lấy danh sách câu hỏi (shuffle nếu cấu hình) |
| 4 | | Hiển thị câu hỏi đầu tiên: <br/>- Nội dung câu hỏi <br/>- Các đáp án (A, B, C, D) <br/>- Progress bar (1/n) |
| 5 | Học viên chọn đáp án | Lưu câu trả lời tạm thời |
| 6 | Học viên nhấn "Tiếp theo" | Chuyển sang câu hỏi kế tiếp |
| 7 | Lặp lại bước 4-6 cho đến câu cuối | |
| 8 | Học viên nhấn "Nộp bài" | Gọi API submit quiz |
| 9 | | Chấm điểm từng câu |
| 10 | | Tính điểm tổng: (số câu đúng / tổng câu) × 100 |
| 11 | | Lưu quiz_attempt với: <br/>- completed_at <br/>- score <br/>- answers (JSON) |
| 12 | | Cập nhật user_progress: <br/>- total_xp += score × 10 <br/>- quizzes_taken++ <br/>- Recalculate average_score |
| 13 | | Hiển thị kết quả: <br/>- Điểm số <br/>- Số câu đúng/sai <br/>- Review từng câu với giải thích |

### Luồng thay thế (Alternative Flows)

**8a. Hết thời gian (nếu có time limit):**
| Bước | Mô tả |
|------|-------|
| 8a.1 | Countdown đến 0 |
| 8a.2 | Tự động submit với các câu đã trả lời |
| 8a.3 | Tiếp tục từ bước 9 |

**5a. Câu hỏi True/False:**
| Bước | Mô tả |
|------|-------|
| 5a.1 | Chỉ hiển thị 2 option: True / False |

**5b. Câu hỏi Fill-blank:**
| Bước | Mô tả |
|------|-------|
| 5b.1 | Hiển thị text input thay vì options |
| 5b.2 | Học viên nhập câu trả lời |

### Yêu cầu đặc biệt

1. **Anti-cheating:**
   - Ghi nhận thời gian bắt đầu/kết thúc
   - Không cho phép làm lại cùng attempt
   - Lưu tất cả câu trả lời
2. **Scoring:**
   - XP = score percentage × 10
   - Minimum 0 XP, maximum 100 XP per quiz
3. **Review:**
   - Hiển thị đáp án đúng cho câu sai
   - Hiển thị explanation nếu có

### Giao diện liên quan

- `quiz_screen.dart`

### API liên quan

- `GET /api/lessons/quiz/:courseId`
- `POST /api/lessons/quiz-start`
- `POST /api/lessons/quiz-submit`

---

## UC09: Xem tiến độ học tập

### Thông tin chung

| Thuộc tính | Giá trị |
|------------|---------|
| **Mã UC** | UC09 |
| **Tên UC** | Xem tiến độ học tập |
| **Tác nhân chính** | Student |
| **Tác nhân phụ** | Không có |
| **Mô tả** | Cho phép học viên xem thống kê và tiến độ học tập cá nhân |
| **Độ ưu tiên** | Trung bình |

### Điều kiện tiên quyết (Preconditions)

1. Học viên đã đăng nhập

### Điều kiện kết thúc (Postconditions)

**Thành công:**
- Hiển thị đầy đủ thống kê học tập

### Luồng sự kiện chính (Main Flow)

| Bước | Tác nhân | Hệ thống |
|------|----------|----------|
| 1 | Học viên vào Home hoặc Profile | Gọi API lấy progress summary |
| 2 | | Hiển thị tổng quan: <br/>- **Total XP**: Tổng điểm kinh nghiệm <br/>- **Current Streak**: Số ngày học liên tiếp <br/>- **Longest Streak**: Chuỗi dài nhất <br/>- **Words Learned**: Số từ đã học <br/>- **Lessons Completed**: Số bài hoàn thành <br/>- **Quizzes Taken**: Số quiz đã làm <br/>- **Average Score**: Điểm trung bình |
| 3 | Học viên xem chi tiết tiến độ khóa học | Gọi API lấy course progress |
| 4 | | Hiển thị từng khóa học: <br/>- Tên khóa học <br/>- Progress bar (%) <br/>- Completed / Total lessons |
| 5 | Học viên xem biểu đồ hoạt động | Render chart với fl_chart |
| 6 | | Hiển thị biểu đồ hoạt động theo tuần |

### Luồng thay thế (Alternative Flows)

**2a. Chưa có hoạt động:**
| Bước | Mô tả |
|------|-------|
| 2a.1 | Tất cả giá trị = 0 |
| 2a.2 | Hiển thị message khuyến khích: "Bắt đầu học ngay để tích lũy XP!" |

### Yêu cầu đặc biệt

1. **Streak logic:**
   - Reset về 0 nếu không học trong 1 ngày
   - Tính theo last_active_date
2. **Charts:**
   - Sử dụng fl_chart library
   - Hiển thị 7 ngày gần nhất

### Giao diện liên quan

- `home_screen.dart`
- `profile_screen.dart`

### API liên quan

- `GET /api/progress`
- `GET /api/progress/courses`

---

## UC10: Chat với giáo viên

### Thông tin chung

| Thuộc tính | Giá trị |
|------------|---------|
| **Mã UC** | UC10 |
| **Tên UC** | Chat với giáo viên |
| **Tác nhân chính** | Student, Teacher |
| **Tác nhân phụ** | Không có |
| **Mô tả** | Cho phép học viên và giáo viên trao đổi thông tin qua tin nhắn |
| **Độ ưu tiên** | Trung bình |

### Điều kiện tiên quyết (Preconditions)

1. Cả hai bên đã đăng nhập
2. Student đã đăng ký khóa học của Teacher

### Điều kiện kết thúc (Postconditions)

**Thành công:**
- Tin nhắn được lưu trong chat_messages
- Người nhận thấy tin nhắn mới

### Luồng sự kiện chính (Main Flow)

| Bước | Tác nhân | Hệ thống |
|------|----------|----------|
| 1 | Người dùng vào tab "Chat" | Gọi API lấy danh sách contacts |
| 2 | | Hiển thị danh sách liên hệ: <br/>- Avatar <br/>- Tên <br/>- Tin nhắn cuối <br/>- Thời gian <br/>- Badge unread |
| 3 | Chọn một liên hệ | Gọi API lấy lịch sử tin nhắn |
| 4 | | Hiển thị conversation: <br/>- Tin nhắn gửi (bên phải) <br/>- Tin nhắn nhận (bên trái) <br/>- Thời gian |
| 5 | Nhập tin nhắn vào input | |
| 6 | Nhấn nút gửi | Gọi API gửi tin nhắn |
| 7 | | Lưu vào chat_messages với: <br/>- sender_id <br/>- receiver_id <br/>- content <br/>- type = 'text' <br/>- is_read = false |
| 8 | | Hiển thị tin nhắn trong conversation |
| 9 | | Cập nhật danh sách contacts |

### Luồng thay thế (Alternative Flows)

**2a. Chưa có conversation:**
| Bước | Mô tả |
|------|-------|
| 2a.1 | Danh sách trống |
| 2a.2 | Hiển thị "Không có cuộc trò chuyện" |

**6a. Gửi thất bại:**
| Bước | Mô tả |
|------|-------|
| 6a.1 | Lỗi mạng |
| 6a.2 | Hiển thị icon lỗi trên tin nhắn |
| 6a.3 | Cho phép retry |

**5a. Gửi media:**
| Bước | Mô tả |
|------|-------|
| 5a.1 | Chọn gửi hình ảnh/audio |
| 5a.2 | Upload media |
| 5a.3 | Gửi với type = 'image' / 'audio' |

### Yêu cầu đặc biệt

1. **Message types:** text, audio, image
2. **Read status:** Đánh dấu is_read khi xem
3. **Ordering:** Tin nhắn mới nhất ở dưới cùng

### Giao diện liên quan

- `chat_list_screen.dart`
- `chat_screen.dart`

### API liên quan

- `GET /api/chat/contacts`
- `GET /api/chat/messages/:contactId`
- `POST /api/chat/messages`
- `PUT /api/chat/messages/:id/read`

---

## UC11: Quản lý khóa học (Teacher)

### Thông tin chung

| Thuộc tính | Giá trị |
|------------|---------|
| **Mã UC** | UC11 |
| **Tên UC** | Quản lý khóa học |
| **Tác nhân chính** | Teacher |
| **Tác nhân phụ** | Admin (duyệt) |
| **Mô tả** | Cho phép giáo viên tạo và quản lý khóa học của mình |
| **Độ ưu tiên** | Cao |

### Điều kiện tiên quyết (Preconditions)

1. Người dùng đăng nhập với vai trò Teacher

### Điều kiện kết thúc (Postconditions)

**Thành công:**
- Khóa học được tạo/cập nhật/xóa trong database
- Nếu mới tạo: is_published = false, chờ Admin duyệt

### Luồng sự kiện chính (Main Flow)

| Bước | Tác nhân | Hệ thống |
|------|----------|----------|
| 1 | Teacher vào Dashboard | Hiển thị menu quản lý |
| 2 | Chọn "Quản lý khóa học" | Gọi API lấy danh sách khóa học của teacher |
| 3 | | Hiển thị danh sách với: <br/>- Tên khóa học <br/>- Trạng thái (Draft/Pending/Published) <br/>- Số bài học <br/>- Số học viên |
| 4 | Nhấn "Tạo khóa học mới" | Hiển thị form tạo khóa học |
| 5 | Nhập thông tin: <br/>- Tiêu đề (*) <br/>- Mô tả <br/>- Ngôn ngữ (*) <br/>- Cấp độ (*) <br/>- Hình ảnh URL | Validate input |
| 6 | Nhấn "Tạo" | Gọi API tạo khóa học |
| 7 | | Tạo course với is_published = false |
| 8 | | Hiển thị "Tạo khóa học thành công" |
| 9 | | Quay lại danh sách khóa học |

### Luồng thay thế (Alternative Flows)

**4a. Sửa khóa học:**
| Bước | Mô tả |
|------|-------|
| 4a.1 | Chọn khóa học → Nhấn "Sửa" |
| 4a.2 | Hiển thị form với thông tin hiện tại |
| 4a.3 | Cập nhật thông tin |
| 4a.4 | Nhấn "Lưu" → Gọi API update |

**4b. Xóa khóa học:**
| Bước | Mô tả |
|------|-------|
| 4b.1 | Chọn khóa học → Nhấn "Xóa" |
| 4b.2 | Hiển thị dialog xác nhận |
| 4b.3 | Xác nhận → Gọi API delete |
| 4b.4 | Cascade delete: lessons, contents, exercises |

**3a. Xem chi tiết:**
| Bước | Mô tả |
|------|-------|
| 3a.1 | Chọn khóa học |
| 3a.2 | Hiển thị chi tiết + danh sách bài học |
| 3a.3 | Có thể chuyển đến UC12 (Quản lý bài học) |

### Yêu cầu đặc biệt

1. **Languages:** English, Japanese, Korean, Chinese, French, Spanish, German
2. **Levels:** Beginner, Intermediate, Advanced
3. **Validation:**
   - Title: 3-255 ký tự
   - Description: 5+ ký tự

### Giao diện liên quan

- `admin_dashboard.dart` (Teacher view)
- `course_management_screen.dart`

### API liên quan

- `GET /api/courses?includeUnpublished=true`
- `POST /api/courses`
- `PUT /api/courses/:id`
- `DELETE /api/courses/:id`

---

## UC12: Quản lý bài học (Teacher)

### Thông tin chung

| Thuộc tính | Giá trị |
|------------|---------|
| **Mã UC** | UC12 |
| **Tên UC** | Quản lý bài học |
| **Tác nhân chính** | Teacher |
| **Tác nhân phụ** | Không có |
| **Mô tả** | Cho phép giáo viên thêm, sửa, xóa bài học và nội dung trong khóa học |
| **Độ ưu tiên** | Cao |

### Điều kiện tiên quyết (Preconditions)

1. Teacher đã tạo khóa học
2. Đang ở màn hình quản lý khóa học

### Điều kiện kết thúc (Postconditions)

**Thành công:**
- Bài học được tạo/cập nhật/xóa
- total_lessons của course được cập nhật tự động

### Luồng sự kiện chính (Main Flow)

| Bước | Tác nhân | Hệ thống |
|------|----------|----------|
| 1 | Từ khóa học, chọn "Quản lý bài học" | Gọi API lấy danh sách lessons |
| 2 | | Hiển thị danh sách bài học theo order_index |
| 3 | Nhấn "Thêm bài học" | Hiển thị form tạo bài học |
| 4 | Nhập thông tin: <br/>- Tiêu đề (*) <br/>- Mô tả (*) <br/>- Loại (*): Vocabulary/Grammar/Listening/Speaking/Reading <br/>- Thứ tự <br/>- Thời lượng (phút) <br/>- Video URL <br/>- Audio URL | Validate input |
| 5 | Nhấn "Tạo" | Gọi API tạo lesson |
| 6 | | Tạo lesson với is_published = false |
| 7 | | Cập nhật total_lessons của course |
| 8 | Chọn bài học Vocabulary | Hiển thị danh sách từ vựng |
| 9 | Nhấn "Thêm từ vựng" | Hiển thị form |
| 10 | Nhập: <br/>- Từ (*) <br/>- Nghĩa (*) <br/>- Phát âm <br/>- Ví dụ <br/>- Dịch ví dụ <br/>- Audio URL | Validate |
| 11 | Nhấn "Lưu" | Tạo lesson_content |

### Luồng thay thế (Alternative Flows)

**3a. Sửa bài học:**
| Bước | Mô tả |
|------|-------|
| 3a.1 | Chọn bài học → "Sửa" |
| 3a.2 | Cập nhật thông tin |
| 3a.3 | Lưu thay đổi |

**3b. Xóa bài học:**
| Bước | Mô tả |
|------|-------|
| 3b.1 | Chọn bài học → "Xóa" |
| 3b.2 | Xác nhận xóa |
| 3b.3 | Cascade delete contents, exercises |

**8a. Sắp xếp thứ tự:**
| Bước | Mô tả |
|------|-------|
| 8a.1 | Drag & drop bài học |
| 8a.2 | Cập nhật order_index |

### Yêu cầu đặc biệt

1. **Lesson types:** vocabulary, grammar, listening, speaking, reading
2. **Auto-increment:** order_index tự động tăng
3. **Validation:**
   - Title: 3-255 ký tự
   - Description: 5+ ký tự

### Giao diện liên quan

- `lesson_management_screen.dart`

### API liên quan

- `GET /api/lessons/course/:courseId`
- `POST /api/lessons`
- `PUT /api/lessons/:id`
- `DELETE /api/lessons/:id`
- `POST /api/lessons/:id/contents`

---

## UC13: Tạo câu hỏi Quiz (Teacher)

### Thông tin chung

| Thuộc tính | Giá trị |
|------------|---------|
| **Mã UC** | UC13 |
| **Tên UC** | Tạo câu hỏi Quiz |
| **Tác nhân chính** | Teacher |
| **Tác nhân phụ** | Không có |
| **Mô tả** | Cho phép giáo viên tạo câu hỏi kiểm tra cho khóa học |
| **Độ ưu tiên** | Cao |

### Điều kiện tiên quyết (Preconditions)

1. Teacher đã tạo khóa học

### Điều kiện kết thúc (Postconditions)

**Thành công:**
- Câu hỏi quiz được tạo với is_published = false

### Luồng sự kiện chính (Main Flow)

| Bước | Tác nhân | Hệ thống |
|------|----------|----------|
| 1 | Từ Dashboard, chọn "Quản lý Quiz" | Hiển thị danh sách khóa học |
| 2 | Chọn khóa học | Gọi API lấy câu hỏi quiz |
| 3 | | Hiển thị danh sách câu hỏi với trạng thái |
| 4 | Nhấn "Thêm câu hỏi" | Hiển thị form tạo câu hỏi |
| 5 | Nhập thông tin: <br/>- Nội dung câu hỏi (*) <br/>- Loại (*): multiple_choice / true_false / fill_blank <br/>- Đáp án A, B, C, D (với MCQ) <br/>- Index đáp án đúng (*) <br/>- Giải thích <br/>- Độ khó: easy / medium / hard <br/>- Audio URL (optional) | Validate |
| 6 | Nhấn "Tạo" | Validate đáp án đúng hợp lệ |
| 7 | | Tạo quiz_question với is_published = false |
| 8 | | Hiển thị "Tạo thành công" |

### Luồng thay thế (Alternative Flows)

**5a. Câu hỏi True/False:**
| Bước | Mô tả |
|------|-------|
| 5a.1 | Chỉ có 2 options: True, False |
| 5a.2 | correct_index = 0 hoặc 1 |

**5b. Câu hỏi Fill-blank:**
| Bước | Mô tả |
|------|-------|
| 5b.1 | Không cần options |
| 5b.2 | Nhập correct_answer là text |

**4a. Sửa câu hỏi:**
| Bước | Mô tả |
|------|-------|
| 4a.1 | Chọn câu hỏi → "Sửa" |
| 4a.2 | Cập nhật nội dung |
| 4a.3 | Lưu thay đổi |

### Yêu cầu đặc biệt

1. **Question types:** multiple_choice, true_false, fill_blank, matching
2. **Options format:** JSON array ["A", "B", "C", "D"]
3. **correct_index:** 0-based index trong mảng options

### Giao diện liên quan

- `quiz_question_management_screen.dart`

### API liên quan

- `GET /api/lessons/quiz-questions/:courseId`
- `POST /api/lessons/quiz-questions`
- `PUT /api/lessons/quiz-questions/:id`
- `DELETE /api/lessons/quiz-questions/:id`

---

## UC14: Gửi yêu cầu phê duyệt (Teacher)

### Thông tin chung

| Thuộc tính | Giá trị |
|------------|---------|
| **Mã UC** | UC14 |
| **Tên UC** | Gửi yêu cầu phê duyệt |
| **Tác nhân chính** | Teacher |
| **Tác nhân phụ** | Admin |
| **Mô tả** | Cho phép giáo viên gửi nội dung để Admin kiểm duyệt trước khi publish |
| **Độ ưu tiên** | Trung bình |

### Điều kiện tiên quyết (Preconditions)

1. Teacher đã tạo nội dung (khóa học/bài học/câu hỏi)
2. Nội dung chưa được publish

### Điều kiện kết thúc (Postconditions)

**Thành công:**
- Approval request được tạo với status = 'pending'
- Admin có thể thấy trong danh sách chờ duyệt

### Luồng sự kiện chính (Main Flow)

| Bước | Tác nhân | Hệ thống |
|------|----------|----------|
| 1 | Từ danh sách khóa học, chọn khóa học chưa publish | Hiển thị chi tiết khóa học |
| 2 | Nhấn "Gửi yêu cầu duyệt" | Kiểm tra chưa có pending request |
| 3 | | Tạo course_approval_request: <br/>- course_id <br/>- teacher_id <br/>- status = 'pending' <br/>- requested_at = now() |
| 4 | | Hiển thị "Đã gửi yêu cầu, vui lòng chờ Admin duyệt" |
| 5 | | Cập nhật trạng thái UI thành "Pending" |

### Luồng thay thế (Alternative Flows)

**2a. Đã có request pending:**
| Bước | Mô tả |
|------|-------|
| 2a.1 | Phát hiện đã tồn tại pending request |
| 2a.2 | Hiển thị "Yêu cầu đang chờ duyệt" |
| 2a.3 | Disable nút gửi |

**2b. Request bị reject trước đó:**
| Bước | Mô tả |
|------|-------|
| 2b.1 | Hiển thị lý do reject |
| 2b.2 | Teacher sửa nội dung |
| 2b.3 | Gửi lại request mới |

### Yêu cầu đặc biệt

1. **Status values:** pending, approved, rejected
2. **Một khóa học chỉ có 1 pending request tại một thời điểm**

### Giao diện liên quan

- `course_management_screen.dart`

### API liên quan

- `POST /api/courses/:id/submit-approval`

---

## UC15: Quản lý người dùng (Admin)

### Thông tin chung

| Thuộc tính | Giá trị |
|------------|---------|
| **Mã UC** | UC15 |
| **Tên UC** | Quản lý người dùng |
| **Tác nhân chính** | Admin |
| **Tác nhân phụ** | Không có |
| **Mô tả** | Cho phép Admin quản lý tất cả tài khoản người dùng trong hệ thống |
| **Độ ưu tiên** | Cao |

### Điều kiện tiên quyết (Preconditions)

1. Người dùng đăng nhập với vai trò Admin

### Điều kiện kết thúc (Postconditions)

**Thành công:**
- User được tạo/cập nhật/xóa/khóa thành công

### Luồng sự kiện chính (Main Flow)

| Bước | Tác nhân | Hệ thống |
|------|----------|----------|
| 1 | Admin vào "Quản lý người dùng" | Gọi API lấy danh sách users |
| 2 | | Hiển thị danh sách: <br/>- Avatar <br/>- Tên <br/>- Email <br/>- Vai trò <br/>- Trạng thái (Active/Locked) <br/>- Ngày tạo |
| 3 | Admin có thể tìm kiếm/lọc | Filter theo role, search theo tên/email |
| 4 | Nhấn "Thêm người dùng" | Hiển thị form |
| 5 | Nhập: <br/>- Email (*) <br/>- Mật khẩu (*) <br/>- Họ tên (*) <br/>- Vai trò (*): student / teacher / admin | Validate |
| 6 | Nhấn "Tạo" | Tạo user mới |
| 7 | | Hash password, tạo settings & progress |

### Luồng thay thế (Alternative Flows)

**4a. Sửa thông tin:**
| Bước | Mô tả |
|------|-------|
| 4a.1 | Chọn user → "Sửa" |
| 4a.2 | Cập nhật thông tin (trừ email) |
| 4a.3 | Có thể đổi role |

**4b. Khóa tài khoản:**
| Bước | Mô tả |
|------|-------|
| 4b.1 | Chọn user → "Khóa" |
| 4b.2 | Xác nhận |
| 4b.3 | Set is_locked = true |
| 4b.4 | User không thể đăng nhập |

**4c. Mở khóa:**
| Bước | Mô tả |
|------|-------|
| 4c.1 | Chọn user bị khóa → "Mở khóa" |
| 4c.2 | Set is_locked = false |

**4d. Xóa người dùng:**
| Bước | Mô tả |
|------|-------|
| 4d.1 | Chọn user → "Xóa" |
| 4d.2 | Xác nhận xóa |
| 4d.3 | Cascade delete tất cả data liên quan |

### Yêu cầu đặc biệt

1. **Admin không thể:**
   - Xóa chính mình
   - Khóa chính mình
2. **Roles:** student, teacher, admin

### Giao diện liên quan

- `user_management_screen.dart`

### API liên quan

- `GET /api/admin/users`
- `POST /api/admin/users`
- `PUT /api/admin/users/:id`
- `DELETE /api/admin/users/:id`

---

## UC16: Kiểm duyệt nội dung (Admin)

### Thông tin chung

| Thuộc tính | Giá trị |
|------------|---------|
| **Mã UC** | UC16 |
| **Tên UC** | Kiểm duyệt nội dung |
| **Tác nhân chính** | Admin |
| **Tác nhân phụ** | Teacher (nhận kết quả) |
| **Mô tả** | Cho phép Admin xem xét và phê duyệt/từ chối nội dung từ Teacher |
| **Độ ưu tiên** | Cao |

### Điều kiện tiên quyết (Preconditions)

1. Admin đã đăng nhập
2. Có nội dung đang chờ duyệt

### Điều kiện kết thúc (Postconditions)

**Thành công:**
- Nội dung được approve → is_published = true
- Hoặc bị reject → status = 'rejected' với lý do

### Luồng sự kiện chính (Main Flow)

| Bước | Tác nhân | Hệ thống |
|------|----------|----------|
| 1 | Admin vào "Kiểm duyệt nội dung" | Gọi API lấy pending content |
| 2 | | Hiển thị 3 tabs: <br/>- Khóa học chờ duyệt <br/>- Bài học chờ duyệt <br/>- Câu hỏi chờ duyệt |
| 3 | Admin chọn một nội dung | Hiển thị chi tiết: <br/>- Thông tin nội dung <br/>- Teacher đã tạo <br/>- Ngày gửi request |
| 4 | Admin review nội dung | |
| 5a | Nhấn "Phê duyệt" | Gọi API approve |
| 6a | | Cập nhật: <br/>- is_published = true <br/>- approval_request.status = 'approved' <br/>- reviewed_by = admin_id <br/>- reviewed_at = now() |
| 7a | | Hiển thị "Đã phê duyệt thành công" |

### Luồng thay thế (Alternative Flows)

**5b. Từ chối:**
| Bước | Mô tả |
|------|-------|
| 5b.1 | Nhấn "Từ chối" |
| 5b.2 | Nhập lý do từ chối |
| 5b.3 | Gọi API reject |
| 5b.4 | Cập nhật: <br/>- status = 'rejected' <br/>- note = lý do |
| 5b.5 | Teacher nhận thông báo để sửa |

### Yêu cầu đặc biệt

1. **Content types:** courses, lessons, quiz_questions
2. **Notification:** Thông báo cho Teacher về kết quả

### Giao diện liên quan

- `content_moderation_screen.dart`

### API liên quan

- `GET /api/admin/content/pending`
- `POST /api/admin/content/approve`
- `POST /api/admin/content/reject`

---

## Tổng kết

| Nhóm | Số UC | Danh sách |
|------|-------|-----------|
| **Guest** | 3 | UC01, UC02, UC03 |
| **Student** | 6 | UC04, UC05, UC06, UC07, UC08, UC09, UC10 |
| **Teacher** | 4 | UC11, UC12, UC13, UC14 |
| **Admin** | 2 | UC15, UC16 |
| **Tổng** | **16** | |

---

*Tài liệu được tạo: 29/01/2026*  
*Dự án: Language Learning App - UTH Software Engineering 2026*
