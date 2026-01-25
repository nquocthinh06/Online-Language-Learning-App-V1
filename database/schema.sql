-- ============================================
-- MySQL Database Schema for Language Learning App
-- Created: 2026-01-13
-- ============================================

-- Create database
CREATE DATABASE IF NOT EXISTS language_learning_db
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE language_learning_db;

-- ============================================
-- 1. USERS TABLE
-- ============================================
CREATE TABLE users (
    id VARCHAR(36) PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    display_name VARCHAR(100) NOT NULL,
    date_of_birth DATE,
    gender ENUM('male', 'female', 'other') DEFAULT 'other',
    primary_language VARCHAR(50),
    phone_number VARCHAR(20),
    location VARCHAR(255),
    photo_url TEXT,
    is_locked BOOLEAN DEFAULT FALSE,
    role ENUM('student', 'teacher', 'admin') DEFAULT 'student',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_email (email),
    INDEX idx_role (role),
    INDEX idx_phone_number (phone_number)
) ENGINE=InnoDB;

-- ============================================
-- 2. PASSWORD RESET TOKENS TABLE
-- ============================================
CREATE TABLE password_reset_tokens (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    token VARCHAR(64) NOT NULL UNIQUE,
    expires_at DATETIME NOT NULL,
    used_at DATETIME,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_token (user_id, token),
    INDEX idx_expires_at (expires_at)
) ENGINE=InnoDB;

-- ============================================
-- 3. USER SETTINGS TABLE
-- ============================================
CREATE TABLE user_settings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL UNIQUE,
    daily_goal_minutes INT DEFAULT 15,
    notifications_enabled BOOLEAN DEFAULT TRUE,
    reminder_time TIME DEFAULT '20:00:00',
    app_language VARCHAR(10) DEFAULT 'vi',
    dark_mode BOOLEAN DEFAULT FALSE,
    sound_enabled BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================
-- 4. USER PROGRESS TABLE
-- ============================================
CREATE TABLE user_progress (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL UNIQUE,
    total_xp INT DEFAULT 0,
    current_streak INT DEFAULT 0,
    longest_streak INT DEFAULT 0,
    words_learned INT DEFAULT 0,
    lessons_completed INT DEFAULT 0,
    quizzes_taken INT DEFAULT 0,
    average_score DECIMAL(5,2) DEFAULT 0.00,
    total_time_minutes INT DEFAULT 0,
    last_active_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_total_xp (total_xp),
    INDEX idx_current_streak (current_streak)
) ENGINE=InnoDB;

