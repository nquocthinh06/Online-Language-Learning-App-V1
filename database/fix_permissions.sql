-- Fix permissions for default accounts

USE language_learning_db;

-- 1. Ensure Admin has admin role
UPDATE users 
SET role = 'admin', is_locked = FALSE 
WHERE email = 'admin@languageapp.com';

-- 2. Ensure Teacher has teacher role
UPDATE users 
SET role = 'teacher', is_locked = FALSE 
WHERE email = 'teacher@languageapp.com';

-- 3. Verify
SELECT id, email, role, is_locked FROM users WHERE email IN ('admin@languageapp.com', 'teacher@languageapp.com');
