-- ============================================
-- Update script for quiz_questions table
-- Run this if you already have the database created
-- ============================================

-- Add 'fill_blank' to the type enum
ALTER TABLE quiz_questions 
MODIFY COLUMN type ENUM('multiple_choice', 'true_false', 'matching', 'fill_blank') DEFAULT 'multiple_choice';

-- Add index for is_published column if not exists
ALTER TABLE quiz_questions 
ADD INDEX IF NOT EXISTS idx_is_published (is_published);

-- Update default value for is_published to FALSE (new questions need approval)
ALTER TABLE quiz_questions 
MODIFY COLUMN is_published BOOLEAN DEFAULT FALSE;
