-- Patch: add course approval requests and extend activity_type enum

CREATE TABLE IF NOT EXISTS course_approval_requests (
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

ALTER TABLE learning_activities
    MODIFY COLUMN activity_type ENUM('lesson', 'quiz', 'exercise', 'flashcard', 'app') NOT NULL;
