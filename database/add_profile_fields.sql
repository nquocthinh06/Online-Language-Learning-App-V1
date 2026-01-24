-- ============================================
-- Migration: Add phone_number and location to users table
-- Date: 2026-01-24
-- Description: Thêm trường số điện thoại và địa chỉ cho hồ sơ người dùng
-- ============================================

USE language_learning_db;

-- Add phone_number column
ALTER TABLE users 
ADD COLUMN phone_number VARCHAR(20) DEFAULT NULL AFTER primary_language;

-- Add location column
ALTER TABLE users 
ADD COLUMN location VARCHAR(255) DEFAULT NULL AFTER phone_number;

-- Add indexes for better performance (optional)
ALTER TABLE users ADD INDEX idx_phone_number (phone_number);

-- ============================================
-- Verify the changes
-- ============================================
-- DESCRIBE users;

-- ============================================
-- END OF MIGRATION
-- ============================================