-- ============================================
-- 5. COURSES TABLE
-- ============================================
CREATE TABLE courses (
    id VARCHAR(36) PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    language VARCHAR(50) NOT NULL,
    level ENUM('beginner', 'intermediate', 'advanced') DEFAULT 'beginner',
    image_url TEXT,
    teacher_id VARCHAR(36),
    teacher_name VARCHAR(100),
    total_lessons INT DEFAULT 0,
    enrolled_count INT DEFAULT 0,
    rating DECIMAL(3,2) DEFAULT 0.00,
    is_published BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (teacher_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_language (language),
    INDEX idx_level (level),
    INDEX idx_is_published (is_published)
) ENGINE=InnoDB;

-- ============================================
-- 5.1 COURSE APPROVAL REQUESTS TABLE
-- ============================================
CREATE TABLE course_approval_requests (
    id VARCHAR(36) PRIMARY KEY,
    course_id VARCHAR(36) NOT NULL UNIQUE,
    teacher_id VARCHAR(36) NOT NULL,
    status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    note TEXT,
    requested_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    reviewed_by VARCHAR(36),
    reviewed_at TIMESTAMP NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (teacher_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (reviewed_by) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_course_status (status),
    INDEX idx_course_teacher (teacher_id)
) ENGINE=InnoDB;

-- ============================================
-- 6. COURSE TAGS TABLE
-- ============================================
CREATE TABLE course_tags (
    id INT AUTO_INCREMENT PRIMARY KEY,
    course_id VARCHAR(36) NOT NULL,
    tag VARCHAR(50) NOT NULL,
    
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    INDEX idx_tag (tag),
    UNIQUE KEY unique_course_tag (course_id, tag)
) ENGINE=InnoDB;

-- ============================================
-- 7. LESSONS TABLE
-- ============================================
CREATE TABLE lessons (
    id VARCHAR(36) PRIMARY KEY,
    course_id VARCHAR(36) NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    type ENUM('vocabulary', 'grammar', 'listening', 'speaking', 'reading') DEFAULT 'vocabulary',
    order_index INT DEFAULT 0,
    duration_minutes INT DEFAULT 10,
    video_url TEXT,
    audio_url TEXT,
    is_published BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    INDEX idx_course_order (course_id, order_index)
) ENGINE=InnoDB;

-- ============================================
-- 8. LESSON CONTENTS TABLE (Vocabulary)
-- ============================================
CREATE TABLE lesson_contents (
    id VARCHAR(36) PRIMARY KEY,
    lesson_id VARCHAR(36) NOT NULL,
    word VARCHAR(255) NOT NULL,
    translation VARCHAR(255) NOT NULL,
    pronunciation VARCHAR(255),
    example TEXT,
    example_translation TEXT,
    audio_url TEXT,
    image_url TEXT,
    order_index INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (lesson_id) REFERENCES lessons(id) ON DELETE CASCADE,
    INDEX idx_lesson_order (lesson_id, order_index)
) ENGINE=InnoDB;

-- ============================================
-- 9. EXERCISES TABLE
-- ============================================
CREATE TABLE exercises (
    id VARCHAR(36) PRIMARY KEY,
    lesson_id VARCHAR(36) NOT NULL,
    type ENUM('multiple_choice', 'fill_blank', 'listening', 'speaking', 'flashcard') DEFAULT 'multiple_choice',
    question TEXT NOT NULL,
    options JSON,
    correct_answer VARCHAR(255) NOT NULL,
    audio_url TEXT,
    image_url TEXT,
    explanation TEXT,
    points INT DEFAULT 10,
    order_index INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (lesson_id) REFERENCES lessons(id) ON DELETE CASCADE,
    INDEX idx_lesson_exercises (lesson_id)
) ENGINE=InnoDB;

-- ============================================
-- 10. QUIZ QUESTIONS TABLE
-- ============================================
CREATE TABLE quiz_questions (
    id VARCHAR(36) PRIMARY KEY,
    lesson_id VARCHAR(36),
    course_id VARCHAR(36),
    question TEXT NOT NULL,
    options JSON NOT NULL,
    correct_index INT NOT NULL,
    explanation TEXT,
    audio_url TEXT,
    type ENUM('multiple_choice', 'true_false', 'matching', 'fill_blank') DEFAULT 'multiple_choice',
    difficulty ENUM('easy', 'medium', 'hard') DEFAULT 'medium',
    is_published BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (lesson_id) REFERENCES lessons(id) ON DELETE SET NULL,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE SET NULL,
    INDEX idx_course_quiz (course_id),
    INDEX idx_is_published (is_published)
) ENGINE=InnoDB;

-- ============================================
-- 11. USER COURSE PROGRESS TABLE
-- ============================================
CREATE TABLE user_course_progress (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    course_id VARCHAR(36) NOT NULL,
    completed_lessons INT DEFAULT 0,
    total_lessons INT DEFAULT 0,
    progress_percent DECIMAL(5,2) DEFAULT 0.00,
    enrolled_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_accessed_at TIMESTAMP NULL,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_course (user_id, course_id),
    INDEX idx_user_progress (user_id)
) ENGINE=InnoDB;

-- ============================================
-- 12. LEARNING ACTIVITIES TABLE
-- ============================================
CREATE TABLE learning_activities (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    activity_type ENUM('lesson', 'quiz', 'exercise', 'flashcard') NOT NULL,
    course_id VARCHAR(36),
    lesson_id VARCHAR(36),
    score INT DEFAULT 0,
    time_spent_seconds INT DEFAULT 0,
    words_learned INT DEFAULT 0,
    extra_data JSON,
    completed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE SET NULL,
    FOREIGN KEY (lesson_id) REFERENCES lessons(id) ON DELETE SET NULL,
    INDEX idx_user_activities (user_id, completed_at)
) ENGINE=InnoDB;

-- ============================================
-- 13. STUDY SCHEDULES TABLE
-- ============================================
CREATE TABLE study_schedules (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    course_id VARCHAR(36) NOT NULL,
    lesson_id VARCHAR(36) NOT NULL,
    scheduled_at DATETIME NOT NULL,
    is_completed BOOLEAN DEFAULT FALSE,
    reminder_sent BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (lesson_id) REFERENCES lessons(id) ON DELETE CASCADE,
    INDEX idx_user_schedule (user_id, scheduled_at)
) ENGINE=InnoDB;

-- ============================================
-- 14. CHAT MESSAGES TABLE (Optional)
-- ============================================
CREATE TABLE chat_messages (
    id VARCHAR(36) PRIMARY KEY,
    sender_id VARCHAR(36) NOT NULL,
    receiver_id VARCHAR(36) NOT NULL,
    content TEXT NOT NULL,
    type ENUM('text', 'audio', 'image') DEFAULT 'text',
    media_url TEXT,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (sender_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (receiver_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_conversation (sender_id, receiver_id, created_at)
) ENGINE=InnoDB;

-- ============================================
-- SAMPLE DATA
-- ============================================

-- Insert admin user (password: admin123)
INSERT INTO users (id, email, password_hash, display_name, role) VALUES
('admin-001', 'admin@languageapp.com', '$2a$10$2GkdvoyWZlxeB1J1bqfCpuZPblp8ph0.B26Bh6IthBjc2qQLH5RdO', 'Admin', 'admin');

-- Insert sample teacher
INSERT INTO users (id, email, password_hash, display_name, role) VALUES
('teacher-001', 'teacher@languageapp.com', '$2a$10$Ainh9QOIuwNZ8Ouf3wBljeyYvx09uZlEykJ7NwvhYT6FjK29NpXjC', 'Nguyễn Văn A', 'teacher');

-- Insert default settings and progress for admin/teacher
INSERT INTO user_settings (user_id) VALUES
('admin-001'),
('teacher-001');

INSERT INTO user_progress (user_id) VALUES
('admin-001'),
('teacher-001');

-- Insert sample courses
INSERT INTO courses (id, title, description, language, level, image_url, teacher_id, teacher_name, total_lessons, rating, is_published) VALUES
('course-001', 'Tiếng Anh cơ bản', 'Khóa học tiếng Anh dành cho người mới bắt đầu. Học từ vựng, ngữ pháp và giao tiếp cơ bản.', 'English', 'beginner', '🇬🇧', 'teacher-001', 'Nguyễn Văn A', 20, 4.80, TRUE),
('course-002', 'Tiếng Nhật N5', 'Chuẩn bị cho kỳ thi JLPT N5. Học Hiragana, Katakana và Kanji cơ bản.', 'Japanese', 'beginner', '🇯🇵', 'teacher-001', 'Nguyễn Văn A', 25, 4.90, TRUE),
('course-003', 'Tiếng Hàn cơ bản', 'Học bảng chữ cái Hangul và giao tiếp tiếng Hàn cơ bản.', 'Korean', 'beginner', '🇰🇷', 'teacher-001', 'Nguyễn Văn A', 18, 4.70, TRUE);

-- Insert tags
INSERT INTO course_tags (course_id, tag) VALUES
('course-001', 'giao tiếp'),
('course-001', 'từ vựng'),
('course-001', 'ngữ pháp'),
('course-002', 'JLPT'),
('course-002', 'N5'),
('course-002', 'Kanji'),
('course-003', 'Hangul'),
('course-003', 'TOPIK'),
('course-003', 'giao tiếp');

-- Insert sample lessons
INSERT INTO lessons (id, course_id, title, description, type, order_index, duration_minutes) VALUES
('lesson-001', 'course-001', 'Chào hỏi cơ bản', 'Học cách chào hỏi trong tiếng Anh', 'vocabulary', 1, 15),
('lesson-002', 'course-001', 'Số đếm 1-10', 'Học số đếm cơ bản trong tiếng Anh', 'vocabulary', 2, 20),
('lesson-003', 'course-001', 'Màu sắc', 'Học các màu sắc cơ bản', 'vocabulary', 3, 15);

-- Insert sample vocabulary
INSERT INTO lesson_contents (id, lesson_id, word, translation, pronunciation, example, example_translation, order_index) VALUES
('content-001', 'lesson-001', 'Hello', 'Xin chào', '/həˈloʊ/', 'Hello, how are you?', 'Xin chào, bạn khỏe không?', 1),
('content-002', 'lesson-001', 'Goodbye', 'Tạm biệt', '/ɡʊdˈbaɪ/', 'Goodbye, see you later!', 'Tạm biệt, hẹn gặp lại!', 2),
('content-003', 'lesson-001', 'Thank you', 'Cảm ơn', '/θæŋk juː/', 'Thank you for your help.', 'Cảm ơn bạn đã giúp đỡ.', 3),
('content-004', 'lesson-001', 'Please', 'Làm ơn', '/pliːz/', 'Please help me.', 'Làm ơn giúp tôi.', 4),
('content-005', 'lesson-001', 'Sorry', 'Xin lỗi', '/ˈsɒri/', 'Sorry, I am late.', 'Xin lỗi, tôi đến muộn.', 5);

-- Insert sample quiz questions
INSERT INTO quiz_questions (id, course_id, question, options, correct_index, explanation, type) VALUES
('quiz-001', 'course-001', '"Hello" nghĩa là gì?', '["Tạm biệt", "Xin chào", "Cảm ơn", "Xin lỗi"]', 1, '"Hello" có nghĩa là "Xin chào" - lời chào phổ biến nhất trong tiếng Anh.', 'multiple_choice'),
('quiz-002', 'course-001', '"Goodbye" nghĩa là gì?', '["Xin chào", "Làm ơn", "Tạm biệt", "Cảm ơn"]', 2, '"Goodbye" có nghĩa là "Tạm biệt" - dùng khi chia tay.', 'multiple_choice'),
('quiz-003', 'course-001', '"Thank you" nghĩa là gì?', '["Xin lỗi", "Xin chào", "Làm ơn", "Cảm ơn"]', 3, '"Thank you" có nghĩa là "Cảm ơn".', 'multiple_choice');

-- ============================================
-- END OF SCHEMA
-- ============================================
