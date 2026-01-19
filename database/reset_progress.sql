USE language_learning_db;

-- Clear learning activity logs
DELETE FROM learning_activities;

-- Reset user progress stats
UPDATE user_progress
SET total_xp = 0,
    current_streak = 0,
    longest_streak = 0,
    words_learned = 0,
    lessons_completed = 0,
    quizzes_taken = 0,
    average_score = 0,
    total_time_minutes = 0,
    last_active_date = NULL;

-- Reset course progress
UPDATE user_course_progress
SET completed_lessons = 0,
    progress_percent = 0,
    last_accessed_at = NULL;

-- Optional: clear schedules
DELETE FROM study_schedules;
