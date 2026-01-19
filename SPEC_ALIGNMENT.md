## Mục tiêu
Tài liệu này đối chiếu `Đặc tả hệ thống demo1.docx` với hiện trạng dự án để đảm bảo bám sát yêu cầu.

## Trạng thái bám sát theo đặc tả
- **Xem & chọn khóa học**: Có danh sách khóa học, chi tiết khóa học, chọn bài học; đã thêm tìm kiếm + sắp xếp theo phổ biến/mới nhất/mức độ/đánh giá/nhiều bài học.
- **Thực hiện bài học/Quiz**: Có Lesson + Quiz UI, phản hồi đúng/sai, giải thích; **thiếu** đa dạng loại câu hỏi (điền từ, dịch câu) theo đặc tả ở mức Quiz tổng hợp.
- **Hiển thị kết quả**: Có màn hình kết quả quiz; **thiếu** lưu kết quả/tiến độ hoàn toàn bằng API (vẫn có mock ở một số màn).
- **Đăng ký/Đăng nhập**: Đã có, bổ sung trường hồ sơ theo đặc tả (ngày sinh, giới tính, ngôn ngữ học chính).
- **Cập nhật tài khoản**: Đã có UI + API cập nhật hồ sơ.
- **Khôi phục mật khẩu qua email**: Đã bổ sung endpoint + UI yêu cầu reset, có confirm bằng token ở môi trường dev.
- **Theo dõi tiến độ học tập**: Đã dùng API progress ở Home/Profile và log activity sau bài học/quiz.
- **Teacher quản lý nội dung**: Đã có quản lý khóa học, bài học, và câu hỏi quiz (API + UI).
- **Admin quản trị hệ thống**: Đã có API + UI quản lý người dùng và duyệt nội dung (khóa học/bài học/câu hỏi).

## Các điểm chưa khớp quan trọng cần ưu tiên
1. **Teacher/Admin features**: Hoàn thiện thêm nếu cần (ví dụ: phân quyền chi tiết).

## Ghi chú
- Các tính năng mở rộng (chat, lịch học, settings nâng cao) không nằm trong đặc tả nhưng vẫn có thể giữ nếu không ảnh hưởng phạm vi.
